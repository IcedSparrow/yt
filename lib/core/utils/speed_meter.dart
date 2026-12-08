/// Computes transfer speed over a sliding time window and derives ETA.
class SpeedMeter {
  SpeedMeter({this.window = const Duration(seconds: 4), DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final Duration window;
  final DateTime Function() _clock;
  final List<(DateTime, int)> _samples = [];

  /// Records the absolute number of [bytes] transferred so far.
  void add(int bytes) {
    final now = _clock();
    _samples.add((now, bytes));
    final cutoff = now.subtract(window);
    while (_samples.length > 2 && _samples.first.$1.isBefore(cutoff)) {
      _samples.removeAt(0);
    }
  }

  /// Bytes per second, or null when not enough data.
  double? get bytesPerSecond {
    if (_samples.length < 2) return null;
    final first = _samples.first;
    final last = _samples.last;
    final ms = last.$1.difference(first.$1).inMilliseconds;
    if (ms <= 0) return null;
    return (last.$2 - first.$2) * 1000 / ms;
  }

  Duration? eta(int received, int? total) {
    final bps = bytesPerSecond;
    if (total == null || total <= 0 || bps == null || bps <= 0) return null;
    final remaining = total - received;
    if (remaining <= 0) return Duration.zero;
    return Duration(seconds: (remaining / bps).ceil());
  }

  void reset() => _samples.clear();
}
