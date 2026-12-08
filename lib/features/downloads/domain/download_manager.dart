import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/ads/download_credit_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/media/conversion_engine.dart';
import '../../../core/media/media_source_adapter.dart';
import '../../../core/networking/connectivity_service.dart';
import '../../../core/platform/native_bridge.dart';
import '../../../core/security/file_name_sanitizer.dart';
import '../../../core/storage/storage_service.dart';
import '../../../core/utils/speed_meter.dart';
import '../../../platforms/local_files/local_file_adapter.dart';
import '../../../shared/models/app_settings.dart';
import '../../../shared/models/download_models.dart';
import '../../../shared/models/library_item.dart';
import '../../../shared/models/media_models.dart';
import '../../../shared/repositories/library_repository.dart';
import '../../../shared/repositories/task_repository.dart';

/// Localized texts for system notifications (provided by the UI layer).
abstract class NotificationTexts {
  String activeTitle(int count);
  String progressText(String title, int? percent);
  String completedTitle();
  String failedTitle();
}

enum EnqueueStatus { queued, needsCredit }

class EnqueueResult {
  const EnqueueResult(this.status, this.taskId);
  final EnqueueStatus status;
  final String taskId;
}

/// Download & conversion queue.
///
/// Guarantees:
/// * a credit is reserved in the SAME transaction as the task insert,
/// * the credit is consumed only after the file was saved, refunded on
///   failure or cancellation (never lost, never used twice),
/// * at most `settings.maxConcurrent` tasks run at once,
/// * transient network errors are retried with back-off and HTTP Range resume,
/// * the queue survives app restarts ([restore]).
class DownloadManager {
  DownloadManager({
    required this.tasks,
    required this.library,
    required this.credits,
    required this.registry,
    required this.conversion,
    required this.storage,
    required this.connectivity,
    required this.bridge,
    required this.settings,
    required this.texts,
    this.retryBaseDelay = const Duration(seconds: 2),
  });

  final TaskRepository tasks;
  final LibraryRepository library;
  final DownloadCreditService credits;
  final AdapterRegistry registry;
  final ConversionEngine conversion;
  final StorageService storage;
  final ConnectivityService connectivity;
  final PlatformBridge bridge;
  final AppSettings Function() settings;
  final NotificationTexts Function() texts;
  final Duration retryBaseDelay;

  final Map<String, DownloadProgress> _progress = {};
  final StreamController<Map<String, DownloadProgress>> _progressCtrl = StreamController.broadcast();
  final Set<String> _running = {};
  final Set<String> _pauseRequested = {};
  final Set<String> _cancelRequested = {};
  final Random _rnd = Random.secure();
  StreamSubscription<NetworkType>? _netSub;
  bool _pumping = false;
  bool _disposed = false;
  bool _pumpAgain = false;
  bool _notifPermissionAsked = false;
  DateTime _lastFg = DateTime.fromMillisecondsSinceEpoch(0);
  bool _fgActive = false;

  Stream<Map<String, DownloadProgress>> get progress => _progressCtrl.stream;
  Map<String, DownloadProgress> get currentProgress => Map.unmodifiable(_progress);
  Set<String> get runningIds => Set.unmodifiable(_running);

