import '../../core/errors/app_failure.dart';
import '../../core/media/media_source_adapter.dart';
import '../../shared/models/media_models.dart';
import '../common/restricted_platform_adapter.dart';

/// Instagram: Reels, posts, photos, carousels (IGTV), stories.
///
/// Instagram's Terms of Use prohibit automated collection of content, the
/// Graph API only exposes the media of the authenticated business account,
/// and Meta's oEmbed endpoint requires a registered app access token. The
/// adapter therefore recognises links and their content type but does not
/// fetch or download media. Alternative: Instagram's own "Download" option
/// for public Reels (where the creator allows it) and importing that file.
class InstagramAdapter extends RestrictedPlatformAdapter {
  InstagramAdapter(super.http);

  static final RegExp _code = RegExp(r'^[A-Za-z0-9_-]{5,64}$');

  @override
  SourcePlatform get platform => SourcePlatform.instagram;

  @override
  Set<String> get hosts => const {'instagram.com', 'instagr.am'};

  @override
  AdapterCapabilities getCapabilities() => const AdapterCapabilities(
        metadata: false,
        download: false,
        contentTypes: {
          MediaContentType.reel,
          MediaContentType.post,
          MediaContentType.photo,
          MediaContentType.carousel,
          MediaContentType.video,
          MediaContentType.story,
        },
        officialImport: true,
      );

  @override
  Future<MediaSource> validateUrl(Uri uri) async {
    final s = uri.pathSegments.where((e) => e.isNotEmpty).toList();
    // Supports /p/X, /reel/X, /reels/X, /tv/X, /{user}/p/X, /{user}/reel/X,
    // /stories/{user}/{id}
    for (var i = 0; i < s.length - 1; i++) {
      final kind = s[i];
      final code = s[i + 1];
      final type = switch (kind) {
        'reel' || 'reels' => MediaContentType.reel,
        'p' => MediaContentType.post,
        'tv' => MediaContentType.video,
        _ => null,
      };
      if (type != null && _code.hasMatch(code)) {
        return MediaSource(
          platform: platform,
          uri: Uri.https('www.instagram.com', '/$kind/$code/'),
          contentType: type,
          contentId: code,
        );
      }
      if (kind == 'stories' && i + 2 < s.length) {
        return MediaSource(
          platform: platform,
          uri: Uri.https('www.instagram.com', '/stories/${s[i + 1]}/${s[i + 2]}/'),
          contentType: MediaContentType.story,
          contentId: s[i + 2],
        );
      }
    }
    throw const AppFailure(ErrorCode.unsupportedUrl);
  }

  @override
  Future<MediaMetadata> fetchMetadata(MediaSource source) async => MediaMetadata(
        source: source,
        // Stories are ephemeral and often restricted to followers.
        permission: source.contentType == MediaContentType.story
            ? unavailablePermission(PermissionReason.privateOrLogin, source.uri)
            : restrictedPermission(source.uri),
        kind: source.contentType == MediaContentType.post ? MediaKind.unknown : MediaKind.video,
      );
}
