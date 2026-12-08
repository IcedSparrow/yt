import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mediaconvert/core/media/media_engine.dart';

/// [MediaEngine] backed by the host's `ffmpeg`/`ffprobe` binaries. Used to
/// run the real argument vectors produced by `ConversionPlanner` in tests
/// (the Android build uses FFmpegKit with the same CLI semantics).
class ProcessMediaEngine implements MediaEngine {
  static bool get hostHasFfmpeg {
    try {
      return Process.runSync('ffmpeg', ['-version']).exitCode == 0 &&
          Process.runSync('ffprobe', ['-version']).exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// Optionally restrict encoders to mimic the FFmpegKit LGPL build.
  ProcessMediaEngine({this.allowedEncoders});
  final Set<String>? allowedEncoders;

  @override
  bool get isAvailable => true;

  @override
  Future<Set<String>> listEncoders() async {
    final r = await Process.run('ffmpeg', ['-hide_banner', '-encoders']);
    final line = RegExp(r'^\s*[VAS][F.][S.][X.][B.][D.]\s+(\S+)', multiLine: true);
    final all = {for (final m in line.allMatches(r.stdout as String)) m.group(1)!};
    return allowedEncoders == null ? all : all.intersection(allowedEncoders!);
  }

  @override
  Future<MediaProbe?> probe(String input, {Duration timeout = const Duration(seconds: 20)}) async {
    final r = await Process.run(
        'ffprobe', ['-v', 'quiet', '-print_format', 'json', '-show_streams', '-show_format', input]);
    if (r.exitCode != 0) return null;
    final j = jsonDecode(r.stdout as String) as Map<String, dynamic>;
    final streams = (j['streams'] as List).cast<Map<String, dynamic>>();
    final v = streams.where((s) => s['codec_type'] == 'video').firstOrNull;
    final a = streams.where((s) => s['codec_type'] == 'audio').firstOrNull;
    final fmt = j['format'] as Map<String, dynamic>;
    final dur = double.tryParse('${fmt['duration']}');
    int? kbps(Object? b) => b == null ? null : (int.tryParse('$b') ?? 0) ~/ 1000;
    return MediaProbe(
      duration: dur == null ? null : Duration(milliseconds: (dur * 1000).round()),
      hasVideo: v != null,
      hasAudio: a != null,
      width: v?['width'] as int?,
      height: v?['height'] as int?,
      videoCodec: v?['codec_name'] as String?,
      audioCodec: a?['codec_name'] as String?,
      audioBitrateKbps: kbps(a?['bit_rate']),
      bitrateKbps: kbps(fmt['bit_rate']),
      sampleRate: int.tryParse('${a?['sample_rate']}'),
      formatName: fmt['format_name'] as String?,
    );
  }

  @override
  Future<EngineRunResult> execute(
    List<String> arguments, {
    void Function(Duration processed)? onProgress,
    void Function(Object handle)? onStarted,
  }) async {
    final p = await Process.start('ffmpeg', ['-progress', 'pipe:1', '-nostats', ...arguments]);
    var cancelled = false;
    _killers[p] = () => cancelled = true;
    onStarted?.call(p);
    final log = StringBuffer();
    final err = p.stderr.transform(utf8.decoder).listen(log.write);
    final out = p.stdout.transform(utf8.decoder).transform(const LineSplitter()).listen((l) {
      if (l.startsWith('out_time_us=')) {
        final us = int.tryParse(l.substring(12));
        if (us != null && us >= 0) onProgress?.call(Duration(microseconds: us));
      }
    });
    final code = await p.exitCode;
    await out.cancel();
    await err.cancel();
    _killers.remove(p);
    if (cancelled) return const EngineRunResult(EngineRunStatus.cancelled);
    return EngineRunResult(code == 0 ? EngineRunStatus.success : EngineRunStatus.failed, log: log.toString());
  }

  final Map<Process, void Function()> _killers = {};

  @override
  Future<void> cancel(Object handle) async {
    if (handle is Process) {
      _killers[handle]?.call();
      handle.kill();
    }
  }
}

/// Generates small test media with ffmpeg's synthetic sources.
Future<void> ffmpegGenerate(List<String> args) async {
  final r = await Process.run('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-y', ...args]);
  if (r.exitCode != 0) throw StateError('fixture generation failed: ${r.stderr}');
}
