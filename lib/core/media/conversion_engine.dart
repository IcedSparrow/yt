import 'dart:convert';
import 'dart:io';

import '../../shared/models/media_models.dart';
import '../errors/app_failure.dart';
import '../security/file_name_sanitizer.dart';
import 'media_engine.dart';

/// Output formats offered by the converter.
enum OutputFormat {
  mp3('mp3', 'audio/mpeg', true),
  wav('wav', 'audio/wav', true),
  m4a('m4a', 'audio/mp4', true),
  aac('aac', 'audio/aac', true),
  flac('flac', 'audio/flac', true),
  ogg('ogg', 'audio/ogg', true),
  mp4('mp4', 'video/mp4', false),
  webm('webm', 'video/webm', false),
  mkv('mkv', 'video/x-matroska', false),
  mov('mov', 'video/quicktime', false);

  const OutputFormat(this.extension, this.mimeType, this.isAudio);
  final String extension;
  final String mimeType;
  final bool isAudio;

  bool get isLossless => this == OutputFormat.wav || this == OutputFormat.flac;

  static OutputFormat? tryParse(String? name) =>
      OutputFormat.values.where((f) => f.name == name).firstOrNull;

  static const audioFormats = [mp3, m4a, aac, ogg, flac, wav];
  static const videoFormats = [mp4, webm, mkv, mov];
}

enum VideoCodec {
  h264(['libopenh264', 'h264_mediacodec'], 1.0),
  hevc(['libkvazaar', 'hevc_mediacodec'], 0.65),
  vp9(['libvpx-vp9'], 0.7),
  vp8(['libvpx'], 1.1),
  mpeg4(['mpeg4'], 1.5);

  const VideoCodec(this.encoders, this.bitrateFactor);

  /// Encoder candidates in order of preference.
  final List<String> encoders;

  /// Relative bitrate needed for similar quality (H.264 = 1.0).
  final double bitrateFactor;

  static VideoCodec? tryParse(String? n) => VideoCodec.values.where((c) => c.name == n).firstOrNull;
}

enum CompressionLevel {
  high(1.0),
  balanced(0.7),
  small(0.45);

  const CompressionLevel(this.factor);
  final double factor;

  static CompressionLevel parse(String? n) =>
      CompressionLevel.values.where((c) => c.name == n).firstOrNull ?? CompressionLevel.balanced;
}

/// Resolutions offered (short side in pixels).
const kVideoHeights = [360, 480, 720, 1080, 1440, 2160];

/// Audio bitrates offered (kbps).
const kAudioBitrates = [64, 128, 192, 256, 320];

/// User selected conversion settings. Serialized into the task row.
class ConversionOptions {
  const ConversionOptions({
    required this.format,
    this.audioBitrateKbps,
    this.keepSourceQuality = false,
    this.videoHeight,
    this.videoCodec,
    this.compression = CompressionLevel.balanced,
    this.trimStart,
    this.trimEnd,
    this.title,
    this.artist,
    this.album,
  });

  final OutputFormat format;
  final int? audioBitrateKbps;
  final bool keepSourceQuality;

  /// Target short side; null = original resolution.
  final int? videoHeight;
  final VideoCodec? videoCodec;
  final CompressionLevel compression;
  final Duration? trimStart;
  final Duration? trimEnd;
  final String? title;
  final String? artist;
  final String? album;

  Map<String, Object?> toJson() => {
        'format': format.name,
        'audioBitrateKbps': audioBitrateKbps,
        'keepSourceQuality': keepSourceQuality,
        'videoHeight': videoHeight,
        'videoCodec': videoCodec?.name,
        'compression': compression.name,
        'trimStartMs': trimStart?.inMilliseconds,
        'trimEndMs': trimEnd?.inMilliseconds,
        'title': title,
        'artist': artist,
        'album': album,
      };

  String encode() => jsonEncode(toJson());

  static ConversionOptions? fromJson(Map<String, Object?>? j) {
    if (j == null) return null;
    final format = OutputFormat.tryParse(j['format'] as String?);
    if (format == null) return null;
    Duration? ms(Object? v) => v is int ? Duration(milliseconds: v) : null;
    return ConversionOptions(
      format: format,
      audioBitrateKbps: j['audioBitrateKbps'] as int?,
      keepSourceQuality: (j['keepSourceQuality'] as bool?) ?? false,
      videoHeight: j['videoHeight'] as int?,
      videoCodec: VideoCodec.tryParse(j['videoCodec'] as String?),
      compression: CompressionLevel.parse(j['compression'] as String?),
      trimStart: ms(j['trimStartMs']),
      trimEnd: ms(j['trimEndMs']),
      title: j['title'] as String?,
      artist: j['artist'] as String?,
      album: j['album'] as String?,
    );
  }
}

