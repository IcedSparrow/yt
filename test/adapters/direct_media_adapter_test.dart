import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/errors/app_failure.dart';
import 'package:mediaconvert/core/networking/safe_http_client.dart';
import 'package:mediaconvert/core/security/url_validator.dart';
import 'package:mediaconvert/platforms/direct_media/direct_media_adapter.dart';
import 'package:mediaconvert/shared/models/download_models.dart';
import 'package:mediaconvert/shared/models/media_models.dart';

Matcher failsWith(ErrorCode c) => throwsA(isA<AppFailure>().having((e) => e.code, 'code', c));

/// Local server emulating a media CDN.
class MediaServer {
  late HttpServer server;
  final payload = List<int>.generate(300 * 1024, (i) => Random(i).nextInt(256));
  final rangeRequests = <String?>[];
  bool honourRange = true;

  Uri url(String path) => Uri.parse('http://127.0.0.1:${server.port}$path');

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      final res = req.response;
      final p = req.uri.path;
      if (p == '/video.mp4') {
        res.headers
          ..contentType = ContentType('video', 'mp4')
          ..set('accept-ranges', 'bytes')
          ..set('content-disposition', 'attachment; filename="Holiday clip.mp4"');
        final range = req.headers.value('range');
        rangeRequests.add(range);
        if (range != null && honourRange && req.method == 'GET') {
          final start = int.parse(RegExp(r'bytes=(\d+)-').firstMatch(range)!.group(1)!);
          if (start >= payload.length) {
            res.statusCode = 416;
            await res.close();
            return;
          }
          res.statusCode = 206;
          res.headers.set('content-range', 'bytes $start-${payload.length - 1}/${payload.length}');
          res.contentLength = payload.length - start;
          if (req.method != 'HEAD') res.add(payload.sublist(start));
        } else {
          res.contentLength = payload.length;
          if (req.method != 'HEAD') {
            // Stream in chunks so progress is observable.
            for (var i = 0; i < payload.length; i += 32 * 1024) {
              res.add(payload.sublist(i, min(i + 32 * 1024, payload.length)));
              await res.flush();
            }
          }
        }
      } else if (p == '/slow.mp4') {
        res.headers.contentType = ContentType('video', 'mp4');
        res.contentLength = 10 * 1024 * 1024;
        try {
          for (var i = 0; i < 1000; i++) {
            res.add(List.filled(8 * 1024, 1));
            await res.flush();
            await Future<void>.delayed(const Duration(milliseconds: 20));
          }
        } catch (_) {}
      } else if (p == '/page') {
        res.headers.contentType = ContentType.html;
        res.write('<html></html>');
      } else if (p == '/redirect') {
        res.statusCode = 302;
        res.headers.set('location', '/video.mp4');
      } else if (p == '/loop') {
        res.statusCode = 302;
        res.headers.set('location', '/loop');
      } else if (p == '/to-private') {
        res.statusCode = 302;
        res.headers.set('location', 'https://192.168.1.1/admin');
      } else if (p == '/no-head.mp3') {
        if (req.method == 'HEAD') {
          res.statusCode = 405;
        } else {
          res.headers.contentType = ContentType('audio', 'mpeg');
          res.statusCode = 206;
          res.headers.set('content-range', 'bytes 0-0/5000');
          res.contentLength = 1;
          res.add([1]);
        }
      } else {
        res.statusCode = 404;
      }
      await res.close();
    });
  }
}

