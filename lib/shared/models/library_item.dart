import 'media_models.dart';

/// A file saved by MediaConvert (downloaded or converted).
class LibraryItem {
  const LibraryItem({
    required this.id,
    required this.uri,
    required this.displayName,
    required this.mimeType,
    required this.kind,
    required this.platform,
    required this.sizeBytes,
    required this.createdAt,
    this.durationMs,
    this.sourceUrl,
    this.taskId,
    this.converted = false,
  });

  final int id;

  /// `content://…` (MediaStore / SAF) or `file://…` fallback.
  final String uri;
  final String displayName;
  final String mimeType;
  final MediaKind kind;
  final SourcePlatform platform;
  final int sizeBytes;
  final DateTime createdAt;
  final int? durationMs;
  final String? sourceUrl;
  final String? taskId;
  final bool converted;

  String get extension {
    final dot = displayName.lastIndexOf('.');
    return dot < 0 ? '' : displayName.substring(dot + 1).toLowerCase();
  }

  LibraryItem copyWith({String? displayName, String? uri}) => LibraryItem(
        id: id,
        uri: uri ?? this.uri,
        displayName: displayName ?? this.displayName,
        mimeType: mimeType,
        kind: kind,
        platform: platform,
        sizeBytes: sizeBytes,
        createdAt: createdAt,
        durationMs: durationMs,
        sourceUrl: sourceUrl,
        taskId: taskId,
        converted: converted,
      );

  Map<String, Object?> toRow() => {
        'uri': uri,
        'display_name': displayName,
        'mime_type': mimeType,
        'kind': kind.name,
        'platform': platform.name,
        'size_bytes': sizeBytes,
        'created_at': createdAt.millisecondsSinceEpoch,
        'duration_ms': durationMs,
        'source_url': sourceUrl,
        'task_id': taskId,
        'converted': converted ? 1 : 0,
      };

  static LibraryItem fromRow(Map<String, Object?> r) => LibraryItem(
        id: r['id']! as int,
        uri: r['uri']! as String,
        displayName: r['display_name']! as String,
        mimeType: r['mime_type']! as String,
        kind: MediaKind.fromName(r['kind'] as String?),
        platform: SourcePlatform.fromName(r['platform'] as String?),
        sizeBytes: (r['size_bytes'] as int?) ?? 0,
        createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at']! as int),
        durationMs: r['duration_ms'] as int?,
        sourceUrl: r['source_url'] as String?,
        taskId: r['task_id'] as String?,
        converted: (r['converted'] as int?) == 1,
      );
}