/// What the compiled engine can produce.
class EngineCapabilities {
  const EngineCapabilities(this.encoders);

  static const none = EngineCapabilities({});

  final Set<String> encoders;

  bool get available => encoders.isNotEmpty;

  static const Map<OutputFormat, List<String>> _audioEncoders = {
    OutputFormat.mp3: ['libmp3lame', 'libshine'],
    OutputFormat.m4a: ['aac'],
    OutputFormat.aac: ['aac'],
    OutputFormat.flac: ['flac'],
    OutputFormat.wav: ['pcm_s16le'],
    OutputFormat.ogg: ['libvorbis', 'libopus'],
  };

  static const Map<OutputFormat, List<VideoCodec>> _containerCodecs = {
    OutputFormat.mp4: [VideoCodec.h264, VideoCodec.hevc, VideoCodec.mpeg4],
    OutputFormat.mov: [VideoCodec.h264, VideoCodec.hevc, VideoCodec.mpeg4],
    OutputFormat.mkv: [VideoCodec.h264, VideoCodec.hevc, VideoCodec.vp9, VideoCodec.vp8, VideoCodec.mpeg4],
    OutputFormat.webm: [VideoCodec.vp9, VideoCodec.vp8],
  };

  String? audioEncoderFor(OutputFormat f) {
    final candidates = f.isAudio
        ? _audioEncoders[f]!
        : (f == OutputFormat.webm ? const ['libopus', 'libvorbis'] : const ['aac']);
    return candidates.where(encoders.contains).firstOrNull;
  }

  String? videoEncoderFor(VideoCodec c) => c.encoders.where(encoders.contains).firstOrNull;

  List<VideoCodec> codecsFor(OutputFormat f) => (_containerCodecs[f] ?? const <VideoCodec>[])
      .where((c) => videoEncoderFor(c) != null)
      .toList();

  bool supports(OutputFormat f) =>
      f.isAudio ? audioEncoderFor(f) != null : (codecsFor(f).isNotEmpty && audioEncoderFor(f) != null);

  List<OutputFormat> get audioOutputs => OutputFormat.audioFormats.where(supports).toList();
  List<OutputFormat> get videoOutputs => OutputFormat.videoFormats.where(supports).toList();
}

/// Builds argument vectors and estimates. Pure logic – unit tested.
class ConversionPlanner {
  const ConversionPlanner(this.caps);
  final EngineCapabilities caps;

  /// Formats valid for a source of the given [kind].
  List<OutputFormat> formatsForSource(MediaKind kind, {bool hasAudio = true}) {
    switch (kind) {
      case MediaKind.video:
        return [...caps.videoOutputs, if (hasAudio) ...caps.audioOutputs];
      case MediaKind.audio:
        return caps.audioOutputs;
      case MediaKind.image:
      case MediaKind.unknown:
        return const [];
    }
  }

  /// Heights not larger than the source (no fake upscaling).
  List<int> heightsForSource(MediaProbe? probe) {
    final s = probe?.shortSide;
    if (s == null) return kVideoHeights;
    return kVideoHeights.where((h) => h <= s).toList();
  }

  static int baseVideoKbps(int shortSide) {
    if (shortSide <= 360) return 800;
    if (shortSide <= 480) return 1400;
    if (shortSide <= 720) return 2800;
    if (shortSide <= 1080) return 5000;
    if (shortSide <= 1440) return 9000;
    return 16000;
  }

  int _videoKbps(ConversionOptions o, MediaProbe? p) {
    final side = o.videoHeight ?? p?.shortSide ?? 720;
    final codec = o.videoCodec ?? caps.codecsFor(o.format).firstOrNull ?? VideoCodec.h264;
    var kbps = (baseVideoKbps(side) * o.compression.factor * codec.bitrateFactor).round();
    // Never exceed the source bitrate meaningfully – it would only waste space.
    final srcKbps = p?.bitrateKbps;
    if (srcKbps != null && srcKbps > 0 && kbps > srcKbps) kbps = srcKbps;
    return kbps.clamp(200, 40000);
  }

  int _audioKbps(ConversionOptions o, MediaProbe? p) {
    if (o.keepSourceQuality) {
      final src = p?.audioBitrateKbps;
      return (src ?? 192).clamp(64, 320);
    }
    return o.audioBitrateKbps ?? 192;
  }

