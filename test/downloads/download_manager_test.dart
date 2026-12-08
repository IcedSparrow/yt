import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/ads/ad_config.dart';
import 'package:mediaconvert/core/ads/download_credit_service.dart';
import 'package:mediaconvert/core/ads/reward_repository.dart';
import 'package:mediaconvert/core/database/app_database.dart';
import 'package:mediaconvert/core/errors/app_failure.dart';
import 'package:mediaconvert/core/media/conversion_engine.dart';
import 'package:mediaconvert/core/media/media_source_adapter.dart';
import 'package:mediaconvert/core/media/web_media_engine.dart';
import 'package:mediaconvert/core/networking/connectivity_service.dart';
import 'package:mediaconvert/core/networking/safe_http_client.dart';
import 'package:mediaconvert/core/security/url_validator.dart';
import 'package:mediaconvert/core/storage/storage_service.dart';
import 'package:mediaconvert/features/downloads/domain/download_manager.dart';
import 'package:mediaconvert/platforms/direct_media/direct_media_adapter.dart';
import 'package:mediaconvert/platforms/local_files/local_file_adapter.dart';
import 'package:mediaconvert/shared/models/app_settings.dart';
import 'package:mediaconvert/shared/models/download_models.dart';
import 'package:mediaconvert/shared/models/media_models.dart';
import 'package:mediaconvert/shared/repositories/library_repository.dart';
import 'package:mediaconvert/shared/repositories/task_repository.dart';

import '../helpers/fakes.dart';
import '../helpers/process_media_engine.dart';
import '../helpers/test_db.dart';

/// Small CDN: /ok.bin, /slow.bin (controllable), /flaky.bin (503 once), 404.
class Cdn {
  late HttpServer server;
  final body = List<int>.generate(64 * 1024, (i) => i % 251);
  bool slow = true;
  int flakyHits = 0;
  int maxParallel = 0;
  int _parallel = 0;
  File? wav;

  Uri url(String p) => Uri.parse('http://127.0.0.1:${server.port}$p');

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      final res = req.response;
      _parallel++;
      if (_parallel > maxParallel) maxParallel = _parallel;
      try {
        switch (req.uri.path) {
          case '/ok.bin':
            res.headers.contentType = ContentType('video', 'mp4');
            res.contentLength = body.length;
            res.add(body);
          case '/tone.wav':
            res.headers.contentType = ContentType('audio', 'wav');
            final bytes = await wav!.readAsBytes();
            res.contentLength = bytes.length;
            res.add(bytes);
          case '/slow.bin':
            res.headers.contentType = ContentType('video', 'mp4');
            res.contentLength = body.length * 40;
            for (var i = 0; i < 40; i++) {
              res.add(body);
              await res.flush();
              if (slow) await Future<void>.delayed(const Duration(milliseconds: 150));
            }
          case '/flaky.bin':
            flakyHits++;
            if (flakyHits == 1) {
              res.statusCode = 503;
            } else {
              res.headers.contentType = ContentType('video', 'mp4');
              res.contentLength = body.length;
              res.add(body);
            }
          default:
            res.statusCode = 404;
        }
        await res.close();
      } catch (_) {
        // client aborted
      } finally {
        _parallel--;
      }
    });
  }
}

