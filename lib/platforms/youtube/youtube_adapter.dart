import '../../core/errors/app_failure.dart';
import '../../core/media/media_source_adapter.dart';
import '../../core/utils/formatters.dart';
import '../../shared/models/media_models.dart';
import '../common/restricted_platform_adapter.dart';

/// YouTube: videos, Shorts, live, youtu.be short links.
///
/// YouTube's Terms of Service forbid downloading content unless YouTube
/// shows a download button/link for it, and Google Play / AdMob policies
/// prohibit apps that download YouTube videos. Therefore this adapter:
/// * recognises links and shows title, channel and thumbnail via the public
///   oEmbed endpoint (no API key),
/// * shows the duration only when an optional, free YouTube Data API key is
///   supplied with `--dart-define=YOUTUBE_DATA_API_KEY=...`,
/// * never downloads – it offers opening the video in YouTube and importing a
///   file the user obtained officially (e.g. their own video downloaded from
///   YouTube Studio).
class YouTubeAdapter extends RestrictedPlatformAdapter {
  YouTubeAdapter(super.http, {String? dataApiKey})
      : _apiKey = dataApiKey ?? const String.fromEnvironment('YOUTUBE_DATA_API_KEY');

  final String _apiKey;

  static final RegExp _id = RegExp(r'^[A-Za-z0-9_-]{11}$');

  @override
  SourcePlatform get platform => SourcePlatform.youtube;

  @override
  Set<String> get hosts => const {'youtube.com', 'youtu.be', 'music.youtube.com', 'youtube-nocookie.com'};

  @override
  AdapterCapabilities getCapabilities() => AdapterCapabilities(
        metadata: true,
        download: false,
        thumbnail: true,
        author: true,
        duration: _apiKey.isNotEmpty,
        contentTypes: const {MediaContentType.video, MediaContentType.short},
        officialImport: true,
      );

  @override
  Future<MediaSource> validateUrl(Uri uri) async {
    final host = RestrictedPlatformAdapter.normaliseHost(uri.host);
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    String? id;
    var type = MediaContentType.video;
    if (host == 'youtu.be') {
      id = segments.firstOrNull;
    } else if (segments.isNotEmpty && segments.first == 'shorts' && segments.length > 1) {
      id = segments[1];
      type = MediaContentType.short;
    } else if (segments.isNotEmpty &&
        (segments.first == 'embed' || segments.first == 'live' || segments.first == 'v') &&
        segments.length > 1) {
      id = segments[1];
    } else if (segments.firstOrNull == 'watch') {
      id = uri.queryParameters['v'];
    }
    if (id == null || !_id.hasMatch(id)) throw const AppFailure(ErrorCode.unsupportedUrl);
    final canonical = type == MediaContentType.short
        ? Uri.https('www.youtube.com', '/shorts/$id')
        : Uri.https('www.youtube.com', '/watch', {'v': id});
    return MediaSource(platform: platform, uri: canonical, contentType: type, contentId: id);
  }

  @override
  Future<MediaMetadata> fetchMetadata(MediaSource source) async {
    final watchUrl = Uri.https('www.youtube.com', '/watch', {'v': source.contentId});
    try {
      final json = await http.getJson(
          Uri.https('www.youtube.com', '/oembed', {'url': watchUrl.toString(), 'format': 'json'}));
      final duration = await _duration(source.contentId!);
      return MediaMetadata(
        source: source,
        permission: restrictedPermission(source.uri),
        kind: MediaKind.video,
        title: json['title'] as String?,
        author: json['author_name'] as String?,
        thumbnailUrl: Uri.tryParse(
            'https://i.ytimg.com/vi/${source.contentId}/hqdefault.jpg'),
        duration: duration,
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

  Future<Duration?> _duration(String id) async {
    if (_apiKey.isEmpty) return null;
    try {
      final json = await http.getJson(Uri.https('www.googleapis.com', '/youtube/v3/videos',
          {'id': id, 'part': 'contentDetails', 'key': _apiKey}));
      final items = json['items'];
      if (items is List && items.isNotEmpty) {
        final details = (items.first as Map)['contentDetails'] as Map?;
        return Formatters.parseIso8601(details?['duration'] as String?);
      }
    } catch (_) {}
    return null;
  }
}
