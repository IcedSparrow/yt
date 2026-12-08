import 'dart:math' as math;

abstract final class Formatters {
  static String bytes(num? value, {int decimals = 1}) {
    if (value == null || value < 0) return '—';
    if (value < 1024) return '${value.toInt()} B';
    const units = ['KB', 'MB', 'GB', 'TB'];
    var v = value / 1024;
    var i = 0;
    while (v >= 1024 && i < units.length - 1) {
      v /= 1024;
      i++;
    }
    return '${v.toStringAsFixed(v >= 100 ? 0 : decimals)} ${units[i]}';
  }

  static String speed(num? bytesPerSecond) =>
      bytesPerSecond == null ? '—' : '${bytes(bytesPerSecond)}/s';

  static String duration(Duration? d) {
    if (d == null) return '—';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  /// Parses "hh:mm:ss", "mm:ss" or "ss(.ms)" into a [Duration].
  static Duration? parseClock(String input) {
    final t = input.trim();
    if (t.isEmpty) return null;
    final parts = t.split(':');
    if (parts.length > 3) return null;
    double total = 0;
    for (final p in parts) {
      final v = double.tryParse(p);
      if (v == null || v < 0) return null;
      total = total * 60 + v;
    }
    return Duration(milliseconds: (total * 1000).round());
  }

  /// Parses ISO-8601 durations such as "PT1H2M3S" (YouTube Data API).
  static Duration? parseIso8601(String? iso) {
    if (iso == null) return null;
    final m = RegExp(r'^P(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$')
        .firstMatch(iso);
    if (m == null) return null;
    int g(int i) => int.tryParse(m.group(i) ?? '') ?? 0;
    return Duration(days: g(1), hours: g(2), minutes: g(3), seconds: g(4));
  }

  static double clamp01(double v) => math.max(0, math.min(1, v));
}
