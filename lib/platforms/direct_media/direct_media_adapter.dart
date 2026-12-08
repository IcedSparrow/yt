import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart' hide ProgressCallback;

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_failure.dart';
import '../../core/media/media_engine.dart';
import '../../core/media/media_source_adapter.dart';
import '../../core/networking/safe_http_client.dart';
import '../../core/security/file_name_sanitizer.dart';
import '../../shared/models/download_models.dart';
import '../../shared/models/media_models.dart';

/// Direct links to media files (MP4, MP3, WAV, WEBM, JPG, PNG, …).
///
/// Fully functional: validated redirects, real streamed download with
/// progress, HTTP Range resume, size limits and cancellation. The user is
/// asked to confirm they have the right to download the file.
class DirectMediaAdapter extends MediaSourceAdapter {
  DirectMediaAdapter(this.http, {this.engine, this.maxBytes = AppConstants.maxDownloadBytes});

  final SafeHttpClient http;

  /// Optional engine used to probe remote audio/video (duration, resolution).
  final MediaEngine? engine;
  final int maxBytes;
  final Map<String, CancelToken> _tokens = {};

  static const supportedExtensions = {
    'mp4', 'm4v', 'mov', 'webm', 'mkv', '3gp',
    'mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg', 'oga', 'opus',
    'jpg', 'jpeg', 'png', 'webp', 'gif',
  };

  static const _extMime = {
    'mp4': 'video/mp4', 'm4v': 'video/mp4', 'mov': 'video/quicktime', 'webm': 'video/webm',
    'mkv': 'video/x-matroska', '3gp': 'video/3gpp', 'mp3': 'audio/mpeg', 'm4a': 'audio/mp4',
    'aac': 'audio/aac', 'wav': 'audio/wav', 'flac': 'audio/flac', 'ogg': 'audio/ogg',
    'oga': 'audio/ogg', 'opus': 'audio/ogg', 'jpg': 'image/jpeg', 'jpeg': 'image/jpeg',
    'png': 'image/png', 'webp': 'image/webp', 'gif': 'image/gif',
  };

  @override
  SourcePlatform get platform => SourcePlatform.direct;

  /// Fallback adapter: any https URL not claimed by a platform adapter.
  @override
  bool canHandleUrl(Uri uri) => uri.scheme == 'https' || uri.scheme == 'http';

  @override
  AdapterCapabilities getCapabilities() => const AdapterCapabilities(
        metadata: true,
        download: true,
        duration: true,
        contentTypes: {MediaContentType.file},
      );

  static String? _extOf(Uri uri) {
    final last = uri.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
    if (last == null || !last.contains('.')) return null;
    return last.split('.').last.toLowerCase();
  }

  @override
  Future<MediaSource> validateUrl(Uri uri) async {
    http.validator.validate(uri);
    return MediaSource(platform: platform, uri: uri, contentType: MediaContentType.file);
  }

  @override
  Future<MediaMetadata> fetchMetadata(MediaSource source) async {
    final res = await http.resolve(source.uri);
    var mime = res.contentType;
    final headerName = FileNameSanitizer.fromContentDisposition(res.header('content-disposition'));
    final urlName = res.uri.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
    final rawName = headerName ?? (urlName != null ? Uri.decodeComponent(urlName) : null);
    final ext = (rawName != null && rawName.contains('.'))
        ? rawName.split('.').last.toLowerCase()
        : _extOf(res.uri);

    if (mime == null || mime == 'application/octet-stream' || mime == 'binary/octet-stream') {
      mime = _extMime[ext] ?? mime;
    }
    final kind = MediaKind.fromMime(mime);
    final size = res.contentLength;

    if (kind == MediaKind.unknown) {
      // HTML pages etc. – not a direct media file.
      return MediaMetadata(
        source: source,
        permission: DownloadPermission(
          status: PermissionStatus.unavailable,
          reason: PermissionReason.unsupportedContent,
          openInAppUri: source.uri,
        ),
        mimeType: mime,
      );
    }

    final (base, _) = FileNameSanitizer.split(rawName ?? 'media');
    final ext2 = ext != null && supportedExtensions.contains(ext) ? ext : (_extFromMime(mime) ?? 'bin');
    MediaProbe? probe;
    if (engine != null && engine!.isAvailable && kind != MediaKind.image) {
      probe = await engine!.probe(res.uri.toString(), timeout: const Duration(seconds: 15));
    }
    return MediaMetadata(
      source: source,
      permission: const DownloadPermission.allowed(),
      kind: kind,
      title: FileNameSanitizer.sanitizeBase(base),
      fileName: FileNameSanitizer.build(base, ext2),
      mimeType: mime,
      sizeBytes: size,
      directUrl: res.uri,
      supportsRangeRequests: res.acceptsRanges,
      thumbnailUrl: kind == MediaKind.image ? res.uri : null,
      duration: probe?.duration,
      width: probe?.displayWidth,
      height: probe?.displayHeight,
      audioBitrateKbps: probe?.audioBitrateKbps,
    );
  }

