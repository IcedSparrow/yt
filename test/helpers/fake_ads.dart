import 'package:mediaconvert/core/ads/ad_config.dart';
import 'package:mediaconvert/core/ads/ad_service.dart';
import 'package:mediaconvert/core/ads/banner_ad_service.dart';
import 'package:mediaconvert/core/ads/consent_service.dart';
import 'package:mediaconvert/core/ads/rewarded_ad_service.dart';

/// Scripted ad: the test decides which SDK callbacks fire and in which order.
class FakeAd implements RewardedAdHandle {
  FakeAd(this.script);
  final void Function(void Function() reward, void Function() dismiss, void Function(String) fail) script;
  bool disposed = false;
  int shows = 0;

  @override
  void show({
    required void Function() onUserEarnedReward,
    required void Function() onDismissed,
    required void Function(String error) onFailedToShow,
  }) {
    shows++;
    script(onUserEarnedReward, onDismissed, onFailedToShow);
  }

  @override
  void dispose() => disposed = true;
}

class FakeBackend implements RewardedAdBackend {
  FakeBackend(this.next);
  FakeAd? Function() next;
  int loads = 0;

  @override
  Future<RewardedAdHandle> load(String adUnitId) async {
    loads++;
    final ad = next();
    if (ad == null) throw Exception('no fill');
    return ad;
  }
}

class FakeConsent implements ConsentBackend {
  bool can = false;
  bool optionsRequired = false;
  bool throwOnUpdate = false;
  String? formError;
  int updates = 0;
  int forms = 0;
  bool? lastDebugEea;

  @override
  Future<void> requestInfoUpdate({required bool debugEea, required List<String> testDeviceIds}) async {
    updates++;
    lastDebugEea = debugEea;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    if (throwOnUpdate) throw ConsentException('offline');
  }

  @override
  Future<String?> loadAndShowFormIfRequired() async {
    forms++;
    return formError;
  }

  @override
  Future<bool> canRequestAds() async => can;
  @override
  Future<bool> privacyOptionsRequired() async => optionsRequired;
  @override
  Future<String?> showPrivacyOptionsForm() async => null;
  @override
  Future<void> reset() async {}
}


/// Ad service with scripted SDK behaviour (no Google SDK, no network).
class TestAdService implements AdService {
  TestAdService(AdConfig config, {FakeConsent? consentBackend, FakeBackend? rewardedBackend})
      : consentBackend = consentBackend ?? (FakeConsent()..can = true),
        rewardedBackend = rewardedBackend ??
            FakeBackend(() => FakeAd((reward, dismiss, _) {
                  reward();
                  dismiss();
                })) {
    consent = ConsentService(this.consentBackend, config);
    rewarded = RewardedAdService(backend: this.rewardedBackend, adUnitId: 'test', lateRewardGrace: Duration.zero);
  }

  final FakeConsent consentBackend;
  final FakeBackend rewardedBackend;
  int sdkInits = 0;

  @override
  bool get isSupported => true;
  @override
  late final ConsentService consent;
  @override
  late final RewardedAdService rewarded;
  @override
  BannerAdService? get banner => null;
  @override
  Future<void> initializeSdk() async => sdkInits++;
}
