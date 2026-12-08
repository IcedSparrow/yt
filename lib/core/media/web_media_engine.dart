import 'media_engine.dart';

/// Placeholder engine for a future Flutter Web build.
///
/// Planned approach: ffmpeg.wasm (FFmpeg compiled to WebAssembly) running in
/// a Web Worker, fed with `File`/`Blob` objects from `<input type=file>`.
/// Constraints to respect:
/// * browser memory (~2 GB wasm limit) – large videos must be rejected early,
/// * multi-threaded core requires COOP/COEP headers (SharedArrayBuffer),
/// * CORS blocks reading media from most third-party sites, so remote
///   downloads are limited to CORS-enabled direct URLs,
/// * results are offered as browser downloads (no MediaStore).
///
/// Until that is implemented the engine reports itself as unavailable and the
/// UI hides conversion features instead of faking them.
class WebMediaEngine implements MediaEngine {
  @override
  bool get isAvailable => false;

  @override
  Future<Set<String>> listEncoders() async => const {};

  @override
  Future<MediaProbe?> probe(String input, {Duration timeout = const Duration(seconds: 20)}) async =>
      null;

  @override
  Future<EngineRunResult> execute(
    List<String> arguments, {
    void Function(Duration processed)? onProgress,
    void Function(Object handle)? onStarted,
  }) async =>
      const EngineRunResult(EngineRunStatus.failed, log: 'Web media engine not available yet');

  @override
  Future<void> cancel(Object handle) async {}
}
