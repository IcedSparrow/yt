import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediaconvert/core/ads/ad_state.dart';
import 'package:mediaconvert/features/rewards/reward_flow.dart';
import 'package:mediaconvert/l10n/generated/app_localizations.dart';
import 'package:mediaconvert/shared/providers/providers.dart';

import '../helpers/fake_ads.dart';
import '../helpers/pump.dart';
import '../helpers/test_app.dart';

void main() {
  late TestApp app;
  late ProviderContainer container;
  RewardOutcome? outcome;
  var flowDone = false;

  Future<void> pumpHost(WidgetTester tester, {Locale locale = const Locale('pl')}) async {
    outcome = null;
    flowDone = false;
    await tester.pumpWidget(ProviderScope(
      overrides: app.overrides,
      retry: noAutomaticRetry,
      child: MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        home: Consumer(
          builder: (context, ref, _) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  outcome = await runRewardFlow(context, ref);
                  flowDone = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ));
    container = ProviderScope.containerOf(tester.element(find.text('open')));
    await container.read(adManagerProvider).initialize(); // scripted consent + SDK
  }

  Future<int> bonus() async => (await container.read(creditServiceProvider).snapshot()).bonusCredits;

  Future<void> openDialog(WidgetTester tester, String title) async {
    await tester.tap(find.text('open'));
    await pumpUntil(tester, () => find.text(title).evaluate().isNotEmpty);
  }

  Future<void> finish(WidgetTester tester) async {
    await pumpFor(tester, const Duration(milliseconds: 200));
    await tester.pumpWidget(const SizedBox());
    await app.dispose();
  }

  testWidgets('shows the exact Polish consent texts before any ad', (tester) async {
    await tester.runAsync(() async {
      app = await TestApp.create();
      await pumpHost(tester);
      await openDialog(tester, 'Odblokuj dodatkowe pobranie');
      expect(find.text('Obejrzyj reklamę, aby otrzymać 1 dodatkowy kredyt pobierania.'), findsOneWidget);
      expect(find.text('Obejrzyj reklamę'), findsOneWidget);
      expect(find.text('Nie teraz'), findsOneWidget);
      expect(app.ads.rewarded.isShowing, isFalse, reason: 'nothing is shown before consent');
      await tester.tap(find.text('Nie teraz'));
      await pumpUntil(tester, () => flowDone);
      await finish(tester);
    });
  });

  testWidgets('"Nie teraz" closes the dialog: no ad shown, no credit', (tester) async {
    await tester.runAsync(() async {
      app = await TestApp.create();
      await pumpHost(tester);
      await openDialog(tester, 'Odblokuj dodatkowe pobranie');
      await tester.tap(find.text('Nie teraz'));
      await pumpUntil(tester, () => flowDone);
      expect(outcome, isNull);
      await pumpUntil(tester, () => find.text('Odblokuj dodatkowe pobranie').evaluate().isEmpty);
      expect(app.ads.rewarded.isShowing, isFalse);
      expect(await bonus(), 0);
      await finish(tester);
    });
  });

  testWidgets('"Obejrzyj reklamę" -> reward callback -> +1 credit', (tester) async {
    await tester.runAsync(() async {
      app = await TestApp.create();
      await pumpHost(tester);
      await openDialog(tester, 'Odblokuj dodatkowe pobranie');
      await tester.tap(find.text('Obejrzyj reklamę'));
      await pumpUntil(tester, () => flowDone);
      expect(outcome, RewardOutcome.earned);
      expect(await bonus(), 1);
      expect(find.byType(SnackBar), findsOneWidget);
      await finish(tester);
    });
  });

  testWidgets('ad closed early -> no credit and a message', (tester) async {
    await tester.runAsync(() async {
      app = await TestApp.create(
          ads: TestAdService(TestApp.config,
              rewardedBackend: FakeBackend(() => FakeAd((_, dismiss, _) => dismiss()))));
      await pumpHost(tester, locale: const Locale('en'));
      await openDialog(tester, 'Unlock an extra download');
      await tester.tap(find.text('Watch ad'));
      await pumpUntil(tester, () => flowDone);
      expect(outcome, RewardOutcome.dismissedWithoutReward);
      expect(await bonus(), 0);
      expect(find.byType(SnackBar), findsOneWidget);
      await finish(tester);
    });
  });

  testWidgets('double tap opens only one flow', (tester) async {
    await tester.runAsync(() async {
      app = await TestApp.create();
      await pumpHost(tester, locale: const Locale('en'));
      await tester.tap(find.text('open'));
      await tester.tap(find.text('open'), warnIfMissed: false);
      await pumpUntil(tester, () => find.text('Unlock an extra download').evaluate().isNotEmpty);
      expect(find.text('Unlock an extra download'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await pumpUntil(tester, () => flowDone);
      await finish(tester);
    });
  });
}