void main() {
  final srv = MediaServer();
  late Directory tmp;
  final http = SafeHttpClient(validator: const UrlValidator(allowLoopbackHttpForTests: true));
  final adapter = DirectMediaAdapter(http);

  setUpAll(srv.start);
  tearDownAll(() => srv.server.close(force: true));
  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('mc_dl_');
    srv.honourRange = true;
    srv.rangeRequests.clear();
  });
  tearDown(() => tmp.delete(recursive: true));

  Future<MediaMetadata> meta(String path) async => adapter.fetchMetadata(await adapter.validateUrl(srv.url(path)));

  test('metadata: type, size, name and range support from headers only', () async {
    final m = await meta('/video.mp4');
    expect(m.permission.status, PermissionStatus.allowed);
    expect(m.kind, MediaKind.video);
    expect(m.sizeBytes, srv.payload.length);
    expect(m.fileName, 'Holiday clip.mp4');
    expect(m.supportsRangeRequests, isTrue);
  });

  test('HTML pages are not treated as media', () async {
    final m = await meta('/page');
    expect(m.permission.status, PermissionStatus.unavailable);
    expect(m.permission.reason, PermissionReason.unsupportedContent);
  });

  test('servers rejecting HEAD fall back to a 1-byte ranged GET', () async {
    final m = await meta('/no-head.mp3');
    expect(m.kind, MediaKind.audio);
  });

  test('redirects are followed and validated', () async {
    final m = await meta('/redirect');
    expect(m.directUrl!.path, '/video.mp4');
    await expectLater(meta('/loop'), failsWith(ErrorCode.tooManyRedirects));
    await expectLater(meta('/to-private'), failsWith(ErrorCode.unsafeRedirect));
  });

  test('removed content -> contentUnavailable', () async {
    await expectLater(meta('/gone.mp4'), failsWith(ErrorCode.contentUnavailable));
  });

  test('download streams to disk with real, monotonic progress', () async {
    final progress = <int>[];
    int? total;
    final r = await adapter.download(
      DownloadRequest(taskId: 'a', url: srv.url('/video.mp4'), destination: File('${tmp.path}/a.part')),
      onProgress: (received, t) {
        progress.add(received);
        total = t;
      },
    );
    expect(await r.file.readAsBytes(), srv.payload);
    expect(r.bytes, srv.payload.length);
    expect(r.mimeType, 'video/mp4');
    expect(total, srv.payload.length);
    expect(progress.length, greaterThanOrEqualTo(2));
    expect(progress.first, 0);
    expect(progress.last, srv.payload.length);
    expect(progress, orderedEquals([...progress]..sort()));
  });

  test('resume continues from the partial file using a Range request', () async {
    final part = File('${tmp.path}/b.part')..writeAsBytesSync(srv.payload.sublist(0, 100000));
    final r = await adapter.download(
      DownloadRequest(taskId: 'b', url: srv.url('/video.mp4'), destination: part, resumeFromBytes: 100000),
      onProgress: (_, _) {},
    );
    expect(srv.rangeRequests.last, 'bytes=100000-');
    expect(await r.file.readAsBytes(), srv.payload);
  });

  test('server ignoring Range -> restart from zero, file still correct', () async {
    srv.honourRange = false;
    final part = File('${tmp.path}/c.part')..writeAsBytesSync(List.filled(5000, 9));
    final r = await adapter.download(
      DownloadRequest(taskId: 'c', url: srv.url('/video.mp4'), destination: part, resumeFromBytes: 5000),
      onProgress: (_, _) {},
    );
    expect(await r.file.readAsBytes(), srv.payload);
  });

  test('size limit is enforced before writing', () async {
    final dest = File('${tmp.path}/d.part');
    await expectLater(
      adapter.download(
          DownloadRequest(taskId: 'd', url: srv.url('/video.mp4'), destination: dest, maxBytes: 1000),
          onProgress: (_, _) {}),
      failsWith(ErrorCode.fileTooLarge),
    );
  });

  test('connection loss mid-transfer is reported (retryable), not as success', () async {
    // Raw socket: promises 100 000 bytes, sends 1 000, then drops the connection.
    final raw = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    raw.listen((sock) async {
      await sock.first;
      sock.add('HTTP/1.1 200 OK\r\nContent-Type: audio/mpeg\r\nContent-Length: 100000\r\n\r\n'.codeUnits);
      sock.add(List.filled(1000, 7));
      await sock.flush();
      sock.destroy();
    });
    addTearDown(raw.close);
    final f = adapter.download(
        DownloadRequest(
            taskId: 'e', url: Uri.parse('http://127.0.0.1:${raw.port}/t.mp3'), destination: File('${tmp.path}/e.part')),
        onProgress: (_, _) {});
    await expectLater(f, throwsA(isA<AppFailure>().having((e) => e.isTransient, 'transient', isTrue)));
  });

  test('cancel aborts the transfer', () async {
    final f = adapter.download(
        DownloadRequest(taskId: 'f', url: srv.url('/slow.mp4'), destination: File('${tmp.path}/f.part')),
        onProgress: (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await adapter.cancel('f');
    await expectLater(f, failsWith(ErrorCode.cancelled));
  });

  test('plain http is refused outside the loopback test server', () async {
    final strict = DirectMediaAdapter(SafeHttpClient());
    await expectLater(strict.validateUrl(Uri.parse('http://example.com/a.mp4')), failsWith(ErrorCode.insecureUrl));
  });
}
