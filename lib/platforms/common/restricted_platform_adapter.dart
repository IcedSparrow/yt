import '../../core/errors/app_failure.dart';
import '../../core/media/media_source_adapter.dart';
import '../../core/networking/safe_http_client.dart';
import '../../shared/models/download_models.dart';
import '../../shared/models/media_models.dart';

/// Base class for social platforms whose terms of service do not allow
/// third-party apps to download content.
///
/// These adapters:
/// * recognise and normalise links (platform detection works),
/// * fetch public metadata ONLY through official, key-less oEmbed endpoints
///   where such an endpoint exists,
/// * NEVER download media: `download()` fails with `notPermitted`, and the
///   permission check returns a clear status with the official alternative
///   (open in the app / import a file saved with the platform's own
///   download feature).
abstract class RestrictedPlatformAdapter extends MediaSourceAdapter {
  RestrictedPlatformAdapter(this.http);

  final SafeHttpClient http;

  /// Hosts handled by this adapter (lower case, without "www.").
  Set<String> get hosts;

  static String normaliseHost(String host) {
    var h = host.toLowerCase();
    for (final p in const ['www.', 'm.', 'mobile.', 'web.']) {
      if (h.startsWith(p)) h = h.substring(p.length);
    }
    return h;
  }

  @override
  bool canHandleUrl(Uri uri) => hosts.contains(normaliseHost(uri.host));

  DownloadPermission restrictedPermission(Uri canonical) => DownloadPermission(
        status: PermissionStatus.notPermitted,
        reason: PermissionReason.platformTerms,
        canImportOfficialFile: true,
        openInAppUri: canonical,
      );

  DownloadPermission unavailablePermission(PermissionReason reason, Uri canonical) => DownloadPermission(
        status: PermissionStatus.unavailable,
        reason: reason,
        canImportOfficialFile: false,
        openInAppUri: canonical,
      );

  /// Converts oEmbed failures into a permission status instead of an error.
  DownloadPermission permissionFromFailure(AppFailure e, Uri canonical) {
    switch (e.code) {
      case ErrorCode.contentUnavailable:
        return unavailablePermission(PermissionReason.removed, canonical);
      case ErrorCode.notPermitted:
        return unavailablePermission(PermissionReason.privateOrLogin, canonical);
      default:
        return restrictedPermission(canonical);
    }
  }

  @override
  Future<DownloadResult> download(DownloadRequest request, {required ProgressCallback onProgress}) =>
      Future.error(AppFailure(ErrorCode.notPermitted, detail: '${platform.name} terms of service'));

  @override
  Future<void> cancel(String taskId) async {}

  static String? stripHtml(String? html) {
    if (html == null) return null;
    final p = RegExp(r'<p[^>]*>(.*?)</p>', dotAll: true).firstMatch(html)?.group(1) ?? html;
    final text = p
        .replaceAll(RegExp(r'<br\s*/?>'), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();
    return text.isEmpty ? null : text;
  }
}