void main() {
  final cdn = Cdn();
  late TestDb t;
  late AppDatabase db;
  late Directory root;
  late FakeBridge bridge;
  late FakeConnectivity net;
  late DownloadCreditService credits;
  late TaskRepository tasks;
  late LibraryRepository library;
  var settings = const AppSettings();
  final managers = <DownloadManager>[];

  setUpAll(() async {
    await cdn.start();
    if (ProcessMediaEngine.hostHasFfmpeg) {
      final dir = await Directory.systemTemp.createTemp('mc_wav_');
      cdn.wav = File('${dir.path}/tone.wav');
      await ffmpegGenerate(['-f', 'lavfi', '-i', 'sine=duration=3', cdn.wav!.path]);
    }
  });
  tearDownAll(() => cdn.server.close(force: true));

  DownloadManager buildManager({bool ffmpeg = false}) {
    final http = SafeHttpClient(validator: const UrlValidator(allowLoopbackHttpForTests: true));
    final engine = ffmpeg ? ProcessMediaEngine() : WebMediaEngine();
    final m = DownloadManager(
      tasks: tasks,
      library: library,
      credits: credits,
      registry: AdapterRegistry([LocalFileAdapter(engine), DirectMediaAdapter(http)]),
      conversion: ConversionEngine(engine),
      storage: StorageService(
          bridge: bridge, workRoot: Directory('${root.path}/work'), cacheRoot: Directory('${root.path}/cache')),
      connectivity: net,
      bridge: bridge,
      settings: () => settings,
      texts: TestTexts.new,
      retryBaseDelay: const Duration(milliseconds: 50),
    );
    managers.add(m);
    return m;
  }

  Future<void> openDb() async {
    db = await t.open();
    tasks = TaskRepository(db);
    library = LibraryRepository(db);
    credits = DownloadCreditService(
      RewardRepository(db),
      AdConfig.resolve(
          mode: AdsMode.test, adsEnabled: true, productionAndroidBannerId: '', productionAndroidRewardedId: ''),
    );
  }

  setUp(() async {
    settings = const AppSettings();
    cdn
      ..slow = true
      ..flakyHits = 0
      ..maxParallel = 0;
    t = await TestDb.create();
    root = await Directory.systemTemp.createTemp('mc_mgr_');
    bridge = FakeBridge(Directory('${root.path}/public'));
    net = FakeConnectivity();
    await openDb();
  });

  tearDown(() async {
    for (final m in managers) {
      await m.dispose();
    }
    managers.clear();
    await db.close();
    await t.dispose();
    await root.delete(recursive: true);
  });

  MediaMetadata meta(String path, {MediaKind kind = MediaKind.video}) => MediaMetadata(
        source: MediaSource(platform: SourcePlatform.direct, uri: cdn.url(path), contentType: MediaContentType.file),
        permission: const DownloadPermission.allowed(),
        kind: kind,
        title: 'clip',
        directUrl: cdn.url(path),
      );

  Future<DownloadTask> waitFor(String id, bool Function(DownloadTask t) done,
      {Duration timeout = const Duration(seconds: 20)}) async {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      final task = await tasks.byId(id);
      if (task != null && done(task)) return task;
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }
    throw TimeoutException('task $id: ${(await tasks.byId(id))?.status}');
  }

  Future<DownloadTask> finished(String id) => waitFor(id, (t) => t.status.isFinished);

  test('free download: reserved, downloaded, published, credit consumed', () async {
    final m = buildManager();
    final r = await m.enqueueDownload(metadata: meta('/ok.bin'), fileBaseName: 'My clip', formatId: 'original');
    expect(r.status, EnqueueStatus.queued);
    final task = await finished(r.taskId);
    expect(task.status, DownloadStatus.completed);
    expect(bridge.saved.single.displayName, 'My clip.bin');
    expect(await File.fromUri(Uri.parse(bridge.saved.single.uri)).readAsBytes(), cdn.body);
    final items = await library.all();
    expect(items.single.taskId, r.taskId);
    final s = await credits.snapshot();
    expect(s.freeRemainingToday, 0);
    expect(s.reserved, 0, reason: 'reservation consumed');
    expect(Directory('${root.path}/work/${r.taskId}').existsSync(), isFalse, reason: 'temp files cleaned');
    expect(bridge.notifications.single, startsWith('completed'));
  });

  test('without credits the task waits for a reward, then runs after a real grant', () async {
    final m = buildManager();
    await m.enqueueDownload(metadata: meta('/ok.bin'), fileBaseName: 'a', formatId: 'original');
    final r = await m.enqueueDownload(metadata: meta('/ok.bin'), fileBaseName: 'b', formatId: 'original');
    expect(r.status, EnqueueStatus.needsCredit);
    expect((await tasks.byId(r.taskId))!.status, DownloadStatus.waitingForReward);
    expect(await m.unlockWaiting(r.taskId), isFalse, reason: 'no credit yet');

    await credits.grantReward('nonce-1'); // what onUserEarnedReward does
    expect(await m.unlockWaiting(r.taskId), isTrue);
    expect((await finished(r.taskId)).status, DownloadStatus.completed);
    expect((await credits.snapshot()).bonusCredits, 0);
  });

  test('failed download refunds the credit and reports the reason', () async {
    final m = buildManager();
    final r = await m.enqueueDownload(metadata: meta('/missing.bin'), fileBaseName: 'x', formatId: 'original');
    final task = await finished(r.taskId);
    expect(task.status, DownloadStatus.failed);
    expect(task.errorCode, ErrorCode.contentUnavailable);
    expect((await credits.snapshot()).freeRemainingToday, 1, reason: 'credit refunded');
    expect(bridge.notifications.single, startsWith('failed'));
  });

  test('transient server error is retried automatically', () async {
    final m = buildManager();
    final r = await m.enqueueDownload(metadata: meta('/flaky.bin'), fileBaseName: 'f', formatId: 'original');
    final task = await finished(r.taskId);
    expect(task.status, DownloadStatus.completed);
    expect(task.attempts, 1);
    expect(cdn.flakyHits, 2);
  });

  test('cancel refunds the credit; retry afterwards completes (no stale cancel flag)', () async {
    final m = buildManager();
    final r = await m.enqueueDownload(metadata: meta('/slow.bin'), fileBaseName: 's', formatId: 'original');
    await waitFor(r.taskId, (t) => t.status == DownloadStatus.downloading);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await m.cancel(r.taskId);
    expect((await finished(r.taskId)).status, DownloadStatus.cancelled);
    expect((await credits.snapshot()).freeRemainingToday, 1);

    cdn.slow = false;
    expect(await m.retry(r.taskId), EnqueueStatus.queued);
    expect((await finished(r.taskId)).status, DownloadStatus.completed);
    expect((await credits.snapshot()).freeRemainingToday, 0);
  });

  test('pause keeps partial bytes and resume finishes the same task', () async {
    final m = buildManager();
    final r = await m.enqueueDownload(metadata: meta('/slow.bin'), fileBaseName: 'p', formatId: 'original');
    await waitFor(r.taskId, (t) => t.status == DownloadStatus.downloading);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await m.pause(r.taskId);
    final paused = await waitFor(r.taskId, (t) => t.status == DownloadStatus.paused);
    expect(paused.receivedBytes, greaterThan(0));
    expect(await credits.hasReservation(r.taskId), isTrue, reason: 'credit stays reserved while paused');
    cdn.slow = false;
    await m.resume(r.taskId);
    expect((await finished(r.taskId)).status, DownloadStatus.completed);
    expect(await File.fromUri(Uri.parse(bridge.saved.single.uri)).length(), cdn.body.length * 40);
  });

  test('respects the concurrency limit', () async {
    settings = const AppSettings(maxConcurrent: 1);
    final m = buildManager();
    for (var i = 0; i < 4; i++) {
      await credits.grantReward('n$i');
    }
    cdn.slow = true;
    final ids = <String>[];
    for (var i = 0; i < 3; i++) {
      ids.add((await m.enqueueDownload(metadata: meta('/slow.bin'), fileBaseName: 'c$i', formatId: 'original')).taskId);
    }
    var maxRunning = 0;
    final watch = Timer.periodic(const Duration(milliseconds: 20), (_) {
      if (m.runningIds.length > maxRunning) maxRunning = m.runningIds.length;
    });
    cdn.slow = false;
    for (final id in ids) {
      expect((await finished(id)).status, DownloadStatus.completed);
    }
    watch.cancel();
    expect(maxRunning, 1);
    expect(cdn.maxParallel, 1);
  });

  test('Wi-Fi only: waits on mobile data and starts when Wi-Fi returns', () async {
    settings = const AppSettings(wifiOnly: true);
    net.type = NetworkType.cellular;
    final m = buildManager();
    await m.restore(); // subscribes to connectivity changes
    final r = await m.enqueueDownload(metadata: meta('/ok.bin'), fileBaseName: 'w', formatId: 'original');
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect((await tasks.byId(r.taskId))!.status, DownloadStatus.queued);
    net.set(NetworkType.wifi);
    expect((await finished(r.taskId)).status, DownloadStatus.completed);
  });

  test('queue and reservations survive an app restart and resume', () async {
    var m = buildManager();
    final r = await m.enqueueDownload(metadata: meta('/slow.bin'), fileBaseName: 'restart', formatId: 'original');
    await waitFor(r.taskId, (t) => t.status == DownloadStatus.downloading);
    // Simulate the process being killed: drop the manager without cleanup.
    await m.dispose();
    managers.remove(m);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await db.close();

    await openDb(); // app starts again
    cdn.slow = false;
    m = buildManager();
    await m.restore();
    expect((await finished(r.taskId)).status, DownloadStatus.completed);
    final s = await credits.snapshot();
    expect(s.freeRemainingToday, 0);
    expect(s.reserved, 0);
  });

  test('restored download without a reservation waits for a credit instead of running for free', () async {
    final now = DateTime.now();
    await tasks.insert(DownloadTask(
      id: 'orphan',
      kind: TaskKind.download,
      platform: SourcePlatform.direct,
      source: cdn.url('/ok.bin').toString(),
      title: 'o',
      fileBaseName: 'o',
      status: DownloadStatus.queued,
      createdAt: now,
      updatedAt: now,
      mediaKind: MediaKind.video,
      formatId: 'original',
      creditReserved: true,
    ));
    final m = buildManager();
    await m.restore();
    expect((await tasks.byId('orphan'))!.status, DownloadStatus.waitingForReward);
  });

  test('insufficient storage is detected before downloading and refunds', () async {
    bridge.freeBytes = 1024;
    final m = buildManager();
    final r = await m.enqueueDownload(
        metadata: MediaMetadata(
          source: meta('/ok.bin').source,
          permission: const DownloadPermission.allowed(),
          kind: MediaKind.video,
          directUrl: cdn.url('/ok.bin'),
          sizeBytes: 50 * 1024 * 1024,
        ),
        fileBaseName: 'big',
        formatId: 'original');
    final task = await finished(r.taskId);
    expect(task.errorCode, ErrorCode.insufficientStorage);
    expect((await credits.snapshot()).freeRemainingToday, 1);
  });

  test('platforms that do not permit downloading cannot be enqueued', () async {
    final m = buildManager();
    final restricted = MediaMetadata(
      source: MediaSource(
          platform: SourcePlatform.youtube, uri: Uri.parse('https://youtu.be/x'), contentType: MediaContentType.video),
      permission: const DownloadPermission(
          status: PermissionStatus.notPermitted, reason: PermissionReason.platformTerms, canImportOfficialFile: true),
    );
    await expectLater(m.enqueueDownload(metadata: restricted, fileBaseName: 'x', formatId: 'original'),
        throwsA(isA<AppFailure>().having((e) => e.code, 'code', ErrorCode.notPermitted)));
    expect(await tasks.all(), isEmpty);
    expect((await credits.snapshot()).freeRemainingToday, 1);
  });

  group('with FFmpeg', skip: ProcessMediaEngine.hostHasFfmpeg ? false : 'requires ffmpeg', () {
    test('download + convert to MP3 consumes one credit', () async {
      final m = buildManager(ffmpeg: true);
      final r = await m.enqueueDownload(
        metadata: meta('/tone.wav', kind: MediaKind.audio),
        fileBaseName: 'tone',
        formatId: 'mp3',
        options: const ConversionOptions(format: OutputFormat.mp3, audioBitrateKbps: 128),
      );
      final task = await finished(r.taskId);
      expect(task.status, DownloadStatus.completed, reason: '${task.errorCode}');
      expect(bridge.saved.single.displayName, 'tone.mp3');
      final probe = await ProcessMediaEngine().probe(File.fromUri(Uri.parse(bridge.saved.single.uri)).path);
      expect(probe!.audioCodec, 'mp3');
      expect((await library.all()).single.converted, isTrue);
    });

    test('local conversion is free (no credit needed)', () async {
      final m = buildManager(ffmpeg: true);
      await m.enqueueDownload(metadata: meta('/ok.bin'), fileBaseName: 'use-free', formatId: 'original');
      expect((await credits.snapshot()).downloadsAvailable, 0);
      final id = await m.enqueueConversion(
        inputPath: cdn.wav!.path,
        title: 'tone',
        fileBaseName: 'tone-local',
        sourceKind: MediaKind.audio,
        options: const ConversionOptions(format: OutputFormat.ogg, audioBitrateKbps: 96),
      );
      final task = await finished(id);
      expect(task.status, DownloadStatus.completed, reason: '${task.errorCode}');
      expect(bridge.saved.map((s) => s.displayName), contains('tone-local.ogg'));
    });
  });
}
