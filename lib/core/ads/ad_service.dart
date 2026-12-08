import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';
import 'banner_ad_service.dart';
import 'consent_service.dart';
import 'rewarded_ad_service.dart';

/// Platform specific ad integration. The rest of the app talks to
/// `AdManager`, never to the SDK directly.
abstract class AdService {
  bool get isSupported;
  ConsentService get consent;
  RewardedAdService? get rewarded;
  BannerAdService? get banner;

  /// Initializes the ads SDK. Must only be called once consent allows it.
  Future<void> initializeSdk();
}

/// Android (and future iOS) implementation backed by `google_mobile_ads`.
class AndroidAdService implements AdService {
  AndroidAdService(this._config, {ConsentBackend? consentBackend, RewardedAdBackend? rewardedBackend})
      : consent = ConsentService(consentBackend ?? UmpConsentBackend(), _config),
        rewarded = RewardedAdService(
          backend: rewardedBackend ?? GoogleRewardedAdBackend(),
          adUnitId: _config.androidRewardedId,
        ),
        banner = BannerAdService(adUnitId: _config.androidBannerId);

  final AdConfig _config;

  @override
  bool get isSupported => true;

  @override
  final ConsentService consent;

  @override
  final RewardedAdService rewarded;

  @override
  final BannerAdService banner;

  @override
  Future<void> initializeSdk() async {
    if (_config.isTestMode && _config.consentTestDeviceIds.isNotEmpty) {
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(testDeviceIds: _config.consentTestDeviceIds),
      );
    }
    await MobileAds.instance.initialize();
  }
}

/// Consent backend used where ads are not available.
class _NoAdsConsentBackend implements ConsentBackend {
  @override
  Future<bool> canRequestAds() async => false;
  @override
  Future<String?> loadAndShowFormIfRequired() async => null;
  @override
  Future<bool> privacyOptionsRequired() async => false;
  @override
  Future<void> requestInfoUpdate({required bool debugEea, required List<String> testDeviceIds}) async {}
  @override
  Future<String?> showPrivacyOptionsForm() async => null;
  @override
  Future<void> reset() async {}
}

/// Used when ads are disabled by configuration, in tests and on platforms
/// without AdMob support (Flutter Web – see `web_ad_service.dart`).
class DisabledAdService implements AdService {
  DisabledAdService(AdConfig config) : consent = ConsentService(_NoAdsConsentBackend(), config);

  @override
  bool get isSupported => false;
  @override
  final ConsentService consent;
  @override
  RewardedAdService? get rewarded => null;
  @override
  BannerAdService? get banner => null;
  @override
  Future<void> initializeSdk() async {}
}
