// On-device smoke test. Requires an Android device or emulator:
//   flutter test integration_test --dart-define=ADS_MODE=test
// Uses Google's official TEST ad units only.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediaconvert/app/app.dart';
import 'package:mediaconvert/app/bootstrap.dart';
import 'package:mediaconvert/core/ads/ad_config.dart';
import 'package:mediaconvert/core/media/conversion_engine.dart';
import 'package:mediaconvert/shared/providers/providers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('boots, reaches onboarding/home, engine and database work', (tester) async {
    final overrides = await bootstrap();
    await tester.pumpWidget(ProviderScope(overrides: overrides, retry: noAutomaticRetry, child: const MediaConvertApp()));

    // Splash must never block on ads: the next screen appears within seconds.
    final end = DateTime.now().add(const Duration(seconds: 15));
    while (find.byType(NavigationBar).evaluate().isEmpty && find.byType(PageView).evaluate().isEmpty) {
      expect(DateTime.now().isBefore(end), isTrue, reason: 'splash did not finish');
      await tester.pump(const Duration(milliseconds: 100));
    }

    final container = ProviderScope.containerOf(tester.element(find.byType(MediaConvertApp)));
    // Only Google's test ad units may be used by automated tests.
    final config = container.read(adConfigProvider);
    if (config.adsEnabled) {
      expect(AdConfig.isGoogleTestId(config.androidRewardedId), isTrue);
    }
    // FFmpegKit (LGPL build) is loaded and reports its encoders.
    final caps = await container.read(conversionEngineProvider).capabilities();
    expect(caps.supports(OutputFormat.mp3), isTrue);
    expect(caps.supports(OutputFormat.mp4), isTrue);
    // Credits are readable from the on-device database.
    final credits = await container.read(creditServiceProvider).snapshot();
    expect(credits.freePerDay, AdConfig.defaultFreeDownloadsPerDay);
  });
}
