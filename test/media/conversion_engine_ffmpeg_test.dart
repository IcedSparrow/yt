@Tags(['ffmpeg'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/errors/app_failure.dart';
import 'package:mediaconvert/core/media/conversion_engine.dart';

import '../helpers/process_media_engine.dart';

/// End-to-end conversions with a real FFmpeg: the argument vectors produced
/// by the planner are executed and the outputs verified with ffprobe.
/// Encoders are limited to those in the app's FFmpegKit LGPL build.
void main() {
  if (!ProcessMediaEngine.hostHasFfmpeg) {
    test('ffmpeg not installed on host', () {}, skip: 'requires ffmpeg/ffprobe on PATH');
    return;
  }
  final engine = ProcessMediaEngine(allowedEncoders: {
    'libmp3lame', 'aac', 'flac', 'pcm_s16le', 'libvorbis', 'libopus', 'libvpx-vp9', 'libvpx', 'mpeg4',
  });
  final conv = ConversionEngine(engine);
  late Directory dir;
  late String wav, video, portrait;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('mc_conv_');
    wav = '${dir.path}/tone.wav';
    video = '${dir.path}/clip.mkv';
    portrait = '${dir.path}/portrait.mkv';
    await ffmpegGenerate(['-f', 'lavfi', '-i', 'sine=frequency=440:duration=6', '-ac', '2', wav]);
    await ffmpegGenerate([
      '-f', 'lavfi', '-i', 'testsrc2=size=1280x720:rate=24:duration=4',
      '-f', 'lavfi', '-i', 'sine=frequency=660:duration=4',
      '-c:v', 'mpeg4', '-q:v', '5', '-c:a', 'flac', '-shortest', video,
    ]);
    await ffmpegGenerate([
      '-f', 'lavfi', '-i', 'testsrc2=size=720x1280:rate=24:duration=2', '-c:v', 'mpeg4', '-q:v', '5', portrait,
    ]);
  });
  tearDownAll(() => dir.delete(recursive: true));

  Future<File> run(String input, ConversionOptions o, {List<double>? progress, String name = 'out'}) => conv.convert(
        jobId: '${o.format.name}-$name',
        input: input,
        outputDir: Directory('${dir.path}/out'),
        baseName: '${o.format.name}-$name',
        options: o,
        onProgress: progress?.add,
      );

  group('audio', () {
    for (final f in OutputFormat.audioFormats) {
      test('wav -> ${f.name}', () async {
        final progress = <double>[];
        final out = await run(wav, ConversionOptions(format: f, audioBitrateKbps: f.isLossless ? null : 128),
            progress: progress);
        final p = (await engine.probe(out.path))!;
        expect(p.hasAudio, isTrue);
        expect(p.hasVideo, isFalse);
        expect(p.duration!.inMilliseconds, closeTo(6000, 150));
        expect(progress.last, 1.0);
        expect(progress, orderedEquals([...progress]..sort()), reason: 'progress is monotonic');
      });
    }

    test('extract audio from video with trim + metadata', () async {
      final out = await run(
          video,
          const ConversionOptions(
              format: OutputFormat.mp3,
              audioBitrateKbps: 192,
              trimStart: Duration(seconds: 1),
              trimEnd: Duration(seconds: 3),
              title: 'Mój tytuł',
              artist: 'Artysta'),
          name: 'extract');
      final p = (await engine.probe(out.path))!;
      expect(p.hasVideo, isFalse);
      expect(p.duration!.inMilliseconds, closeTo(2000, 150));
      final tags = await Process.run('ffprobe', ['-v', 'quiet', '-show_entries', 'format_tags=title,artist', '-of', 'default=nw=1', out.path]);
      expect(tags.stdout, contains('Mój tytuł'));
      expect(tags.stdout, contains('Artysta'));
    });
  });

  group('video', () {
    for (final f in OutputFormat.videoFormats) {
      test('mkv -> ${f.name} at 360p keeps 16:9', () async {
        final out = await run(video, ConversionOptions(format: f, videoHeight: 360, compression: CompressionLevel.small));
        final p = (await engine.probe(out.path))!;
        expect(p.hasVideo, isTrue);
        expect(p.hasAudio, isTrue);
        expect(p.height, 360);
        expect(p.width, 640);
      });
    }

    test('portrait video: target applies to the short side', () async {
      final out = await run(portrait, const ConversionOptions(format: OutputFormat.mp4, videoHeight: 360), name: 'portrait');
      final p = (await engine.probe(out.path))!;
      expect(p.width, 360);
      expect(p.height, 640);
      expect(p.hasAudio, isFalse);
    });

    test('compression level changes the output size', () async {
      final hi = await run(video, const ConversionOptions(format: OutputFormat.webm, compression: CompressionLevel.high), name: 'hi');
      final lo = await run(video, const ConversionOptions(format: OutputFormat.webm, compression: CompressionLevel.small), name: 'lo');
      expect(await lo.length(), lessThan(await hi.length()));
    });
  });

  test('unsupported request fails with a clear error, not a fake file', () async {
    await expectLater(run(wav, const ConversionOptions(format: OutputFormat.mp4), name: 'bad'),
        throwsA(isA<AppFailure>().having((e) => e.code, 'code', ErrorCode.unsupportedFormat)));
  });

  test('cancel stops the conversion and removes the partial output', () async {
    final long = '${dir.path}/long.mkv';
    await ffmpegGenerate(['-f', 'lavfi', '-i', 'testsrc2=size=1920x1080:rate=30:duration=120', '-c:v', 'mpeg4', '-q:v', '20', long]);
    final future = conv.convert(
      jobId: 'cancel-me',
      input: long,
      outputDir: Directory('${dir.path}/out'),
      baseName: 'cancelled',
      options: const ConversionOptions(format: OutputFormat.webm, compression: CompressionLevel.high),
    );
    await Future<void>.delayed(const Duration(milliseconds: 800));
    await conv.cancel('cancel-me');
    await expectLater(future, throwsA(isA<AppFailure>().having((e) => e.code, 'code', ErrorCode.cancelled)));
    expect(File('${dir.path}/out/cancelled.webm').existsSync(), isFalse);
  });
}
