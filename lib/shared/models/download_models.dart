import 'dart:convert';
import 'dart:io';

import '../../core/errors/app_failure.dart';
import 'media_models.dart';

/// Lifecycle of a task. Stored by name in the database.
enum DownloadStatus {
  pending,
  waitingForReward,
  queued,
  downloading,
  converting,
  paused,
  completed,
  failed,
  cancelled;

  static DownloadStatus fromName(String? name) => DownloadStatus.values
      .firstWhere((s) => s.name == name, orElse: () => DownloadStatus.failed);

  bool get isActive =>
      this == DownloadStatus.downloading || this == DownloadStatus.converting;
  bool get isFinished =>
      this == DownloadStatus.completed ||
      this == DownloadStatus.failed ||
      this == DownloadStatus.cancelled;
  bool get isWaiting =>
      this == DownloadStatus.pending ||
      this == DownloadStatus.waitingForReward ||
      this == DownloadStatus.queued ||
      this == DownloadStatus.paused;
}

enum TaskKind {
  /// Download from the network (costs a credit), optional conversion.
  download,

  /// Conversion of a local file (free).
  conversion;

  static TaskKind fromName(String? n) =>
      n == 'conversion' ? TaskKind.conversion : TaskKind.download;
}

/// Errors surfaced by the download engine share the app-wide failure type.
typedef DownloadError = AppFailure;

/// A persisted unit of work (download and/or conversion).
class DownloadTask {
  const DownloadTask({
    required this.id,
    required this.kind,
    required this.platform,
    required this.source,
    required this.title,
    required this.fileBaseName,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.mediaKind = MediaKind.unknown,
    this.formatId = 'original',
    this.optionsJson,
    this.thumbnailUrl,
    this.receivedBytes = 0,
    this.totalBytes,
    this.errorCode,
    this.outputUri,
    this.outputName,
    this.tempPath,
    this.attempts = 0,
    this.creditReserved = false,
  });

  final String id;
  final TaskKind kind;
  final SourcePlatform platform;

  /// URL (download) or absolute local path (conversion).
  final String source;
  final String title;
  final String fileBaseName;
  final DownloadStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final MediaKind mediaKind;
  final String formatId;

  /// Serialized `ConversionOptions` or null when no conversion is requested.
  final String? optionsJson;
  final String? thumbnailUrl;
  final int receivedBytes;
  final int? totalBytes;
  final ErrorCode? errorCode;
  final String? outputUri;
  final String? outputName;
  final String? tempPath;
  final int attempts;
  final bool creditReserved;

  Map<String, Object?>? get options =>
      optionsJson == null ? null : jsonDecode(optionsJson!) as Map<String, Object?>;

  DownloadTask copyWith({
    DownloadStatus? status,
    int? receivedBytes,
    int? totalBytes,
    ErrorCode? errorCode,
    bool clearError = false,
    String? outputUri,
    String? outputName,
    String? tempPath,
    int? attempts,
    bool? creditReserved,
    String? title,
  }) =>
      DownloadTask(
        id: id,
        kind: kind,
        platform: platform,
        source: source,
        title: title ?? this.title,
        fileBaseName: fileBaseName,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
        mediaKind: mediaKind,
        formatId: formatId,
        optionsJson: optionsJson,
        thumbnailUrl: thumbnailUrl,
        receivedBytes: receivedBytes ?? this.receivedBytes,
        totalBytes: totalBytes ?? this.totalBytes,
        errorCode: clearError ? null : (errorCode ?? this.errorCode),
        outputUri: outputUri ?? this.outputUri,
        outputName: outputName ?? this.outputName,
        tempPath: tempPath ?? this.tempPath,
        attempts: attempts ?? this.attempts,
        creditReserved: creditReserved ?? this.creditReserved,
      );

  Map<String, Object?> toRow() => {
        'id': id,
        'kind': kind.name,
        'platform': platform.name,
        'source': source,
        'title': title,
        'file_base_name': fileBaseName,
        'status': status.name,
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
        'media_kind': mediaKind.name,
        'format_id': formatId,
        'options_json': optionsJson,
        'thumbnail_url': thumbnailUrl,
        'received_bytes': receivedBytes,
        'total_bytes': totalBytes,
        'error_code': errorCode?.name,
        'output_uri': outputUri,
        'output_name': outputName,
        'temp_path': tempPath,
        'attempts': attempts,
        'credit_reserved': creditReserved ? 1 : 0,
      };

  static DownloadTask fromRow(Map<String, Object?> r) => DownloadTask(
        id: r['id']! as String,
        kind: TaskKind.fromName(r['kind'] as String?),
        platform: SourcePlatform.fromName(r['platform'] as String?),
        source: r['source']! as String,
        title: r['title']! as String,
        fileBaseName: r['file_base_name']! as String,
        status: DownloadStatus.fromName(r['status'] as String?),
        createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at']! as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(r['updated_at']! as int),
        mediaKind: MediaKind.fromName(r['media_kind'] as String?),
        formatId: (r['format_id'] as String?) ?? 'original',
        optionsJson: r['options_json'] as String?,
        thumbnailUrl: r['thumbnail_url'] as String?,
        receivedBytes: (r['received_bytes'] as int?) ?? 0,
        totalBytes: r['total_bytes'] as int?,
        errorCode: r['error_code'] == null
            ? null
            : ErrorCode.values.firstWhere((e) => e.name == r['error_code'],
                orElse: () => ErrorCode.unknown),
        outputUri: r['output_uri'] as String?,
        outputName: r['output_name'] as String?,
        tempPath: r['temp_path'] as String?,
        attempts: (r['attempts'] as int?) ?? 0,
        creditReserved: (r['credit_reserved'] as int?) == 1,
      );
}

enum ProgressPhase { downloading, converting, saving }

/// Live (in-memory) progress of a running task.
class DownloadProgress {
  const DownloadProgress({
    required this.taskId,
    required this.phase,
    required this.receivedBytes,
    this.totalBytes,
    this.bytesPerSecond,
    this.eta,
    this.fraction,
  });

  final String taskId;
  final ProgressPhase phase;
  final int receivedBytes;
  final int? totalBytes;
  final double? bytesPerSecond;
  final Duration? eta;

  /// 0..1 when known (conversion progress or download with known size).
  final double? fraction;
}

/// Output of an adapter's download step.
class DownloadResult {
  const DownloadResult({
    required this.file,
    required this.fileName,
    required this.mimeType,
    required this.bytes,
  });

  final File file;
  final String fileName;
  final String mimeType;
  final int bytes;
}

/// Request passed to an adapter's `download()`.
class DownloadRequest {
  const DownloadRequest({
    required this.taskId,
    required this.url,
    required this.destination,
    this.resumeFromBytes = 0,
    this.maxBytes,
  });

  final String taskId;
  final Uri url;

  /// Partial file location; the adapter appends to it when resuming.
  final File destination;
  final int resumeFromBytes;
  final int? maxBytes;
}

typedef ProgressCallback = void Function(int received, int? total);
