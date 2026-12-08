import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediaconvert/app/app.dart';
import 'package:mediaconvert/shared/models/app_settings.dart';
import 'package:mediaconvert/shared/providers/providers.dart';

import '../helpers/pump.dart';
import '../helpers/test_app.dart';

void main() {
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.implicitView!;
    view.physicalSize = const Size(1080, 2400); // typical phone
    view.devicePixelRatio = 2.75;
  });
  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.implicitView!
    ..resetPhysicalSize()
    ..resetDevicePixelRatio());

  Finder navItem(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

  testWidgets('first start: splash -> onboarding -> skip -> home, onboarding remembered', (tester) async {
    await tester.runAsync(() async {
      final app = await TestApp.create(settings: const AppSettings(localeCode: 'en'));
      await tester.pumpWidget(ProviderScope(overrides: app.overrides, retry: noAutomaticRetry, child: const MediaConvertApp()));
      expect(find.text('MediaConvert'), findsWidgets, reason: 'splash');
      await pumpUntil(tester, () => find.text('All your sources in one place').evaluate().isNotEmpty);
      await pumpFor(tester, const Duration(seconds: 1)); // route transition
      await tester.tap(find.text('Skip'));
      await pumpUntil(tester, () => find.text('Analyze link').evaluate().isNotEmpty);

      final container = ProviderScope.containerOf(tester.element(find.byType(MediaConvertApp)));
      expect(container.read(settingsProvider).onboardingDone, isTrue);
      final stored = await container.read(settingsRepositoryProvider).load();
      expect(stored.onboardingDone, isTrue, reason: 'persisted in the database');

      await tester.pumpWidget(const SizedBox());
      await app.dispose();
    });
  });

  testWidgets('home shows credits and all tabs open without errors (PL)', (tester) async {
    await tester.runAsync(() async {
      final app = await TestApp.create(settings: const AppSettings(onboardingDone: true, localeCode: 'pl'));
      await tester.pumpWidget(ProviderScope(overrides: app.overrides, retry: noAutomaticRetry, child: const MediaConvertApp()));
      await pumpUntil(tester, () => find.text('Analizuj link').evaluate().isNotEmpty);
      expect(find.text('Zdobądź kredyt'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      for (final tab in ['Pobrane', 'Konwertuj', 'Biblioteka', 'Ustawienia', 'Start']) {
        await tester.tap(navItem(tab));
        await pumpFor(tester, const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull, reason: tab);
      }
      expect(find.text('Analizuj link'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await app.dispose();
    });
  });

  testWidgets('Analyze with an unsafe link shows a validation error (no request sent)', (tester) async {
    await tester.runAsync(() async {
      final app = await TestApp.create(settings: const AppSettings(onboardingDone: true, localeCode: 'en'));
      await tester.pumpWidget(ProviderScope(overrides: app.overrides, retry: noAutomaticRetry, child: const MediaConvertApp()));
      await pumpUntil(tester, () => find.text('Analyze link').evaluate().isNotEmpty);
      await tester.enterText(find.byType(TextField), 'http://192.168.0.1/video.mp4');
      await pumpFor(tester, const Duration(milliseconds: 500));
      await tester.tap(find.text('Analyze link'));
      await pumpUntil(tester, () => find.textContaining('secure').evaluate().isNotEmpty);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
      await app.dispose();
    });
  });
}
