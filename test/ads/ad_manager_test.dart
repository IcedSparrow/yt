import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/ads/ad_config.dart';
import 'package:mediaconvert/core/ads/ad_manager.dart';
import 'package:mediaconvert/core/ads/ad_service.dart';
import 'package:mediaconvert/core/ads/ad_state.dart';
import 'package:mediaconvert/core/ads/download_credit_service.dart';
import 'package:mediaconvert/core/ads/reward_repository.dart';
import 'package:mediaconvert/core/database/app_database.dart';

import '../helpers/fake_ads.dart';
import '../helpers/test_db.dart';

void main() {
  late TestDb t;
  late AppDatabase db;
  late DownloadCreditService credits;
  final config = AdConfig.resolve(
      mode: AdsMode.test, adsEnabled: true, productionAndroidBannerId: '', productionAndroidRewardedId: '');

  setUp(() async {
    t = await TestDb.create();
    db = await t.open();
    credits = DownloadCreditService(RewardRepository(db), config);
  });
  tearDown(() async {
    await db.close();
    await t.dispose();
  });

  test('SDK is initialised only after consent allows requesting ads', () async {
    final service = TestAdService(config, consentBackend: FakeConsent()..can = false);
    final m = AdManager(config: config, service: service, credits: credits);
    await m.initialize();
    expect(service.sdkInits, 0);
    expect(m.state.value.canRequestAds, isFalse);
    expect(await m.watchAdForCredit(), RewardOutcome.consentRequired);
    expect(service.rewardedBackend.loads, 0, reason: 'no ad request without consent');
    expect((await credits.snapshot()).bonusCredits, 0);
  });

  test('watching a full ad grants exactly one credit', () async {
    final service = TestAdService(config);
    final m = AdManager(config: config, service: service, credits: credits);
    await m.initialize();
    expect(service.sdkInits, 1);
    expect(await m.watchAdForCredit(), RewardOutcome.earned);
    expect((await credits.snapshot()).bonusCredits, 1);
  });

  test('skipping the ad grants nothing', () async {
    final service = TestAdService(config,
        rewardedBackend: FakeBackend(() => FakeAd((_, dismiss, _) => dismiss())));
    final m = AdManager(config: config, service: service, credits: credits);
    await m.initialize();
    expect(await m.watchAdForCredit(), RewardOutcome.dismissedWithoutReward);
    expect((await credits.snapshot()).bonusCredits, 0);
  });

  test('ad unavailable -> clear outcome, no credit', () async {
    final service = TestAdService(config, rewardedBackend: FakeBackend(() => null));
    final m = AdManager(config: config, service: service, credits: credits);
    await m.initialize();
    expect(await m.watchAdForCredit(), RewardOutcome.notAvailable);
    expect((await credits.snapshot()).bonusCredits, 0);
  });

  test('at the maximum no ad is shown', () async {
    for (var i = 0; i < 10; i++) {
      await credits.grantReward('n$i');
    }
    final service = TestAdService(config);
    final m = AdManager(config: config, service: service, credits: credits);
    await m.initialize();
    expect(await m.watchAdForCredit(), RewardOutcome.maxCreditsReached);
    expect(service.rewardedBackend.loads, 0);
  });

  test('ads disabled (e.g. misconfigured production build) -> no ads at all', () async {
    final disabled = AdConfig.resolve(
        mode: AdsMode.production, adsEnabled: true, productionAndroidBannerId: '', productionAndroidRewardedId: '');
    final m = AdManager(config: disabled, service: DisabledAdService(disabled), credits: credits);
    await m.initialize();
    expect(await m.watchAdForCredit(), RewardOutcome.adsDisabled);
    expect(m.bannerService, isNull);
  });
}
