import '../../core/errors/app_failure.dart';
import '../../core/media/media_source_adapter.dart';
import '../../shared/models/media_models.dart';
import '../common/restricted_platform_adapter.dart';

/// TikTok: public videos, photo posts, vm./vt. short links.
///
/// Metadata (title, author, thumbnail) comes from TikTok's public oEmbed
/// endpoint. TikTok's Terms only allow saving videos through the app's own
/// "Save video" feature (available when the creator allows downloads), which
/// keeps the TikTok watermark and attribution. The adapter does not download;
/// the user can import such an officially saved file – MediaConvert never
/// removes watermarks.
class TikTokAdapter extends RestrictedPlatformAdapter {
  TikTokAdapter(super.http);

  static const _shortHosts = {'vm.tiktok.com', 'vt.tiktok.com'};
  static final RegExp _numericId = RegExp(r'^\d{5,25}$');

  @override
  SourcePlatform get platform => SourcePlatform.tiktok;

  @override
  Set<String> get hosts => const {'tiktok.com', 'vm.tiktok.com', 'vt.tiktok.com'};

  @override
  AdapterCapabilities getCapabilities() => const AdapterCapabilities(
        metadata: true,
        download: false,
        thumbnail: true,
        author: true,
        contentTypes: {MediaContentType.video, MediaContentType.photo},
        officialImport: true,
      );

  @override
  Future<MediaSource> validateUrl(Uri uri) async {
    var target = uri;
    final host = RestrictedPlatformAdapter.normaliseHost(uri.host);
    final segs = uri.pathSegments.where((e) => e.isNotEmpty).toList();
    if (_shortHosts.contains(host) || segs.firstOrNull == 't') {
      // Short link: follow validated redirects (headers only).
      target = await http.finalLocation(uri.replace(scheme: 'https'));
      if (!canHandleUrl(target) || _shortHosts.contains(RestrictedPlatformAdapter.normaliseHost(target.host))) {
        throw const AppFailure(ErrorCode.unsupportedUrl);
      }
    }
    final s = target.pathSegments.where((e) => e.isNotEmpty).toList();
    // /@user/video/123 or /@user/photo/123
    if (s.length >= 3 && s[0].startsWith('@') && (s[1] == 'video' || s[1] == 'photo') && _numericId.hasMatch(s[2])) {
      return MediaSource(
        platform: platform,
        uri: Uri.https('www.tiktok.com', '/${s[0]}/${s[1]}/${s[2]}'),
        contentType: s[1] == 'photo' ? MediaContentType.photo : MediaContentType.video,
        contentId: s[2],
      );
    }
    throw const AppFailure(ErrorCode.unsupportedUrl);
  }

  @override
  Future<MediaMetadata> fetchMetadata(MediaSource source) async {
    try {
      final json = await http.getJson(Uri.https('www.tiktok.com', '/oembed', {'url': source.uri.toString()}));
      final thumb = json['thumbnail_url'] as String?;
      return MediaMetadata(
        source: source,
        permission: restrictedPermission(source.uri),
        kind: source.contentType == MediaContentType.photo ? MediaKind.image : MediaKind.video,
        title: json['title'] as String?,
        author: (json['author_name'] as String?) ?? (json['author_unique_id'] as String?),
        thumbnailUrl: thumb == null ? null : Uri.tryParse(thumb),
      );
    } on AppFailure catch (e) {
      if (e.code == ErrorCode.networkLost || e.code == ErrorCode.timeout) rethrow;
      return MediaMetadata(
        source: source,
        permission: permissionFromFailure(e, source.uri),
        kind: MediaKind.video,
      );
    }
  }
}