  String newTaskId() {
    final r = List.generate(6, (_) => _rnd.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    return '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}$r';
  }

  /// Restores the queue after an app restart.
  Future<void> restore() async {
    final interrupted = await tasks.byStatuses([DownloadStatus.downloading, DownloadStatus.converting]);
    for (final t in interrupted) {
      // Partially downloaded bytes are kept – the download resumes with Range.
      await tasks.update(t.copyWith(status: DownloadStatus.queued));
    }
    // A queued download must hold a credit; otherwise it waits for one.
    for (final t in await tasks.byStatuses([DownloadStatus.queued])) {
      if (t.kind == TaskKind.download && !await credits.hasReservation(t.id)) {
        await tasks.update(t.copyWith(status: DownloadStatus.waitingForReward, creditReserved: false));
      }
    }
    _netSub ??= connectivity.changes.listen((_) => _pump());
    await _pump();
  }

  // ------------------------------------------------------------------ enqueue

  /// Creates a download task. Reserves a credit atomically with the insert;
  /// without credits the task is stored as `waitingForReward`.
  Future<EnqueueResult> enqueueDownload({
    required MediaMetadata metadata,
    required String fileBaseName,
    required String formatId,
    ConversionOptions? options,
  }) async {
    if (!metadata.permission.isAllowed || metadata.directUrl == null) {
      throw const AppFailure(ErrorCode.notPermitted);
    }
    final id = newTaskId();
    final now = DateTime.now();
    var task = DownloadTask(
      id: id,
      kind: TaskKind.download,
      platform: metadata.source.platform,
      source: metadata.directUrl.toString(),
      title: metadata.title ?? fileBaseName,
      fileBaseName: FileNameSanitizer.sanitizeBase(fileBaseName),
      status: DownloadStatus.queued,
      createdAt: now,
      updatedAt: now,
      mediaKind: metadata.kind,
      formatId: formatId,
      optionsJson: options?.encode(),
      thumbnailUrl: metadata.thumbnailUrl?.toString(),
      totalBytes: metadata.sizeBytes,
      creditReserved: true,
    );
    final status = await tasks.db.transaction((txn) async {
      final r = await credits.reserve(id, executor: txn);
      if (!r.ok) {
        task = task.copyWith(status: DownloadStatus.waitingForReward, creditReserved: false);
      }
      await tasks.insert(task, executor: txn);
      return r.ok ? EnqueueStatus.queued : EnqueueStatus.needsCredit;
    });
    tasks.notifyChanged();
    credits.notifyChanged();
    await _askNotificationPermission();
    unawaited(_pump());
    return EnqueueResult(status, id);
  }

  /// Converts a local file (free – no credit).
  Future<String> enqueueConversion({
    required String inputPath,
    required String title,
    required String fileBaseName,
    required MediaKind sourceKind,
    required ConversionOptions options,
  }) async {
    final id = newTaskId();
    final now = DateTime.now();
    await tasks.insert(DownloadTask(
      id: id,
      kind: TaskKind.conversion,
      platform: SourcePlatform.local,
      source: inputPath,
      title: title,
      fileBaseName: FileNameSanitizer.sanitizeBase(fileBaseName),
      status: DownloadStatus.queued,
      createdAt: now,
      updatedAt: now,
      mediaKind: sourceKind,
      formatId: options.format.name,
      optionsJson: options.encode(),
    ));
    await _askNotificationPermission();
    unawaited(_pump());
    return id;
  }

  Future<void> _askNotificationPermission() async {
    if (_notifPermissionAsked || !settings().notifications) return;
    _notifPermissionAsked = true;
    try {
      await bridge.requestNotificationPermission();
    } catch (_) {}
  }

  // ----------------------------------------------------------------- controls

  /// Tries to reserve a credit for a task that waits for one.
  Future<bool> unlockWaiting(String id) async {
    final t = await tasks.byId(id);
    if (t == null || t.status != DownloadStatus.waitingForReward) return false;
    final ok = await tasks.db.transaction((txn) async {
      final r = await credits.reserve(id, executor: txn);
      if (!r.ok) return false;
      await txn.update('tasks', t.copyWith(status: DownloadStatus.queued, creditReserved: true).toRow(),
          where: 'id = ?', whereArgs: [id]);
      return true;
    });
    tasks.notifyChanged();
    credits.notifyChanged();
    if (ok) unawaited(_pump());
    return ok;
  }

  Future<void> pause(String id) async {
    final t = await tasks.byId(id);
    if (t == null) return;
    if (_running.contains(id) && t.status == DownloadStatus.downloading) {
      _pauseRequested.add(id);
      await registry.byPlatform(t.platform).cancel(id);
    } else if (t.status == DownloadStatus.queued) {
      await tasks.update(t.copyWith(status: DownloadStatus.paused));
    }
  }

  Future<void> resume(String id) async {
    final t = await tasks.byId(id);
    if (t == null || t.status != DownloadStatus.paused) return;
    await tasks.update(t.copyWith(status: DownloadStatus.queued));
    unawaited(_pump());
  }

  Future<void> cancel(String id) async {
    final t = await tasks.byId(id);
    if (t == null || t.status.isFinished) return;
    if (_running.contains(id)) {
      _cancelRequested.add(id);
      if (t.kind == TaskKind.download) await registry.byPlatform(t.platform).cancel(id);
      await conversion.cancel(id);
      return;
    }
    await credits.refund(id);
    await storage.cleanupTask(id);
    await tasks.update(t.copyWith(status: DownloadStatus.cancelled, creditReserved: false));
  }

  /// Re-queues a failed/cancelled task. Downloads need a new credit (the
  /// previous one was refunded); without credits it waits for a reward.
  Future<EnqueueStatus> retry(String id) async {
    final t = await tasks.byId(id);
    if (t == null || !(t.status == DownloadStatus.failed || t.status == DownloadStatus.cancelled)) {
      return EnqueueStatus.queued;
    }
    await storage.cleanupTask(id);
    if (t.kind == TaskKind.conversion) {
      await tasks.update(t.copyWith(status: DownloadStatus.queued, receivedBytes: 0, attempts: 0, clearError: true));
      unawaited(_pump());
      return EnqueueStatus.queued;
    }
    final status = await tasks.db.transaction((txn) async {
      final r = await credits.reserve(id, executor: txn);
      final next = t.copyWith(
        status: r.ok ? DownloadStatus.queued : DownloadStatus.waitingForReward,
        creditReserved: r.ok,
        receivedBytes: 0,
        attempts: 0,
        clearError: true,
      );
      await txn.update('tasks', next.toRow(), where: 'id = ?', whereArgs: [id]);
      return r.ok ? EnqueueStatus.queued : EnqueueStatus.needsCredit;
    });
    tasks.notifyChanged();
    credits.notifyChanged();
    unawaited(_pump());
    return status;
  }

  Future<void> remove(String id) async {
    final t = await tasks.byId(id);
    if (t == null) return;
    if (!t.status.isFinished) await cancel(id);
    await credits.refund(id); // no-op unless still reserved
    await storage.cleanupTask(id);
    await tasks.delete(id);
  }

  // -------------------------------------------------------------------- engine

  Future<bool> _networkOk() async {
    final type = await connectivity.current();
    if (type == NetworkType.none) return false;
    if (settings().wifiOnly && type != NetworkType.wifi) return false;
    return true;
  }

  Future<void> _pump() async {
    if (_disposed) return;
    if (_pumping) {
      _pumpAgain = true;
      return;
    }
    _pumping = true;
    try {
      do {
        _pumpAgain = false;
        if (_disposed) return;
        final limit = settings().maxConcurrent.clamp(1, AppConstants.maxConcurrentDownloadsLimit);
        final queued = await tasks.byStatuses([DownloadStatus.queued]);
        bool? net;
        for (final t in queued) {
          if (_running.length >= limit) break;
          if (_running.contains(t.id)) continue;
          if (t.kind == TaskKind.download) {
            net ??= await _networkOk();
            if (!net) continue;
          }
          _running.add(t.id);
          unawaited(_run(t).whenComplete(() {
            _running.remove(t.id);
            _progress.remove(t.id);
            _emitProgress();
            unawaited(_pump().catchError((Object e) => debugPrint('queue pump failed: $e')));
          }));
        }
      } while (_pumpAgain);
    } finally {
      _pumping = false;
    }
    if (_disposed) return;
    await _updateForeground(force: true);
  }

  void _emitProgress() {
    if (!_progressCtrl.isClosed) _progressCtrl.add(Map.unmodifiable(_progress));
  }

  Future<void> _updateForeground({bool force = false}) async {
    final now = DateTime.now();
    if (!force && now.difference(_lastFg) < const Duration(seconds: 1)) return;
    _lastFg = now;
    try {
      if (_running.isEmpty) {
        if (_fgActive) {
          _fgActive = false;
          await bridge.stopForegroundWork();
        }
        return;
      }
      final t = texts();
      final first = _progress.values.firstOrNull;
      final percent = first?.fraction == null ? null : (first!.fraction! * 100).round();
      final active = await tasks.byId(_running.first);
      final title = t.activeTitle(_running.length);
      final text = t.progressText(active?.title ?? '', percent);
      if (!_fgActive) {
        _fgActive = true;
        await bridge.startForegroundWork(title: title, text: text, progress: percent);
      } else {
        await bridge.updateForegroundWork(title: title, text: text, progress: percent);
      }
    } catch (e) {
      debugPrint('foreground update failed: $e');
    }
  }

  void _report(String id, ProgressPhase phase, int received, int? total, SpeedMeter? meter, {double? fraction}) {
    meter?.add(received);
    _progress[id] = DownloadProgress(
      taskId: id,
      phase: phase,
      receivedBytes: received,
      totalBytes: total,
      bytesPerSecond: meter?.bytesPerSecond,
      eta: meter?.eta(received, total),
      fraction: fraction ?? ((total != null && total > 0) ? (received / total).clamp(0.0, 1.0) : null),
    );
  }

  Future<void> _run(DownloadTask initial) async {
    final id = initial.id;
    var task = initial;
    final dir = storage.taskDir(id);
    try {
      File input;
      String inputMime;
      String inputName;

      if (task.kind == TaskKind.download) {
        final adapter = registry.byPlatform(task.platform);
        final options = ConversionOptions.fromJson(task.options);
        await storage.ensureFreeSpace((task.totalBytes ?? 0) * (options != null ? 2 : 1));
        task = task.copyWith(status: DownloadStatus.downloading, clearError: true);
        await tasks.update(task);
        final dest = File('${dir.path}/download.part');
        final meter = SpeedMeter();
        var lastEmit = DateTime.fromMillisecondsSinceEpoch(0);
        var lastPersist = DateTime.now();
        var lastReceived = 0;
        int? lastTotal;

        final result = await _withRetry(id, onRetry: () async {
          task = task.copyWith(attempts: task.attempts + 1);
          await tasks.update(task);
        }, () async {
          final resumeFrom = await dest.exists() ? await dest.length() : 0;
          return adapter.download(
            DownloadRequest(
              taskId: id,
              url: Uri.parse(task.source),
              destination: dest,
              resumeFromBytes: resumeFrom,
            ),
            onProgress: (received, total) {
              lastReceived = received;
              lastTotal = total;
              final now = DateTime.now();
              if (now.difference(lastEmit) >= AppConstants.progressThrottle) {
                lastEmit = now;
                _report(id, ProgressPhase.downloading, received, total, meter);
                _emitProgress();
                unawaited(_updateForeground());
              }
              if (now.difference(lastPersist) > const Duration(seconds: 2)) {
                lastPersist = now;
                unawaited(tasks.update(task.copyWith(receivedBytes: received, totalBytes: total)));
              }
            },
          );
        });
        task = task.copyWith(receivedBytes: lastReceived, totalBytes: lastTotal ?? result.bytes);
        input = result.file;
        inputMime = result.mimeType;
        inputName = result.fileName;
      } else {
        input = File(task.source);
        if (!await input.exists()) throw const AppFailure(ErrorCode.contentUnavailable);
        inputMime = LocalFileAdapter.mimeForPath(task.source) ?? 'application/octet-stream';
        inputName = task.source.split('/').last;
        await storage.ensureFreeSpace(await input.length());
      }

      // ------------------------------------------------------ conversion
      var outFile = input;
      var outMime = inputMime;
      var outKind = task.mediaKind == MediaKind.unknown ? MediaKind.fromMime(inputMime) : task.mediaKind;
      var (_, ext) = FileNameSanitizer.split(inputName);
      final options = ConversionOptions.fromJson(task.options);
      if (options != null) {
        if (_cancelRequested.contains(id)) throw const AppFailure(ErrorCode.cancelled);
        task = task.copyWith(status: DownloadStatus.converting);
        await tasks.update(task);
        _report(id, ProgressPhase.converting, 0, null, null, fraction: 0);
        _emitProgress();
        outFile = await conversion.convert(
          jobId: id,
          input: input.path,
          outputDir: Directory('${dir.path}/out'),
          baseName: task.fileBaseName,
          options: options,
          onProgress: (f) {
            _report(id, ProgressPhase.converting, 0, null, null, fraction: f);
            _emitProgress();
            unawaited(_updateForeground());
          },
        );
        outMime = options.format.mimeType;
        outKind = options.format.isAudio ? MediaKind.audio : MediaKind.video;
        ext = options.format.extension;
      }
      if (_cancelRequested.contains(id)) throw const AppFailure(ErrorCode.cancelled);

      // ------------------------------------------------------------ save
      _report(id, ProgressPhase.saving, 0, null, null);
      _emitProgress();
      final displayName = FileNameSanitizer.build(task.fileBaseName, ext.isEmpty ? 'bin' : ext);
      final saved = await storage.publish(
        file: outFile,
        displayName: displayName,
        mimeType: outMime,
        kind: outKind,
        treeUri: settings().saveTreeUri,
      );
      final probe = options != null ? null : await _safeProbe(outFile.path);
      await library.insert(LibraryItem(
        id: 0,
        uri: saved.uri,
        displayName: saved.displayName,
        mimeType: outMime,
        kind: outKind,
        platform: task.platform,
        sizeBytes: saved.sizeBytes > 0 ? saved.sizeBytes : await _len(outFile),
        createdAt: DateTime.now(),
        durationMs: probe?.inMilliseconds,
        sourceUrl: task.kind == TaskKind.download ? task.source : null,
        taskId: id,
        converted: options != null,
      ));
      if (task.creditReserved) await credits.consume(id);
      task = task.copyWith(status: DownloadStatus.completed, outputUri: saved.uri, outputName: saved.displayName);
      await tasks.update(task);
      await storage.cleanupTask(id);
      await _notify(texts().completedTitle(), saved.displayName, id);
    } on AppFailure catch (e) {
      await _handleFailure(task, e);
    } catch (e, st) {
      debugPrint('task $id failed: $e\n$st');
      await _handleFailure(task, AppFailure(ErrorCode.unknown, detail: '$e'));
    } finally {
      // Control requests apply to this run only (a later retry starts clean).
      _pauseRequested.remove(id);
      _cancelRequested.remove(id);
    }
  }

  Future<Duration?> _safeProbe(String path) async {
    try {
      return (await conversion.probe(path))?.duration;
    } catch (_) {
      return null;
    }
  }

  Future<int> _len(File f) async {
    try {
      return await f.length();
    } catch (_) {
      return 0;
    }
  }

  Future<void> _handleFailure(DownloadTask task, AppFailure e) async {
    final id = task.id;
    if (e.code == ErrorCode.cancelled && _pauseRequested.remove(id)) {
      final dest = File('${storage.taskDir(id).path}/download.part');
      final received = await dest.exists() ? await dest.length() : 0;
      await tasks.update(task.copyWith(status: DownloadStatus.paused, receivedBytes: received));
      return;
    }
    final cancelRequested = _cancelRequested.remove(id);
    final wasCancel = e.code == ErrorCode.cancelled || cancelRequested;
    // Never lose a credit because of a failure or cancellation.
    if (task.creditReserved) await credits.refund(id);
    await storage.cleanupTask(id);
    await tasks.update(task.copyWith(
      status: wasCancel ? DownloadStatus.cancelled : DownloadStatus.failed,
      errorCode: wasCancel ? null : e.code,
      creditReserved: false,
    ));
    if (!wasCancel) await _notify(texts().failedTitle(), task.title, id);
  }

  Future<void> _notify(String title, String body, String id) async {
    if (!settings().notifications) return;
    try {
      await bridge.showNotification(id: id.hashCode & 0x7fffffff, title: title, body: body);
    } catch (_) {}
  }

  /// Retries transient failures (network loss, timeouts, 5xx) with back-off.
  Future<T> _withRetry<T>(String id, Future<T> Function() action, {required Future<void> Function() onRetry}) async {
    var attempt = 0;
    while (true) {
      try {
        return await action();
      } on AppFailure catch (e) {
        final stop = _pauseRequested.contains(id) || _cancelRequested.contains(id);
        if (stop || !e.isTransient || attempt >= AppConstants.maxAutoRetries) {
          if (e.isTransient && !stop) {
            final net = await connectivity.current();
            if (net == NetworkType.none) throw const AppFailure(ErrorCode.noConnection);
          }
          rethrow;
        }
        attempt++;
        await onRetry();
        await Future<void>.delayed(retryBaseDelay * (1 << (attempt - 1)));
        // Wait (bounded) for connectivity to come back.
        for (var i = 0; i < 30 && await connectivity.current() == NetworkType.none; i++) {
          if (_cancelRequested.contains(id) || _pauseRequested.contains(id)) break;
          await Future<void>.delayed(const Duration(seconds: 2));
        }
      }
    }
  }

  /// Ids of tasks that still need their working folder.
  Future<Set<String>> activeTaskIds() async =>
      (await tasks.byStatuses([
        DownloadStatus.queued,
        DownloadStatus.downloading,
        DownloadStatus.converting,
        DownloadStatus.paused,
      ]))
          .map((t) => t.id)
          .toSet();

  Future<void> dispose() async {
    _disposed = true;
    await _netSub?.cancel();
    await _progressCtrl.close();
  }
}
