import '../../core/errors/app_failure.dart';
import '../../core/media/media_source_adapter.dart';
import '../../shared/models/media_models.dart';
import '../common/restricted_platform_adapter.dart';

/// Facebook: public videos, Reels, share links, posts with media.
///
/// Facebook's Terms forbid automated access/collection, and Meta's oEmbed
/// endpoint requires an app access token. The adapter recognises links and
/// offers official alternatives: open in Facebook, or import a video that
/// the owner downloaded with Facebook's own "Download video" feature.
class FacebookAdapter extends RestrictedPlatformAdapter {
  FacebookAdapter(super.http);

  @override
  SourcePlatform get platform => SourcePlatform.facebook;

  @override
  Set<String> get hosts => const {'facebook.com', 'fb.watch', 'fb.com'};

  @override
  AdapterCapabilities getCapabilities() => const AdapterCapabilities(
        metadata: false,
        download: false,
        contentTypes: {MediaContentType.video, MediaContentType.reel, MediaContentType.post},
        officialImport: true,
      );

  @override
  Future<MediaSource> validateUrl(Uri uri) async {
    final host = RestrictedPlatformAdapter.normaliseHost(uri.host);
    final s = uri.pathSegments.where((e) => e.isNotEmpty).toList();
    final canonical = uri.replace(scheme: 'https', fragment: '');
    if (host == 'fb.watch' && s.isNotEmpty) {
      return MediaSource(platform: platform, uri: canonical, contentType: MediaContentType.video, contentId: s.first);
    }
    if (s.isEmpty) throw const AppFailure(ErrorCode.unsupportedUrl);
    if (s.first == 'watch' && uri.queryParameters['v'] != null) {
      return MediaSource(
          platform: platform, uri: canonical, contentType: MediaContentType.video, contentId: uri.queryParameters['v']);
    }
    if (s.first == 'reel' && s.length > 1) {
      return MediaSource(platform: platform, uri: canonical, contentType: MediaContentType.reel, contentId: s[1]);
    }
    if (s.first == 'share' && s.length > 2) {
      final type = switch (s[1]) {
        'v' => MediaContentType.video,
        'r' => MediaContentType.reel,
        _ => MediaContentType.post,
      };
      return MediaSource(platform: platform, uri: canonical, contentType: type, contentId: s[2]);
    }
    final videoIdx = s.indexOf('videos');
    if (videoIdx >= 0 && videoIdx + 1 < s.length) {
      return MediaSource(
          platform: platform, uri: canonical, contentType: MediaContentType.video, contentId: s.last);
    }
    if (s.contains('posts') || s.first == 'photo' || s.first == 'photo.php' || s.first == 'permalink.php') {
      return MediaSource(platform: platform, uri: canonical, contentType: MediaContentType.post);
    }
    throw const AppFailure(ErrorCode.unsupportedUrl);
  }

  @override
  Future<MediaMetadata> fetchMetadata(MediaSource source) async => MediaMetadata(
        source: source,
        permission: restrictedPermission(source.uri),
        kind: source.contentType == MediaContentType.post ? MediaKind.unknown : MediaKind.video,
      );
}
