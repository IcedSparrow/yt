import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/errors/app_failure.dart';
import 'package:mediaconvert/core/media/media_source_adapter.dart';
import 'package:mediaconvert/core/networking/safe_http_client.dart';
import 'package:mediaconvert/platforms/direct_media/direct_media_adapter.dart';
import 'package:mediaconvert/platforms/facebook/facebook_adapter.dart';
import 'package:mediaconvert/platforms/instagram/instagram_adapter.dart';
import 'package:mediaconvert/platforms/tiktok/tiktok_adapter.dart';
import 'package:mediaconvert/platforms/twitter/twitter_adapter.dart';
import 'package:mediaconvert/platforms/youtube/youtube_adapter.dart';
import 'package:mediaconvert/shared/models/download_models.dart';
import 'package:mediaconvert/shared/models/media_models.dart';

import '../helpers/fake_dio.dart';

void main() {
  final http = SafeHttpClient(dio: fakeDio((o) {
    // vm.tiktok.com short link -> canonical video URL
    if (o.uri.host == 'vm.tiktok.com') {
      return (status: 301, body: '', headers: {
        'location': ['https://www.tiktok.com/@creator/video/7234567890123456789?is_from_webapp=1']
      });
    }
    return json({});
  }));
  final registry = AdapterRegistry([
    YouTubeAdapter(http, dataApiKey: ''),
    InstagramAdapter(http),
    FacebookAdapter(http),
    TikTokAdapter(http),
    TwitterAdapter(http),
    DirectMediaAdapter(http),
  ]);

  Future<MediaSource> recognise(String url) => registry.recognise(Uri.parse(url));

  final cases = <String, (SourcePlatform, MediaContentType?)>{
    'https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=10': (SourcePlatform.youtube, MediaContentType.video),
    'https://youtu.be/dQw4w9WgXcQ': (SourcePlatform.youtube, MediaContentType.video),
    'https://m.youtube.com/shorts/abcdefghijk': (SourcePlatform.youtube, MediaContentType.short),
    'https://www.instagram.com/reel/C1a2B3c4D5e/': (SourcePlatform.instagram, MediaContentType.reel),
    'https://www.instagram.com/p/C1a2B3c4D5e/': (SourcePlatform.instagram, MediaContentType.post),
    'https://www.facebook.com/watch?v=123456789': (SourcePlatform.facebook, MediaContentType.video),
    'https://fb.watch/abcDEF123/': (SourcePlatform.facebook, MediaContentType.video),
    'https://www.facebook.com/reel/123456789': (SourcePlatform.facebook, MediaContentType.reel),
    'https://www.tiktok.com/@creator/video/7234567890123456789': (SourcePlatform.tiktok, MediaContentType.video),
    'https://vm.tiktok.com/ZMabc123/': (SourcePlatform.tiktok, MediaContentType.video),
    'https://x.com/someone/status/1234567890123456789': (SourcePlatform.twitter, MediaContentType.tweet),
    'https://twitter.com/someone/status/1234567890123456789?s=20': (SourcePlatform.twitter, MediaContentType.tweet),
    'https://cdn.example.org/files/clip.mp4': (SourcePlatform.direct, MediaContentType.file),
  };

  cases.forEach((url, expected) {
    test('detects $url', () async {
      final s = await recognise(url);
      expect(s.platform, expected.$1);
      expect(s.contentType, expected.$2);
    });
  });

  test('canonicalises YouTube links and strips tracking', () async {
    final s = await recognise('https://youtu.be/dQw4w9WgXcQ?si=tracking');
    expect(s.uri.toString(), 'https://www.youtube.com/watch?v=dQw4w9WgXcQ');
    expect(s.contentId, 'dQw4w9WgXcQ');
  });

  test('TikTok short link is resolved via validated redirects', () async {
    final s = await recognise('https://vm.tiktok.com/ZMabc123/');
    expect(s.contentId, '7234567890123456789');
  });

  test('platform pages that are not media are rejected', () async {
    for (final url in [
      'https://www.youtube.com/@channel',
      'https://www.youtube.com/watch?v=short',
      'https://www.instagram.com/someprofile/',
      'https://x.com/someone',
      'https://www.tiktok.com/@creator',
    ]) {
      await expectLater(recognise(url), throwsA(isA<AppFailure>().having((e) => e.code, 'code', ErrorCode.unsupportedUrl)),
          reason: url);
    }
  });

  test('restricted platforms never download (no fictional support)', () async {
    final dest = File('${Directory.systemTemp.path}/mc_never_written.bin');
    for (final a in registry.adapters.where((a) => a.platform != SourcePlatform.direct)) {
      expect(a.getCapabilities().download, isFalse, reason: a.platform.name);
      expect(a.getCapabilities().officialImport, isTrue);
      await expectLater(
        a.download(DownloadRequest(taskId: 't', url: Uri.parse('https://example.com/x'), destination: dest),
            onProgress: (_, _) {}),
        throwsA(isA<AppFailure>().having((e) => e.code, 'code', ErrorCode.notPermitted)),
      );
    }
    expect(dest.existsSync(), isFalse);
  });
}
