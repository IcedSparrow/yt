import 'package:flutter/foundation.dart';

/// Which set of ad unit IDs is used.
enum AdsMode { test, production }

/// ============================================================================
///  CENTRAL ADMOB + CREDIT CONFIGURATION
/// ============================================================================
///
/// 1. Put YOUR production ad unit IDs into the `_prod*` constants below
///    (or pass them at build time with `--dart-define`, see ADMOB_SETUP.md).
/// 2. Put YOUR AdMob **App ID** into `android/key.properties`
///    (`admob.appId=ca-app-pub-XXXX~YYYY`) – it is injected into
///    AndroidManifest.xml by Gradle. Debug builds always use Google's test
///    App ID.
/// 3. Build release with `--dart-define=ADS_MODE=production` (the default for
///    release builds).
///
/// Safety rules enforced here:
/// * debug/profile builds default to [AdsMode.test];
/// * release builds default to [AdsMode.production];
/// * in production mode, Google's test IDs or empty IDs are rejected and ads
///   are switched OFF (fail-safe) instead of silently serving test ads.
/// ============================================================================
class AdConfig {
  const AdConfig({
    required this.mode,
    required this.adsEnabled,
    required this.androidBannerId,
    required this.androidRewardedId,
    required this.iosBannerId,
    required this.iosRewardedId,
    this.creditsPerRewardedAd = defaultCreditsPerRewardedAd,
    this.creditsPerDownload = defaultCreditsPerDownload,
    this.freeDownloadsPerDay = defaultFreeDownloadsPerDay,
    this.maxBonusCredits = defaultMaxBonusCredits,
    this.consentDebugGeographyEea = false,
    this.consentTestDeviceIds = const [],
    this.problems = const [],
  });

  // ---------------------------------------------------------------- credits
  /// 1 watched rewarded ad = 1 additional download credit.
  static const int defaultCreditsPerRewardedAd = 1;

  /// 1 download = 1 credit.
  static const int defaultCreditsPerDownload = 1;

  /// 1 free download per day.
  static const int defaultFreeDownloadsPerDay = 1;

  /// A user may hold at most 10 additional (bonus) credits.
  static const int defaultMaxBonusCredits = 10;

  // ------------------------------------------------- Google official test IDs
  // Source: https://developers.google.com/admob/android/test-ads
  //         https://developers.google.com/admob/ios/test-ads
  static const String testAndroidAppId = 'ca-app-pub-3940256099942544~3347511713';
  static const String testAndroidBannerId = 'ca-app-pub-3940256099942544/9214589741';
  static const String testAndroidRewardedId = 'ca-app-pub-3940256099942544/5224354917';
  static const String testIosAppId = 'ca-app-pub-3940256099942544~1458002511';
  static const String testIosBannerId = 'ca-app-pub-3940256099942544/2435281174';
  static const String testIosRewardedId = 'ca-app-pub-3940256099942544/1712485313';

  // ---------------------------------------------- YOUR production IDs (edit)
  // Leave empty until you have created the ad units in the AdMob console.
  // Never invent IDs. Values passed with --dart-define take precedence.
  static const String _prodAndroidBannerId = '';
  static const String _prodAndroidRewardedId = '';
  static const String _prodIosBannerId = '';
  static const String _prodIosRewardedId = '';

  final AdsMode mode;
  final bool adsEnabled;
  final String androidBannerId;
  final String androidRewardedId;
  final String iosBannerId;
  final String iosRewardedId;
  final int creditsPerRewardedAd;
  final int creditsPerDownload;
  final int freeDownloadsPerDay;
  final int maxBonusCredits;

  /// Forces the UMP form to behave as for an EEA user (testing only).
  final bool consentDebugGeographyEea;
  final List<String> consentTestDeviceIds;

  /// Configuration problems detected at start-up (empty when valid).
  final List<String> problems;

  bool get isTestMode => mode == AdsMode.test;

  static bool isGoogleTestId(String id) => id.startsWith('ca-app-pub-3940256099942544');

  /// Builds the configuration from compile-time `--dart-define` values.
  factory AdConfig.fromEnvironment() {
    const modeRaw = String.fromEnvironment('ADS_MODE');
    final mode = switch (modeRaw) {
      'production' => AdsMode.production,
      'test' => AdsMode.test,
      _ => kReleaseMode ? AdsMode.production : AdsMode.test,
    };
    const enabledFlag = bool.fromEnvironment('ADS_ENABLED', defaultValue: true);
    const debugEea = bool.fromEnvironment('UMP_DEBUG_EEA');
    const testDevices = String.fromEnvironment('UMP_TEST_DEVICE_IDS');

    const envBanner = String.fromEnvironment('ADMOB_ANDROID_BANNER_ID');
    const envRewarded = String.fromEnvironment('ADMOB_ANDROID_REWARDED_ID');
    const envIosBanner = String.fromEnvironment('ADMOB_IOS_BANNER_ID');
    const envIosRewarded = String.fromEnvironment('ADMOB_IOS_REWARDED_ID');

    return AdConfig.resolve(
      mode: mode,
      adsEnabled: enabledFlag,
      productionAndroidBannerId: envBanner.isNotEmpty ? envBanner : _prodAndroidBannerId,
      productionAndroidRewardedId:
          envRewarded.isNotEmpty ? envRewarded : _prodAndroidRewardedId,
      productionIosBannerId: envIosBanner.isNotEmpty ? envIosBanner : _prodIosBannerId,
      productionIosRewardedId:
          envIosRewarded.isNotEmpty ? envIosRewarded : _prodIosRewardedId,
      consentDebugGeographyEea: debugEea && mode == AdsMode.test,
      consentTestDeviceIds: testDevices.isEmpty
          ? const []
          : testDevices.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
    );
  }

  /// Pure resolution logic (unit tested).
  factory AdConfig.resolve({
    required AdsMode mode,
    required bool adsEnabled,
    required String productionAndroidBannerId,
    required String productionAndroidRewardedId,
    String productionIosBannerId = '',
    String productionIosRewardedId = '',
    bool consentDebugGeographyEea = false,
    List<String> consentTestDeviceIds = const [],
  }) {
    if (mode == AdsMode.test) {
      return AdConfig(
        mode: mode,
        adsEnabled: adsEnabled,
        androidBannerId: testAndroidBannerId,
        androidRewardedId: testAndroidRewardedId,
        iosBannerId: testIosBannerId,
        iosRewardedId: testIosRewardedId,
        consentDebugGeographyEea: consentDebugGeographyEea,
        consentTestDeviceIds: consentTestDeviceIds,
      );
    }
    final problems = <String>[];
    final idPattern = RegExp(r'^ca-app-pub-\d{16}/\d{10}$');
    void check(String name, String id) {
      if (id.isEmpty) {
        problems.add('$name is empty');
      } else if (isGoogleTestId(id)) {
        problems.add('$name is a Google TEST id in production mode');
      } else if (!idPattern.hasMatch(id)) {
        problems.add('$name has an invalid format');
      }
    }

    check('androidBannerId', productionAndroidBannerId);
    check('androidRewardedId', productionAndroidRewardedId);
    return AdConfig(
      mode: mode,
      // Fail-safe: misconfigured production builds show no ads at all.
      adsEnabled: adsEnabled && problems.isEmpty,
      androidBannerId: productionAndroidBannerId,
      androidRewardedId: productionAndroidRewardedId,
      iosBannerId: productionIosBannerId,
      iosRewardedId: productionIosRewardedId,
      consentTestDeviceIds: consentTestDeviceIds,
      problems: problems,
    );
  }
}
