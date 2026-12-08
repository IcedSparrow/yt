import 'dart:io';

import '../../core/errors/app_failure.dart';
import '../../core/media/media_engine.dart';
import '../../core/media/media_source_adapter.dart';
import '../../core/security/file_name_sanitizer.dart';
import '../../shared/models/download_models.dart';
import '../../shared/models/media_models.dart';

/// Files selected by the user on the device (file picker / share intent).
/// Free to use – no credits or ads are involved.
class LocalFileAdapter extends MediaSourceAdapter {
  LocalFileAdapter(this.engine);

  final MediaEngine engine;
  bool _cancelled = false;

  static const _extMime = {
    'mp4': 'video/mp4', 'm4v': 'video/mp4', 'mov': 'video/quicktime', 'webm': 'video/webm',
    'mkv': 'video/x-matroska', '3gp': 'video/3gpp', 'avi': 'video/x-msvideo', 'mp3': 'audio/mpeg',
    'm4a': 'audio/mp4', 'aac': 'audio/aac', 'wav': 'audio/wav', 'flac': 'audio/flac',
    'ogg': 'audio/ogg', 'opus': 'audio/ogg', 'amr': 'audio/amr', 'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg', 'png': 'image/png', 'webp': 'image/webp',
  };

  static String? mimeForPath(String path) {
    final (_, ext) = FileNameSanitizer.split(path.split('/').last);
    return _extMime[ext.toLowerCase()];
  }

  @override
  SourcePlatform get platform => SourcePlatform.local;

  @override
  bool canHandleUrl(Uri uri) => uri.scheme == 'file';

  @override
  AdapterCapabilities getCapabilities() =>
      const AdapterCapabilities(metadata: true, download: true, duration: true, contentTypes: {MediaContentType.file});

  @override
  Future<MediaSource> validateUrl(Uri uri) async {
    if (uri.scheme != 'file') throw const AppFailure(ErrorCode.unsupportedUrl);
    final f = File(uri.toFilePath());
    if (!await f.exists()) throw const AppFailure(ErrorCode.contentUnavailable);
    return MediaSource(platform: platform, uri: uri, contentType: MediaContentType.file);
  }

  @override
  Future<MediaMetadata> fetchMetadata(MediaSource source) async {
    final path = source.uri.toFilePath();
    final file = File(path);
    final name = path.split('/').last;
    final mime = mimeForPath(path);
    final probe = engine.isAvailable ? await engine.probe(path) : null;
    var kind = MediaKind.fromMime(mime);
    if (probe != null) {
      kind = probe.hasVideo ? MediaKind.video : (probe.hasAudio ? MediaKind.audio : kind);
    }
    final (base, _) = FileNameSanitizer.split(name);
    return MediaMetadata(
      source: source,
      permission: const DownloadPermission.allowed(),
      kind: kind,
      title: base,
      fileName: name,
      mimeType: mime,
      sizeBytes: await file.length(),
      duration: probe?.duration,
      width: probe?.displayWidth,
      height: probe?.displayHeight,
      audioBitrateKbps: probe?.audioBitrateKbps,
    );
  }

  /// "Downloading" a local file is a streamed copy into the working folder.
  @override
  Future<DownloadResult> download(DownloadRequest request, {required ProgressCallback onProgress}) async {
    _cancelled = false;
    final src = File(request.url.toFilePath());
    final total = await src.length();
    final sink = request.destination.openWrite();
    var copied = 0;
    try {
      await for (final chunk in src.openRead()) {
        if (_cancelled) throw const AppFailure(ErrorCode.cancelled);
        sink.add(chunk);
        copied += chunk.length;
        onProgress(copied, total);
      }
    } finally {
      await sink.close();
    }
    return DownloadResult(
      file: request.destination,
      fileName: src.path.split('/').last,
      mimeType: mimeForPath(src.path) ?? 'application/octet-stream',
      bytes: copied,
    );
  }

  @override
  Future<void> cancel(String taskId) async => _cancelled = true;
}
