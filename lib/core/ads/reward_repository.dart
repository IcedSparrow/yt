import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';

/// Raw persisted credit state (single row).
class CreditStateRow {
  const CreditStateRow({required this.bonus, required this.freeDay, required this.freeUsed});
  final int bonus;
  final String freeDay;
  final int freeUsed;
}

class ReservationRow {
  const ReservationRow({
    required this.taskId,
    required this.source,
    required this.day,
    required this.status,
  });
  final String taskId;

  /// `free` or `bonus`.
  final String source;
  final String day;

  /// `reserved`, `consumed` or `refunded`.
  final String status;
}

/// Entry of the credit history shown on the Rewards screen.
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.type,
    required this.source,
    required this.amount,
    required this.createdAt,
    this.taskId,
  });

  final int id;

  /// `earned`, `spent` or `refunded`.
  final String type;
  final String source;
  final int amount;
  final DateTime createdAt;
  final String? taskId;
}

/// Low-level SQL access for credits. All mutating methods take a
/// [DatabaseExecutor] so the caller controls the transaction boundaries.
class RewardRepository {
  RewardRepository(this._database);

  final AppDatabase _database;
  Database get db => _database.db;

  Future<CreditStateRow> loadState(DatabaseExecutor ex) async {
    final rows = await ex.query('credit_state', where: 'id = 1', limit: 1);
    if (rows.isEmpty) {
      await ex.insert('credit_state', {'id': 1, 'bonus_credits': 0, 'free_day': '', 'free_used': 0});
      return const CreditStateRow(bonus: 0, freeDay: '', freeUsed: 0);
    }
    final r = rows.first;
    return CreditStateRow(
      bonus: r['bonus_credits']! as int,
      freeDay: r['free_day']! as String,
      freeUsed: r['free_used']! as int,
    );
  }

  Future<void> saveState(DatabaseExecutor ex, CreditStateRow s) => ex.update(
        'credit_state',
        {'bonus_credits': s.bonus, 'free_day': s.freeDay, 'free_used': s.freeUsed},
        where: 'id = 1',
      );

  Future<ReservationRow?> reservation(DatabaseExecutor ex, String taskId) async {
    final rows = await ex.query('credit_reservations',
        where: 'task_id = ?', whereArgs: [taskId], limit: 1);
    if (rows.isEmpty) return null;
    final r = rows.first;
    return ReservationRow(
      taskId: r['task_id']! as String,
      source: r['source']! as String,
      day: r['day']! as String,
      status: r['status']! as String,
    );
  }

  Future<void> upsertReservation(
    DatabaseExecutor ex, {
    required String taskId,
    required String source,
    required String day,
    required String status,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return ex.insert(
      'credit_reservations',
      {
        'task_id': taskId,
        'source': source,
        'day': day,
        'status': status,
        'created_at': now,
        'updated_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> countReserved(DatabaseExecutor ex, {String? source}) async {
    final rows = await ex.rawQuery(
      'SELECT COUNT(*) AS c FROM credit_reservations WHERE status = ?'
      '${source != null ? ' AND source = ?' : ''}',
      ['reserved', ?source],
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  Future<bool> nonceExists(DatabaseExecutor ex, String nonce) async {
    final rows = await ex.query('credit_ledger',
        columns: ['id'], where: 'reward_nonce = ?', whereArgs: [nonce], limit: 1);
    return rows.isNotEmpty;
  }

  Future<void> addLedger(
    DatabaseExecutor ex, {
    required String type,
    required String source,
    required int amount,
    String? taskId,
    String? nonce,
    DateTime? at,
  }) =>
      ex.insert('credit_ledger', {
        'type': type,
        'source': source,
        'amount': amount,
        'task_id': taskId,
        'reward_nonce': nonce,
        'created_at': (at ?? DateTime.now()).millisecondsSinceEpoch,
      });

  Future<List<LedgerEntry>> ledger({int limit = 200}) async {
    final rows = await db.query('credit_ledger', orderBy: 'id DESC', limit: limit);
    return rows
        .map((r) => LedgerEntry(
              id: r['id']! as int,
              type: r['type']! as String,
              source: r['source']! as String,
              amount: r['amount']! as int,
              createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at']! as int),
              taskId: r['task_id'] as String?,
            ))
        .toList();
  }
}
