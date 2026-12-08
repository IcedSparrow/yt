import 'dart:async';

import 'package:sqflite/sqflite.dart';

import 'ad_config.dart';
import 'reward_repository.dart';

/// Public view of the user's credits.
class CreditSnapshot {
  const CreditSnapshot({
    required this.bonusCredits,
    required this.freeRemainingToday,
    required this.freePerDay,
    required this.maxBonusCredits,
    required this.creditsPerDownload,
    required this.reserved,
  });

  final int bonusCredits;
  final int freeRemainingToday;
  final int freePerDay;
  final int maxBonusCredits;
  final int creditsPerDownload;

  /// Credits currently reserved by queued/running downloads.
  final int reserved;

  /// Number of downloads the user can start right now.
  int get downloadsAvailable => freeRemainingToday + bonusCredits ~/ creditsPerDownload;
  bool get canDownload => downloadsAvailable > 0;
  bool get atMaximum => bonusCredits >= maxBonusCredits;

  static const empty = CreditSnapshot(
    bonusCredits: 0,
    freeRemainingToday: 0,
    freePerDay: 0,
    maxBonusCredits: 0,
    creditsPerDownload: 1,
    reserved: 0,
  );
}

enum ReserveStatus { reserved, alreadyReserved, insufficient }

class ReserveResult {
  const ReserveResult(this.status, [this.source]);
  final ReserveStatus status;
  final String? source;
  bool get ok => status != ReserveStatus.insufficient;
}

enum GrantStatus { granted, duplicate, capped }