  static String? _extFromMime(String? mime) {
    for (final e in _extMime.entries) {
      if (e.value == mime) return e.key;
    }
    return null;
  }

  @override
  Future<DownloadResult> download(DownloadRequest request, {required ProgressCallback onProgress}) async {
    final token = CancelToken();
    _tokens[request.taskId] = token;
    final limit = request.maxBytes ?? maxBytes;
    final file = request.destination;
    await file.parent.create(recursive: true);
    var offset = 0;
    if (request.resumeFromBytes > 0 && await file.exists()) {
      offset = await file.length();
    }
    RandomAccessFile? raf;
    try {
      for (var attempt = 0; attempt < 2; attempt++) {
        final Uri finalUri;
        final Response<ResponseBody> resp;
        try {
          (finalUri, resp) = await http.request<ResponseBody>(
            request.url,
            responseType: ResponseType.stream,
            headers: offset > 0 ? {'Range': 'bytes=$offset-'} : null,
            cancelToken: token,
          );
        } on AppFailure catch (e) {
          if (e.httpStatus == 416 && offset > 0) {
            offset = 0; // stale partial file – restart from scratch
            continue;
          }
          rethrow;
        }
        final status = resp.statusCode ?? 200;
        final headers = resp.headers;
        if (offset > 0 && status != 206) {
          offset = 0; // server ignored Range
        } else if (status == 206) {
          final cr = headers.value('content-range');
          final start = int.tryParse(RegExp(r'bytes (\d+)-').firstMatch(cr ?? '')?.group(1) ?? '');
          if (start != offset) offset = 0;
        }
        int? total;
        final cr = headers.value('content-range');
        if (status == 206 && cr != null) total = int.tryParse(cr.split('/').last);
        total ??= () {
          final len = int.tryParse(headers.value('content-length') ?? '');
          return len == null ? null : len + (status == 206 ? offset : 0);
        }();
        if (total != null && total > limit) {
          throw AppFailure(ErrorCode.fileTooLarge, detail: '$total > $limit');
        }

        raf = await file.open(mode: offset > 0 ? FileMode.append : FileMode.write);
        if (offset == 0) await raf.truncate(0);
        var received = offset;
        onProgress(received, total);
        final stream = resp.data!.stream;
        await for (final Uint8List chunk in stream) {
          received += chunk.length;
          if (received > limit) throw AppFailure(ErrorCode.fileTooLarge, detail: 'stream > $limit');
          await raf.writeFrom(chunk);
          onProgress(received, total);
        }
        await raf.flush();
        await raf.close();
        raf = null;
        if (total != null && received < total) {
          throw AppFailure(ErrorCode.networkLost, detail: 'truncated $received/$total');
        }
        final mime = headers.value('content-type')?.split(';').first.trim();
        final name = FileNameSanitizer.fromContentDisposition(headers.value('content-disposition')) ??
            finalUri.pathSegments.where((s) => s.isNotEmpty).lastOrNull ??
            'media';
        return DownloadResult(
          file: file,
          fileName: name,
          mimeType: mime ?? 'application/octet-stream',
          bytes: received,
        );
      }
      throw const AppFailure(ErrorCode.httpError, httpStatus: 416);
    } on DioException catch (e) {
      throw SafeHttpClient.mapDioException(e);
    } on FileSystemException catch (e) {
      final errno = e.osError?.errorCode;
      if (errno == 28) throw AppFailure(ErrorCode.insufficientStorage, detail: e.message);
      throw AppFailure(ErrorCode.storageWriteFailed, detail: e.message);
    } on HttpException catch (e) {
      throw AppFailure(ErrorCode.networkLost, detail: e.message);
    } on SocketException catch (e) {
      throw AppFailure(ErrorCode.networkLost, detail: e.message);
    } finally {
      await raf?.close();
      _tokens.remove(request.taskId);
      if (token.isCancelled) {
        // Propagated as AppFailure(cancelled) by mapDioException.
      }
    }
  }

  @override
  Future<void> cancel(String taskId) async => _tokens[taskId]?.cancel('cancelled');
}
