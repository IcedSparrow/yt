/// Information about a media file obtained with a probe (ffprobe).
class MediaProbe {
  const MediaProbe({
    this.duration,
    this.hasVideo = false,
    this.hasAudio = false,
    this.width,
    this.height,
    this.rotation = 0,
    this.videoCodec,
    this.audioCodec,
    this.audioBitrateKbps,
    this.bitrateKbps,
    this.sampleRate,
    this.formatName,
  });

  final Duration? duration;
  final bool hasVideo;
  final bool hasAudio;

  /// Coded dimensions (before rotation).
  final int? width;
  final int? height;
  final int rotation;
  final String? videoCodec;
  final String? audioCodec;
  final int? audioBitrateKbps;
  final int? bitrateKbps;
  final int? sampleRate;
  final String? formatName;

  bool get _rotated => rotation % 180 != 0;

  /// Dimensions as displayed (after applying rotation metadata).
  int? get displayWidth => _rotated ? height : width;
  int? get displayHeight => _rotated ? width : height;
  bool get isPortrait =>
      displayWidth != null && displayHeight != null && displayHeight! > displayWidth!;

  /// "720p" style size = the shorter side of the displayed frame.
  int? get shortSide {
    final w = displayWidth, h = displayHeight;
    if (w == null || h == null) return null;
    return w < h ? w : h;
  }
}

enum EngineRunStatus { success, cancelled, failed }

class EngineRunResult {
  const EngineRunResult(this.status, {this.log});
  final EngineRunStatus status;
  final String? log;
}

/// Local media processing engine. Implementations:
/// * `AndroidMediaEngine` – FFmpegKit (LGPL build) running fully on device,
/// * `WebMediaEngine` – placeholder for a future ffmpeg.wasm integration.
abstract class MediaEngine {
  bool get isAvailable;

  /// Names of the encoders compiled into the engine (e.g. `libmp3lame`).
  Future<Set<String>> listEncoders();

  Future<MediaProbe?> probe(String input, {Duration timeout = const Duration(seconds: 20)});

  /// Runs the engine with an argument VECTOR (never a shell string).
  /// [onStarted] receives a handle usable with [cancel].
  Future<EngineRunResult> execute(
    List<String> arguments, {
    void Function(Duration processed)? onProgress,
    void Function(Object handle)? onStarted,
  });

  Future<void> cancel(Object handle);
}