  Duration? effectiveDuration(ConversionOptions o, Duration? source) {
    if (source == null) return null;
    final start = o.trimStart ?? Duration.zero;
    final end = (o.trimEnd == null || o.trimEnd! > source) ? source : o.trimEnd!;
    final d = end - start;
    return d.isNegative ? Duration.zero : d;
  }

  /// Approximate output size in bytes (null when duration unknown).
  int? estimateSize(ConversionOptions o, MediaProbe? p) {
    final d = effectiveDuration(o, p?.duration);
    if (d == null) return null;
    final sec = d.inMilliseconds / 1000;
    double kbps;
    if (o.format.isAudio) {
      final sr = p?.sampleRate ?? 44100;
      final pcmKbps = sr * 16 * 2 / 1000;
      kbps = switch (o.format) {
        OutputFormat.wav => pcmKbps,
        OutputFormat.flac => pcmKbps * 0.6,
        _ => _audioKbps(o, p).toDouble(),
      };
    } else {
      kbps = (_videoKbps(o, p) + (o.format == OutputFormat.webm ? 96 : 128)).toDouble();
    }
    return (kbps * 1000 / 8 * sec).round();
  }

  /// True when the chosen bitrate exceeds the source – UI warns that this
  /// does not improve quality.
  bool isUpsampling(ConversionOptions o, MediaProbe? p) {
    final src = p?.audioBitrateKbps;
    final target = o.audioBitrateKbps;
    if (src == null || target == null || o.format.isLossless || o.keepSourceQuality) return false;
    return target > src + 8;
  }

  /// Builds the FFmpeg argument vector. Throws [AppFailure] when the request
  /// cannot be satisfied with the compiled engine.
  List<String> buildArguments({
    required String input,
    required String output,
    required ConversionOptions options,
    MediaProbe? probe,
  }) {
    final o = options;
    final args = <String>['-hide_banner', '-y', '-nostdin'];
    if (o.trimStart != null && o.trimStart! > Duration.zero) {
      args.addAll(['-ss', _secs(o.trimStart!)]);
    }
    args.addAll(['-i', input]);
    if (o.trimEnd != null) {
      final start = o.trimStart ?? Duration.zero;
      final len = o.trimEnd! - start;
      if (len <= Duration.zero) throw const AppFailure(ErrorCode.conversionFailed, detail: 'empty trim range');
      args.addAll(['-t', _secs(len)]);
    }

    final audioEncoder = caps.audioEncoderFor(o.format);
    if (o.format.isAudio) {
      if (probe != null && !probe.hasAudio) {
        throw const AppFailure(ErrorCode.unsupportedFormat, detail: 'source has no audio');
      }
      if (audioEncoder == null) throw const AppFailure(ErrorCode.unsupportedFormat);
      args.addAll(['-map', '0:a:0', '-vn', '-sn', '-dn']);
      final canCopy = o.keepSourceQuality &&
          probe?.audioCodec == 'aac' &&
          (o.format == OutputFormat.m4a || o.format == OutputFormat.aac) &&
          o.trimStart == null &&
          o.trimEnd == null;
      if (canCopy) {
        args.addAll(['-c:a', 'copy']);
      } else {
        args.addAll(['-c:a', audioEncoder]);
        if (!o.format.isLossless) args.addAll(['-b:a', '${_audioKbps(o, probe)}k']);
        if (o.format == OutputFormat.flac) args.addAll(['-compression_level', '5']);
      }
    } else {
      if (probe != null && !probe.hasVideo) {
        throw const AppFailure(ErrorCode.unsupportedFormat, detail: 'source has no video');
      }
      final codec = o.videoCodec ?? caps.codecsFor(o.format).firstOrNull;
      if (codec == null || !caps.codecsFor(o.format).contains(codec)) {
        throw const AppFailure(ErrorCode.unsupportedFormat, detail: 'codec unavailable');
      }
      final encoder = caps.videoEncoderFor(codec)!;
      args.addAll(['-map', '0:v:0', '-map', '0:a:0?', '-sn', '-dn']);
      args.addAll(['-vf', _scaleFilter(o.videoHeight, probe), '-pix_fmt', 'yuv420p']);
      final vk = _videoKbps(o, probe);
      args.addAll(['-c:v', encoder, '-b:v', '${vk}k', '-maxrate', '${(vk * 1.5).round()}k', '-bufsize', '${vk * 2}k']);
      switch (encoder) {
        case 'libvpx-vp9':
          args.addAll(['-deadline', 'realtime', '-cpu-used', '8', '-row-mt', '1']);
        case 'libvpx':
          args.addAll(['-deadline', 'realtime', '-cpu-used', '8']);
        case 'libkvazaar':
          args.addAll(['-kvazaar-params', 'preset=ultrafast']);
      }
      if (codec == VideoCodec.hevc && (o.format == OutputFormat.mp4 || o.format == OutputFormat.mov)) {
        args.addAll(['-tag:v', 'hvc1']);
      }
      if (audioEncoder == null) throw const AppFailure(ErrorCode.unsupportedFormat, detail: 'no audio encoder');
      args.addAll(['-c:a', audioEncoder, '-b:a', o.format == OutputFormat.webm ? '96k' : '128k']);
      if (o.format == OutputFormat.mp4 || o.format == OutputFormat.mov) {
        args.addAll(['-movflags', '+faststart']);
      }
    }
    void meta(String key, String? value) {
      final v = value?.trim();
      if (v != null && v.isNotEmpty) args.addAll(['-metadata', '$key=${_cleanMeta(v)}']);
    }

    meta('title', o.title);
    meta('artist', o.artist);
    meta('album', o.album);
    args.add(output);
    return args;
  }

