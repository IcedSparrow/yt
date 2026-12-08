import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/ads/ad_config.dart';

void main() {
  group('AdConfig.resolve', () {
    test('test mode always uses Google official test ids', () {
      final c = AdConfig.resolve(
        mode: AdsMode.test,
        adsEnabled: true,
        productionAndroidBannerId: 'ca-app-pub-1234567890123456/1234567890',
        productionAndroidRewardedId: 'ca-app-pub-1234567890123456/1234567891',
      );
      expect(c.adsEnabled, isTrue);
      expect(c.androidBannerId, 'ca-app-pub-3940256099942544/9214589741');
      expect(c.androidRewardedId, 'ca-app-pub-3940256099942544/5224354917');
      expect(AdConfig.testAndroidAppId, 'ca-app-pub-3940256099942544~3347511713');
    });

    test('production with empty ids disables ads (fail-safe)', () {
      final c = AdConfig.resolve(
          mode: AdsMode.production, adsEnabled: true, productionAndroidBannerId: '', productionAndroidRewardedId: '');
      expect(c.adsEnabled, isFalse);
      expect(c.problems, hasLength(2));
    });

    test('production refuses Google test ids', () {
      final c = AdConfig.resolve(
        mode: AdsMode.production,
        adsEnabled: true,
        productionAndroidBannerId: AdConfig.testAndroidBannerId,
        productionAndroidRewardedId: AdConfig.testAndroidRewardedId,
      );
      expect(c.adsEnabled, isFalse);
      expect(c.problems.join(), contains('TEST'));
    });

    test('production refuses malformed ids', () {
      final c = AdConfig.resolve(
        mode: AdsMode.production,
        adsEnabled: true,
        productionAndroidBannerId: 'banner',
        productionAndroidRewardedId: 'ca-app-pub-1234567890123456/1234567891',
      );
      expect(c.adsEnabled, isFalse);
    });

    test('production with well-formed ids enables ads', () {
      final c = AdConfig.resolve(
        mode: AdsMode.production,
        adsEnabled: true,
        productionAndroidBannerId: 'ca-app-pub-1234567890123456/1234567890',
        productionAndroidRewardedId: 'ca-app-pub-1234567890123456/1234567891',
      );
      expect(c.adsEnabled, isTrue);
      expect(c.problems, isEmpty);
    });

    test('credit rules default to the specification', () {
      final c = AdConfig.resolve(
          mode: AdsMode.test, adsEnabled: true, productionAndroidBannerId: '', productionAndroidRewardedId: '');
      expect(c.creditsPerRewardedAd, 1);
      expect(c.creditsPerDownload, 1);
      expect(c.freeDownloadsPerDay, 1);
      expect(c.maxBonusCredits, 10);
    });
  });
}