/// Transactional credit logic: reserve → consume / refund, and rewards.
///
/// IMPORTANT: credits are stored locally. Without a server (no backend by
/// design) a user with root access can modify the database. This is
/// documented in README.md – the service protects against accidental
/// double-grants and lost credits, not against a determined attacker.
class DownloadCreditService {
  DownloadCreditService(this._repo, this._config, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final RewardRepository _repo;
  final AdConfig _config;
  final DateTime Function() _clock;
  final StreamController<CreditSnapshot> _changes = StreamController.broadcast();

  static const _free = 'free';
  static const _bonus = 'bonus';

  Stream<CreditSnapshot> get changes => _changes.stream;

  String _day(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  CreditStateRow _normalized(CreditStateRow s) {
    final today = _day(_clock());
    return s.freeDay == today ? s : CreditStateRow(bonus: s.bonus, freeDay: today, freeUsed: 0);
  }

  Future<CreditSnapshot> snapshot() async {
    final db = _repo.db;
    final s = _normalized(await _repo.loadState(db));
    final reserved = await _repo.countReserved(db);
    return CreditSnapshot(
      bonusCredits: s.bonus,
      freeRemainingToday: (_config.freeDownloadsPerDay - s.freeUsed).clamp(0, 1 << 30),
      freePerDay: _config.freeDownloadsPerDay,
      maxBonusCredits: _config.maxBonusCredits,
      creditsPerDownload: _config.creditsPerDownload,
      reserved: reserved,
    );
  }

  Future<void> _emit() async {
    if (_changes.hasListener) _changes.add(await snapshot());
  }

  /// Reserves a credit for [taskId]. Idempotent per task. When [executor] is
  /// given, runs inside the caller's transaction (e.g. together with the task
  /// insert) – otherwise opens its own.
  Future<ReserveResult> reserve(String taskId, {DatabaseExecutor? executor}) async {
    Future<ReserveResult> body(DatabaseExecutor ex) async {
      final existing = await _repo.reservation(ex, taskId);
      if (existing != null && existing.status == 'reserved') {
        return ReserveResult(ReserveStatus.alreadyReserved, existing.source);
      }
      var s = _normalized(await _repo.loadState(ex));
      final String source;
      if (s.freeUsed < _config.freeDownloadsPerDay) {
        source = _free;
        s = CreditStateRow(bonus: s.bonus, freeDay: s.freeDay, freeUsed: s.freeUsed + 1);
      } else if (s.bonus >= _config.creditsPerDownload) {
        source = _bonus;
        s = CreditStateRow(
            bonus: s.bonus - _config.creditsPerDownload, freeDay: s.freeDay, freeUsed: s.freeUsed);
      } else {
        return const ReserveResult(ReserveStatus.insufficient);
      }
      await _repo.saveState(ex, s);
      await _repo.upsertReservation(ex,
          taskId: taskId, source: source, day: s.freeDay, status: 'reserved');
      await _repo.addLedger(ex,
          type: 'spent',
          source: source,
          amount: source == _free ? -1 : -_config.creditsPerDownload,
          taskId: taskId,
          at: _clock());
      return ReserveResult(ReserveStatus.reserved, source);
    }

    final result = executor != null ? await body(executor) : await _repo.db.transaction(body);
    if (executor == null) unawaited(_emit());
    return result;
  }

  /// Marks a reservation as used (download succeeded). Idempotent.
  Future<void> consume(String taskId) async {
    await _repo.db.transaction((txn) async {
      final r = await _repo.reservation(txn, taskId);
      if (r == null || r.status != 'reserved') return;
      await _repo.upsertReservation(txn,
          taskId: taskId, source: r.source, day: r.day, status: 'consumed');
    });
    unawaited(_emit());
  }

  /// Returns a reserved credit (download failed or was cancelled).
  /// Idempotent: a credit can never be refunded twice.
  Future<bool> refund(String taskId) async {
    final refunded = await _repo.db.transaction((txn) async {
      final r = await _repo.reservation(txn, taskId);
      if (r == null || r.status != 'reserved') return false;
      var s = _normalized(await _repo.loadState(txn));
      if (r.source == _free && r.day == s.freeDay) {
        s = CreditStateRow(bonus: s.bonus, freeDay: s.freeDay, freeUsed: s.freeUsed > 0 ? s.freeUsed - 1 : 0);
      } else if (r.source == _free) {
        // The free credit belonged to a previous day: give it back as a bonus
        // credit so the user does not lose it.
        s = CreditStateRow(bonus: s.bonus + 1, freeDay: s.freeDay, freeUsed: s.freeUsed);
      } else {
        s = CreditStateRow(
            bonus: s.bonus + _config.creditsPerDownload, freeDay: s.freeDay, freeUsed: s.freeUsed);
      }
      await _repo.saveState(txn, s);
      await _repo.upsertReservation(txn,
          taskId: taskId, source: r.source, day: r.day, status: 'refunded');
      await _repo.addLedger(txn,
          type: 'refunded',
          source: r.source,
          amount: r.source == _free ? 1 : _config.creditsPerDownload,
          taskId: taskId,
          at: _clock());
      return true;
    });
    unawaited(_emit());
    return refunded;
  }

  /// Grants the reward for one watched ad. Must only be called from the
  /// `onUserEarnedReward` callback. The [nonce] is unique per impression;
  /// a repeated nonce is ignored (double callback protection).
  Future<GrantStatus> grantReward(String nonce) async {
    final status = await _repo.db.transaction((txn) async {
      if (await _repo.nonceExists(txn, nonce)) return GrantStatus.duplicate;
      final s = _normalized(await _repo.loadState(txn));
      final room = _config.maxBonusCredits - s.bonus;
      if (room <= 0) return GrantStatus.capped;
      final amount = _config.creditsPerRewardedAd.clamp(0, room);
      // Ledger first: the UNIQUE(reward_nonce) constraint is the last line of
      // defence – if it fails, the balance is left untouched.
      try {
        await _repo.addLedger(txn, type: 'earned', source: 'ad', amount: amount, nonce: nonce, at: _clock());
      } on DatabaseException catch (e) {
        if (e.isUniqueConstraintError()) return GrantStatus.duplicate;
        rethrow;
      }
      await _repo.saveState(txn, CreditStateRow(bonus: s.bonus + amount, freeDay: s.freeDay, freeUsed: s.freeUsed));
      return GrantStatus.granted;
    });
    unawaited(_emit());
    return status;
  }

  /// Emits a fresh snapshot (after a reservation made in an outer transaction).
  void notifyChanged() => unawaited(_emit());

  Future<List<LedgerEntry>> history() => _repo.ledger();

  /// Task ids that still hold a reservation (used when restoring the queue).
  Future<bool> hasReservation(String taskId) async =>
      (await _repo.reservation(_repo.db, taskId))?.status == 'reserved';

  void dispose() => _changes.close();
}
