import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/networking/safe_http_client.dart';
import 'package:mediaconvert/platforms/instagram/instagram_adapter.dart';
import 'package:mediaconvert/platforms/tiktok/tiktok_adapter.dart';
import 'package:mediaconvert/platforms/youtube/youtube_adapter.dart';
import 'package:mediaconvert/shared/models/media_models.dart';

import '../helpers/fake_dio.dart';

void main() {
  test('YouTube: public oEmbed metadata, download not permitted, import offered', () async {
    final dio = fakeDio((o) {
      expect(o.uri.host, 'www.youtube.com');
      expect(o.uri.path, '/oembed');
      return json({'title': 'Test video', 'author_name': 'Channel'});
    });
    final yt = YouTubeAdapter(SafeHttpClient(dio: dio), dataApiKey: '');
    final m = await yt.fetchMetadata(await yt.validateUrl(Uri.parse('https://youtu.be/dQw4w9WgXcQ')));
    expect(m.title, 'Test video');
    expect(m.author, 'Channel');
    expect(m.thumbnailUrl.toString(), contains('dQw4w9WgXcQ'));
    expect(m.duration, isNull, reason: 'duration only with an official API key');
    expect(m.permission.status, PermissionStatus.notPermitted);
    expect(m.permission.canImportOfficialFile, isTrue);
    expect(m.permission.openInAppUri.toString(), contains('dQw4w9WgXcQ'));
    expect(m.directUrl, isNull);
  });

  test('YouTube: removed/private video is reported as unavailable', () async {
    final yt = YouTubeAdapter(SafeHttpClient(dio: fakeDio((o) => json({}, status: 404))), dataApiKey: '');
    final m = await yt.fetchMetadata(await yt.validateUrl(Uri.parse('https://youtu.be/dQw4w9WgXcQ')));
    expect(m.permission.status, PermissionStatus.unavailable);
    expect(m.permission.reason, PermissionReason.removed);
  });

  test('YouTube: optional official Data API key adds the duration', () async {
    final dio = fakeDio((o) {
      if (o.uri.host == 'www.googleapis.com') {
        return json({
          'items': [
            {'contentDetails': {'duration': 'PT3M33S'}}
          ]
        });
      }
      return json({'title': 'T'});
    });
    final yt = YouTubeAdapter(SafeHttpClient(dio: dio), dataApiKey: 'key');
    final m = await yt.fetchMetadata(await yt.validateUrl(Uri.parse('https://youtu.be/dQw4w9WgXcQ')));
    expect(m.duration, const Duration(minutes: 3, seconds: 33));
  });

  test('TikTok: oEmbed metadata, download not permitted', () async {
    final dio = fakeDio((o) {
      expect(o.uri.host, 'www.tiktok.com');
      return json({'title': 'Clip', 'author_name': 'creator', 'thumbnail_url': 'https://p16.example/t.jpg'});
    });
    final tt = TikTokAdapter(SafeHttpClient(dio: dio));
    final m = await tt.fetchMetadata(
        await tt.validateUrl(Uri.parse('https://www.tiktok.com/@creator/video/7234567890123456789')));
    expect(m.title, 'Clip');
    expect(m.permission.status, PermissionStatus.notPermitted);
  });

  test('Instagram: no network request at all (oEmbed needs a Meta token)', () async {
    final adapter = FakeHttpAdapterCounter();
    final ig = InstagramAdapter(SafeHttpClient(dio: fakeDio(adapter.call)));
    final m = await ig.fetchMetadata(await ig.validateUrl(Uri.parse('https://www.instagram.com/reel/C1a2B3c4D5e/')));
    expect(adapter.calls, 0);
    expect(m.permission.status, PermissionStatus.notPermitted);
    expect(m.permission.canImportOfficialFile, isTrue);
  });
}

class FakeHttpAdapterCounter {
  int calls = 0;
  ({int status, String body, Map<String, List<String>> headers}) call(Object _) {
    calls++;
    return json({});
  }
}