  String _scaleFilter(int? targetShort, MediaProbe? p) {
    if (targetShort == null) return 'scale=trunc(iw/2)*2:trunc(ih/2)*2';
    if (p?.isPortrait ?? false) return 'scale=$targetShort:-2';
    return 'scale=-2:$targetShort';
  }

  static String _secs(Duration d) => (d.inMilliseconds / 1000).toStringAsFixed(3);

  static String _cleanMeta(String v) {
    final s = v.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ');
    return s.length > 200 ? s.substring(0, 200) : s;
  }
}

/// Runs a conversion with real progress reporting and cancellation.
class ConversionEngine {
  ConversionEngine(this._engine);

  final MediaEngine _engine;
  EngineCapabilities? _caps;
  final Map<String, Object> _handles = {};
  final Set<String> _cancelled = {};

  bool get isAvailable => _engine.isAvailable;
  MediaEngine get engine => _engine;

  Future<EngineCapabilities> capabilities() async {
    if (!_engine.isAvailable) return EngineCapabilities.none;
    return _caps ??= EngineCapabilities(await _engine.listEncoders());
  }

  Future<ConversionPlanner> planner() async => ConversionPlanner(await capabilities());

  Future<MediaProbe?> probe(String input) => _engine.probe(input);

  /// Converts [input] into a new file inside [outputDir].
  Future<File> convert({
    required String jobId,
    required String input,
    required Directory outputDir,
    required String baseName,
    required ConversionOptions options,
    void Function(double fraction)? onProgress,
  }) async {
    if (!_engine.isAvailable) throw const AppFailure(ErrorCode.unsupportedFormat, detail: 'engine unavailable');
    _cancelled.remove(jobId);
    final probe = await _engine.probe(input);
    final plan = await planner();
    await outputDir.create(recursive: true);
    final out = File('${outputDir.path}/${FileNameSanitizer.build(baseName, options.format.extension)}');
    final args = plan.buildArguments(input: input, output: out.path, options: options, probe: probe);
    final total = plan.effectiveDuration(options, probe?.duration);

    final result = await _engine.execute(
      args,
      onStarted: (h) {
        _handles[jobId] = h;
        if (_cancelled.contains(jobId)) _engine.cancel(h);
      },
      onProgress: (processed) {
        if (total != null && total.inMilliseconds > 0) {
          onProgress?.call((processed.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0));
        }
      },
    );
    _handles.remove(jobId);
    switch (result.status) {
      case EngineRunStatus.success:
        if (!await out.exists() || await out.length() == 0) {
          throw const AppFailure(ErrorCode.conversionFailed, detail: 'empty output');
        }
        onProgress?.call(1);
        return out;
      case EngineRunStatus.cancelled:
        if (await out.exists()) await out.delete();
        throw const AppFailure(ErrorCode.cancelled);
      case EngineRunStatus.failed:
        if (await out.exists()) await out.delete();
        throw AppFailure(ErrorCode.conversionFailed, detail: result.log);
    }
  }

  Future<void> cancel(String jobId) async {
    _cancelled.add(jobId);
    final h = _handles[jobId];
    if (h != null) await _engine.cancel(h);
  }
}
