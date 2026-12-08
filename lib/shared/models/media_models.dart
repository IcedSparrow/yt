/// Platforms (sources) recognised by MediaConvert.
enum SourcePlatform {
  youtube,
  instagram,
  facebook,
  tiktok,
  twitter,
  direct,
  local;

  static SourcePlatform fromName(String? name) => SourcePlatform.values
      .firstWhere((p) => p.name == name, orElse: () => SourcePlatform.direct);
}

enum MediaKind {
  video,
  audio,
  image,
  unknown;

  static MediaKind fromMime(String? mime) {
    final m = (mime ?? '').toLowerCase();
    if (m.startsWith('video/')) return MediaKind.video;
    if (m.startsWith('audio/')) return MediaKind.audio;
    if (m.startsWith('image/')) return MediaKind.image;
    return MediaKind.unknown;
  }

  static MediaKind fromName(String? name) => MediaKind.values
      .firstWhere((k) => k.name == name, orElse: () => MediaKind.unknown);
}

/// What kind of content a link points to (used for display only).
enum MediaContentType {
  video,
  short,
  reel,
  post,
  photo,
  carousel,
  story,
  tweet,
  file,
}

/// A recognised media source (platform + canonical address).
class MediaSource {
  const MediaSource({
    required this.platform,
    required this.uri,
    required this.contentType,
    this.contentId,
  });

  final SourcePlatform platform;
  final Uri uri;
  final MediaContentType contentType;

  /// Platform specific identifier (e.g. YouTube video id), when known.
  final String? contentId;

  @override
  String toString() => 'MediaSource(${platform.name}, $uri, ${contentType.name})';
}

enum PermissionStatus {
  /// The file may be downloaded (e.g. direct public file URL).
  allowed,

  /// The platform's terms do not allow third-party downloads.
  notPermitted,

  /// The content cannot be reached (removed, private, region locked…).
  unavailable,
}

enum PermissionReason {
  none,
  platformTerms,
  privateOrLogin,
  drmProtected,
  removed,
  unsupportedContent,
}

/// Result of the "may this be downloaded?" check. Always performed before an
/// ad is offered so the user never watches an ad for something that cannot
/// be downloaded.
class DownloadPermission {
  const DownloadPermission({
    required this.status,
    this.reason = PermissionReason.none,
    this.canImportOfficialFile = false,
    this.openInAppUri,
  });

  const DownloadPermission.allowed()
      : status = PermissionStatus.allowed,
        reason = PermissionReason.none,
        canImportOfficialFile = false,
        openInAppUri = null;

  final PermissionStatus status;
  final PermissionReason reason;

  /// The user can import a file obtained through the platform's official
  /// download feature (e.g. TikTok "Save video", YouTube Studio download).
  final bool canImportOfficialFile;

  /// Link that opens the content in the official app / site.
  final Uri? openInAppUri;

  bool get isAllowed => status == PermissionStatus.allowed;
}

/// A selectable output format.
class MediaFormat {
  const MediaFormat({
    required this.id,
    required this.extension,
    required this.kind,
    required this.mimeType,
    this.requiresConversion = false,
  });

  /// `original` or an `OutputFormat` name (mp3, mp4, …).
  final String id;
  final String extension;
  final MediaKind kind;
  final String mimeType;
  final bool requiresConversion;

  bool get isOriginal => id == 'original';

  @override
  bool operator ==(Object other) => other is MediaFormat && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// A selectable quality preset.
class MediaQuality {
  const MediaQuality({
    required this.id,
    this.audioBitrateKbps,
    this.videoHeight,
    this.lossless = false,
    this.isOriginal = false,
  });

  static const original = MediaQuality(id: 'original', isOriginal: true);

  final String id;
  final int? audioBitrateKbps;
  final int? videoHeight;
  final bool lossless;
  final bool isOriginal;

  @override
  bool operator ==(Object other) => other is MediaQuality && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Everything known about a piece of media before downloading it.
class MediaMetadata {
  const MediaMetadata({
    required this.source,
    required this.permission,
    this.kind = MediaKind.unknown,
    this.title,
    this.author,
    this.thumbnailUrl,
    this.duration,
    this.sizeBytes,
    this.mimeType,
    this.fileName,
    this.width,
    this.height,
    this.audioBitrateKbps,
    this.description,
    this.directUrl,
    this.supportsRangeRequests = false,
  });

  final MediaSource source;
  final DownloadPermission permission;
  final MediaKind kind;
  final String? title;
  final String? author;
  final Uri? thumbnailUrl;
  final Duration? duration;
  final int? sizeBytes;
  final String? mimeType;
  final String? fileName;
  final int? width;
  final int? height;
  final int? audioBitrateKbps;
  final String? description;

  /// Final, validated URL of the file (direct media only).
  final Uri? directUrl;
  final bool supportsRangeRequests;

  MediaMetadata copyWith({
    DownloadPermission? permission,
    MediaKind? kind,
    String? title,
    Duration? duration,
    int? width,
    int? height,
    int? audioBitrateKbps,
  }) =>
      MediaMetadata(
        source: source,
        permission: permission ?? this.permission,
        kind: kind ?? this.kind,
        title: title ?? this.title,
        author: author,
        thumbnailUrl: thumbnailUrl,
        duration: duration ?? this.duration,
        sizeBytes: sizeBytes,
        mimeType: mimeType,
        fileName: fileName,
        width: width ?? this.width,
        height: height ?? this.height,
        audioBitrateKbps: audioBitrateKbps ?? this.audioBitrateKbps,
        description: description,
        directUrl: directUrl,
        supportsRangeRequests: supportsRangeRequests,
      );
}
