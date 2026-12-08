import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/errors/app_failure.dart';
import 'package:mediaconvert/core/media/conversion_engine.dart';
import 'package:mediaconvert/core/media/media_engine.dart';
import 'package:mediaconvert/shared/models/media_models.dart';

/// Encoders of the FFmpegKit "full" LGPL Android build used by the app.
const lgplAndroid = EngineCapabilities({
  'libmp3lame', 'aac', 'flac', 'pcm_s16le', 'libvorbis', 'libopus',
  'libopenh264', 'h264_mediacodec', 'libkvazaar', 'hevc_mediacodec', 'libvpx-vp9', 'libvpx', 'mpeg4',
});

void main() {
  const planner = ConversionPlanner(lgplAndroid);
  const video1080 = MediaProbe(
      duration: Duration(seconds: 60), hasVideo: true, hasAudio: true, width: 1920, height: 1080, audioBitrateKbps: 128);

  test('offers all audio + video formats for video and only audio for audio', () {
    expect(planner.formatsForSource(MediaKind.video), containsAll(OutputFormat.values));
    expect(planner.formatsForSource(MediaKind.audio), OutputFormat.audioFormats);
    expect(planner.formatsForSource(MediaKind.image), isEmpty);
    expect(planner.formatsForSource(MediaKind.video, hasAudio: false), OutputFormat.videoFormats);
  });

  test('hides formats the engine cannot produce', () {
    const noMp3 = ConversionPlanner(EngineCapabilities({'aac', 'mpeg4'}));
    expect(noMp3.formatsForSource(MediaKind.audio), [OutputFormat.m4a, OutputFormat.aac]);
    expect(noMp3.formatsForSource(MediaKind.video, hasAudio: false), [OutputFormat.mp4, OutputFormat.mkv, OutputFormat.mov]);
  });

  test('never offers resolutions above the source (no fake upscaling)', () {
    expect(planner.heightsForSource(video1080), [360, 480, 720, 1080]);
    const portrait = MediaProbe(hasVideo: true, width: 720, height: 1280);
    expect(planner.heightsForSource(portrait), [360, 480, 720]);
    const rotated = MediaProbe(hasVideo: true, width: 1280, height: 720, rotation: 90);
    expect(rotated.isPortrait, isTrue);
    expect(planner.heightsForSource(rotated).last, 720);
  });

  test('warns when a higher bitrate than the source is requested', () {
    expect(planner.isUpsampling(const ConversionOptions(format: OutputFormat.mp3, audioBitrateKbps: 320), video1080),
        isTrue);
    expect(planner.isUpsampling(const ConversionOptions(format: OutputFormat.mp3, audioBitrateKbps: 128), video1080),
        isFalse);
    expect(planner.isUpsampling(const ConversionOptions(format: OutputFormat.flac), video1080), isFalse);
  });

  test('size estimate follows bitrate, duration and trim', () {
    const o = ConversionOptions(format: OutputFormat.mp3, audioBitrateKbps: 128);
    expect(planner.estimateSize(o, video1080), 128 * 1000 ~/ 8 * 60);
    const trimmed = ConversionOptions(
        format: OutputFormat.mp3, audioBitrateKbps: 128, trimStart: Duration(seconds: 10), trimEnd: Duration(seconds: 40));
    expect(planner.estimateSize(trimmed, video1080), 128 * 1000 ~/ 8 * 30);
    expect(planner.estimateSize(o, null), isNull);
    final small = planner.estimateSize(
        const ConversionOptions(format: OutputFormat.mp4, videoHeight: 360, compression: CompressionLevel.small), video1080)!;
    final big = planner.estimateSize(const ConversionOptions(format: OutputFormat.mp4), video1080)!;
    expect(small, lessThan(big));
  });

  test('audio arguments: extract stream, encoder, bitrate, metadata', () {
    final args = planner.buildArguments(
      input: '/in/v.mp4',
      output: '/out/a.mp3',
      options: const ConversionOptions(format: OutputFormat.mp3, audioBitrateKbps: 192, title: 'T\u0007itle', artist: 'A'),
      probe: video1080,
    );
    expect(args, containsAllInOrder(['-i', '/in/v.mp4', '-map', '0:a:0', '-vn', '-c:a', 'libmp3lame', '-b:a', '192k']));
    expect(args, containsAllInOrder(['-metadata', 'title=T itle', '-metadata', 'artist=A']));
    expect(args.last, '/out/a.mp3');
  });

  test('lossless formats have no bitrate', () {
    final args = planner.buildArguments(
        input: 'i', output: 'o.flac', options: const ConversionOptions(format: OutputFormat.flac), probe: video1080);
    expect(args, isNot(contains('-b:a')));
    expect(args, containsAllInOrder(['-c:a', 'flac']));
  });

  test('video arguments: codec, scaling keeps aspect ratio, faststart', () {
    final args = planner.buildArguments(
        input: 'i', output: 'o.mp4', options: const ConversionOptions(format: OutputFormat.mp4, videoHeight: 720),
        probe: video1080);
    expect(args, containsAllInOrder(['-vf', 'scale=-2:720']));
    expect(args, containsAllInOrder(['-c:v', 'libopenh264']));
    expect(args, contains('+faststart'));
    final webm = planner.buildArguments(
        input: 'i', output: 'o.webm', options: const ConversionOptions(format: OutputFormat.webm), probe: video1080);
    expect(webm, containsAllInOrder(['-c:v', 'libvpx-vp9']));
    expect(webm, containsAllInOrder(['-c:a', 'libopus']));
  });

  test('trim adds -ss / -t and rejects empty ranges', () {
    final args = planner.buildArguments(
        input: 'i',
        output: 'o.mp3',
        options: const ConversionOptions(
            format: OutputFormat.mp3, trimStart: Duration(milliseconds: 1500), trimEnd: Duration(seconds: 4)),
        probe: video1080);
    expect(args, containsAllInOrder(['-ss', '1.500', '-i', 'i', '-t', '2.500']));
    expect(
        () => planner.buildArguments(
            input: 'i',
            output: 'o.mp3',
            options: const ConversionOptions(
                format: OutputFormat.mp3, trimStart: Duration(seconds: 5), trimEnd: Duration(seconds: 5)),
            probe: video1080),
        throwsA(isA<AppFailure>()));
  });

  test('audio-only source cannot become a video', () {
    expect(
        () => planner.buildArguments(
            input: 'i',
            output: 'o.mp4',
            options: const ConversionOptions(format: OutputFormat.mp4),
            probe: const MediaProbe(hasAudio: true)),
        throwsA(isA<AppFailure>().having((e) => e.code, 'code', ErrorCode.unsupportedFormat)));
  });

  test('options survive serialization into the task row', () {
    const o = ConversionOptions(
        format: OutputFormat.mkv, videoHeight: 480, videoCodec: VideoCodec.vp9, compression: CompressionLevel.small,
        trimStart: Duration(seconds: 1), trimEnd: Duration(seconds: 9), title: 'x');
    final back = ConversionOptions.fromJson(o.toJson())!;
    expect(back.toJson(), o.toJson());
  });
}
