import 'package:flutter_test/flutter_test.dart';

/// Pumps frames in real time until [condition] holds. Used together with
/// `tester.runAsync` when the code under test does real I/O (SQLite).
Future<void> pumpUntil(WidgetTester tester, bool Function() condition,
    {Duration timeout = const Duration(seconds: 10)}) async {
  final end = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(end)) throw TestFailure('condition not met within $timeout');
    await Future<void>.delayed(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> pumpFor(WidgetTester tester, Duration d) async {
  final end = DateTime.now().add(d);
  while (DateTime.now().isBefore(end)) {
    await Future<void>.delayed(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
  }
}
