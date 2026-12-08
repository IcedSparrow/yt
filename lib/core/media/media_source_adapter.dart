import '../../shared/models/download_models.dart';
import '../../shared/models/media_models.dart';
import '../errors/app_failure.dart';
import 'conversion_engine.dart';
import 'media_engine.dart';

/// What an adapter can really do (shown in the UI, never overstated).
class AdapterCapabilities {
  const AdapterCapabilities({
    required this.metadata,
    required this.download,
    this.thumbnail = false,
    this.duration = false,
    this.author = false,
    this.contentTypes = const {},
    this.officialImport = false,
  });

  /// Title/author/thumbnail can be fetched without login or paid API.
  final bool metadata;

  /// The adapter is allowed to download the media itself.
  final bool download;
  final bool thumbnail;
  final bool duration;
  final bool author;
  final Set<MediaContentType> contentTypes;

  /// A file obtained through the platform's official feature can be imported.
  final bool officialImport;
}

/// Contract implemented by every source (YouTube, Instagram, …, local files).
abstract class MediaSourceAdapter {
  SourcePlatform get platform;

  /// Cheap host based check.
  bool canHandleUrl(Uri uri);

  /// Normalises the URL and extracts identifiers. Throws
  /// [AppFailure] (`unsupportedUrl` / `invalidUrl`) for links it cannot use.
  Future<MediaSource> validateUrl(Uri uri);

  /// Fetches metadata and performs the download-permission check.
  Future<MediaMetadata> fetchMetadata(MediaSource source);

  AdapterCapabilities getCapabilities();

  /// Formats the user may choose for [metadata].
  List<MediaFormat> getAvailableFormats(MediaMetadata metadata, ConversionPlanner planner) =>
      metadata.permission.isAllowed ? FormatCatalog.formats(metadata, planner) : const [];

  /// Qualities available for [format].
  List<MediaQuality> getAvailableQualities(
    MediaMetadata metadata,
    MediaFormat format,
    ConversionPlanner planner,
  ) =>
      FormatCatalog.qualities(metadata, format, planner);

  /// Downloads into `request.destination`. Adapters that are not allowed to
  /// download throw `AppFailure(ErrorCode.notPermitted)`.
  Future<DownloadResult> download(DownloadRequest request, {required ProgressCallback onProgress});

  Future<void> cancel(String taskId);
}

/// Shared format/quality rules based on the engine capabilities.
abstract final class FormatCatalog {
  static MediaFormat originalFormat(MediaMetadata m) {
    final ext = (m.fileName != null && m.fileName!.contains('.'))
        ? m.fileName!.split('.').last.toLowerCase()
        : _extFromMime(m.mimeType);
    return MediaFormat(
      id: 'original',
      extension: ext,
      kind: m.kind,
      mimeType: m.mimeType ?? 'application/octet-stream',
    );
  }

  static String _extFromMime(String? mime) => switch (mime) {
        'video/mp4' => 'mp4',
        'video/webm' => 'webm',
        'video/quicktime' => 'mov',
        'video/x-matroska' => 'mkv',
        'audio/mpeg' => 'mp3',
        'audio/mp4' || 'audio/x-m4a' => 'm4a',
        'audio/aac' => 'aac',
        'audio/wav' || 'audio/x-wav' || 'audio/wave' => 'wav',
        'audio/flac' || 'audio/x-flac' => 'flac',
        'audio/ogg' => 'ogg',
        'image/jpeg' => 'jpg',
        'image/png' => 'png',
        'image/webp' => 'webp',
        'image/gif' => 'gif',
        _ => 'bin',
      };

  static MediaFormat fromOutput(OutputFormat f) => MediaFormat(
        id: f.name,
        extension: f.extension,
        kind: f.isAudio ? MediaKind.audio : MediaKind.video,
        mimeType: f.mimeType,
        requiresConversion: true,
      );

  static List<MediaFormat> formats(MediaMetadata m, ConversionPlanner planner) => [
        originalFormat(m),
        ...planner.formatsForSource(m.kind).map(fromOutput),
      ];

  static List<MediaQuality> qualities(MediaMetadata m, MediaFormat format, ConversionPlanner planner) {
    if (format.isOriginal) return const [MediaQuality.original];
    final out = OutputFormat.tryParse(format.id);
    if (out == null) return const [];
    if (out.isAudio) {
      if (out.isLossless) return const [MediaQuality(id: 'lossless', lossless: true)];
      return [
        const MediaQuality(id: 'source', isOriginal: true),
        for (final b in kAudioBitrates) MediaQuality(id: '${b}k', audioBitrateKbps: b),
      ];
    }
    final probe = (m.width != null && m.height != null)
        ? MediaProbe(width: m.width, height: m.height, hasVideo: true)
        : null;
    return [
      const MediaQuality(id: 'original', isOriginal: true),
      for (final h in planner.heightsForSource(probe)) MediaQuality(id: '${h}p', videoHeight: h),
    ];
  }
}

/// Picks the adapter for a URL and runs validation.
class AdapterRegistry {
  AdapterRegistry(this.adapters);

  final List<MediaSourceAdapter> adapters;

  MediaSourceAdapter byPlatform(SourcePlatform p) => adapters.firstWhere((a) => a.platform == p);

  /// Detects the platform from the URL host. Direct-media adapter is the
  /// fallback and must be last in [adapters].
  MediaSourceAdapter? detect(Uri uri) => adapters.where((a) => a.canHandleUrl(uri)).firstOrNull;

  Future<MediaSource> recognise(Uri uri) async {
    final adapter = detect(uri);
    if (adapter == null) throw const AppFailure(ErrorCode.unsupportedUrl);
    return adapter.validateUrl(uri);
  }
}
