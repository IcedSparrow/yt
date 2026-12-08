import '../../core/errors/app_failure.dart';
import '../../core/media/media_source_adapter.dart';
import '../../shared/models/media_models.dart';
import '../common/restricted_platform_adapter.dart';

/// Twitter / X: posts with video, photos and GIFs on twitter.com and x.com.
///
/// Author and post text come from the public oEmbed endpoint
/// (publish.twitter.com). X's Terms prohibit scraping and media access
/// requires the paid X API, so the adapter does not download. Users can
/// import their own media (e.g. from X's "Download an archive" feature).
class TwitterAdapter extends RestrictedPlatformAdapter {
  TwitterAdapter(super.http);

  static final RegExp _id = RegExp(r'^\d{5,25}$');

  @override
  SourcePlatform get platform => SourcePlatform.twitter;

  @override
  Set<String> get hosts => const {'twitter.com', 'x.com'};

  @override
  AdapterCapabilities getCapabilities() => const AdapterCapabilities(
        metadata: true,
        download: false,
        author: true,
        contentTypes: {MediaContentType.tweet, MediaContentType.video, MediaContentType.photo},
        officialImport: true,
      );

  @override
  Future<MediaSource> validateUrl(Uri uri) async {
    final s = uri.pathSegments.where((e) => e.isNotEmpty).toList();
    final idx = s.indexOf('status');
    if (idx >= 1 && idx + 1 < s.length && _id.hasMatch(s[idx + 1])) {
      final user = s[idx - 1];
      final id = s[idx + 1];
      return MediaSource(
        platform: platform,
        uri: Uri.https('x.com', '/$user/status/$id'),
        contentType: MediaContentType.tweet,
        contentId: id,
      );
    }
    throw const AppFailure(ErrorCode.unsupportedUrl);
  }

  @override
  Future<MediaMetadata> fetchMetadata(MediaSource source) async {
    try {
      // oEmbed still expects twitter.com URLs.
      final legacy = source.uri.replace(host: 'twitter.com');
      final json = await http.getJson(Uri.https('publish.twitter.com', '/oembed',
          {'url': legacy.toString(), 'omit_script': '1', 'dnt': 'true'}));
      return MediaMetadata(
        source: source,
        permission: restrictedPermission(source.uri),
        kind: MediaKind.unknown,
        author: json['author_name'] as String?,
        title: RestrictedPlatformAdapter.stripHtml(json['html'] as String?),
      );
    } on AppFailure catch (e) {
      if (e.code == ErrorCode.networkLost || e.code == ErrorCode.timeout) rethrow;
      return MediaMetadata(source: source, permission: permissionFromFailure(e, source.uri));
    }
  }
}
