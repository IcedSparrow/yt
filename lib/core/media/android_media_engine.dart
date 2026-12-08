import 'dart:async';

import 'package:ffmpeg_kit_flutter_new_full/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_full/ffmpeg_kit_config.dart';
import 'package:ffmpeg_kit_flutter_new_full/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new_full/return_code.dart';
import 'package:ffmpeg_kit_flutter_new_full/session_state.dart';

import 'media_engine.dart';

/// FFmpegKit based engine. Everything runs locally on the device; files are
/// never uploaded anywhere.
class AndroidMediaEngine implements MediaEngine {
  Set<String>? _encoders;

  @override
  bool get isAvailable => true;

  @override
  Future<Set<String>> listEncoders() async {
    if (_encoders != null) return _encoders!;
    final session = await FFmpegKit.executeWithArguments(['-hide_banner', '-encoders']);
    final out = await session.getOutput() ?? '';
    final result = <String>{};
    // Lines look like: " A....D libmp3lame           libmp3lame MP3 (MPEG audio layer 3)"
    final line = RegExp(r'^\s*[VAS][F.][S.][X.][B.][D.]\s+(\S+)', multiLine: true);
    for (final m in line.allMatches(out)) {
      result.add(m.group(1)!);
    }
    return _encoders = result;
  }

  @override
  Future<MediaProbe?> probe(String input, {Duration timeout = const Duration(seconds: 20)}) async {
    try {
      final session = await FFprobeKit.getMediaInformation(input, timeout.inMilliseconds)
          .timeout(timeout + const Duration(seconds: 2));
      final info = session.getMediaInformation();
      if (info == null) return null;
      final streams = info.getStreams();
      final video = streams.where((s) => s.getType() == 'video').firstOrNull;
      final audio = streams.where((s) => s.getType() == 'audio').firstOrNull;
      final durationSec = double.tryParse(info.getDuration() ?? '');
      int? kbps(String? bps) {
        final v = int.tryParse(bps ?? '');
        return v == null ? null : (v / 1000).round();
      }

      var rotation = 0;
      if (video != null) {
        final props = video.getAllProperties() ?? const {};
        final tags = props['tags'];
        if (tags is Map && tags['rotate'] != null) {
          rotation = int.tryParse('${tags['rotate']}') ?? 0;
        }
        final side = props['side_data_list'];
        if (side is List) {
          for (final s in side) {
            if (s is Map && s['rotation'] != null) {
              rotation = (num.tryParse('${s['rotation']}') ?? 0).round();
            }
          }
        }
      }
      return MediaProbe(
        duration: durationSec == null ? null : Duration(milliseconds: (durationSec * 1000).round()),
        hasVideo: video != null && !_isAttachedPicture(video.getAllProperties()),
        hasAudio: audio != null,
        width: video?.getWidth(),
        height: video?.getHeight(),
        rotation: rotation.abs(),
        videoCodec: video?.getCodec(),
        audioCodec: audio?.getCodec(),
        audioBitrateKbps: kbps(audio?.getBitrate()),
        bitrateKbps: kbps(info.getBitrate()),
        sampleRate: int.tryParse(audio?.getSampleRate() ?? ''),
        formatName: info.getFormat(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Cover art in audio files is reported as a video stream – ignore it.
  static bool _isAttachedPicture(Map<dynamic, dynamic>? props) {
    final disposition = props?['disposition'];
    return disposition is Map && disposition['attached_pic'] == 1;
  }

  @override
  Future<EngineRunResult> execute(
    List<String> arguments, {
    void Function(Duration processed)? onProgress,
    void Function(Object handle)? onStarted,
  }) async {
    final completer = Completer<EngineRunResult>();
    final session = await FFmpegKit.executeWithArgumentsAsync(
      arguments,
      (s) async {
        final rc = await s.getReturnCode();
        if (ReturnCode.isSuccess(rc)) {
          completer.complete(const EngineRunResult(EngineRunStatus.success));
        } else if (ReturnCode.isCancel(rc)) {
          completer.complete(const EngineRunResult(EngineRunStatus.cancelled));
        } else {
          final logs = await s.getLogsAsString();
          final tail = logs.length > 4000 ? logs.substring(logs.length - 4000) : logs;
          completer.complete(EngineRunResult(EngineRunStatus.failed, log: tail));
        }
      },
      null,
      (stats) {
        final t = stats.getTime();
        if (t > 0) onProgress?.call(Duration(milliseconds: t));
      },
    );
    final id = session.getSessionId();
    if (id != null) onStarted?.call(id);
    // Guard against a session that failed before the callback was attached.
    if (await session.getState() == SessionState.failed && !completer.isCompleted) {
      completer.complete(const EngineRunResult(EngineRunStatus.failed, log: 'session failed to start'));
    }
    return completer.future;
  }

  @override
  Future<void> cancel(Object handle) async {
    if (handle is int) await FFmpegKit.cancel(handle);
  }

  /// Reduces log noise in release builds.
  static Future<void> configure() async {
    try {
      await FFmpegKitConfig.enableRedirection();
    } catch (_) {}
  }
}
