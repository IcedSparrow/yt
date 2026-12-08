/// Consent (UMP) progress.
enum ConsentPhase { unknown, gathering, obtained, notRequired, required, error }

/// Rewarded ad lifecycle.
enum RewardedPhase { idle, loading, ready, showing, unavailable }

/// Result of a user initiated "watch an ad" action.
enum RewardOutcome {
  /// `onUserEarnedReward` fired and a credit was granted.
  earned,

  /// Ad closed before the reward callback – no credit.
  dismissedWithoutReward,

  /// No ad could be loaded right now.
  notAvailable,

  /// The SDK failed to present the ad.
  failedToShow,

  /// Another ad is currently loading/showing (double tap protection).
  busy,

  /// Ads switched off in configuration or unsupported platform.
  adsDisabled,

  /// Consent does not allow ad requests yet.
  consentRequired,

  /// The user already holds the maximum number of bonus credits.
  maxCreditsReached,
}

/// Snapshot of the ad subsystem, exposed to the UI.
class AdState {
  const AdState({
    this.consent = ConsentPhase.unknown,
    this.canRequestAds = false,
    this.sdkInitialized = false,
    this.rewarded = RewardedPhase.idle,
    this.privacyOptionsRequired = false,
    this.adsEnabled = true,
  });

  final ConsentPhase consent;
  final bool canRequestAds;
  final bool sdkInitialized;
  final RewardedPhase rewarded;
  final bool privacyOptionsRequired;
  final bool adsEnabled;

  bool get bannersAllowed => adsEnabled && canRequestAds && sdkInitialized;

  AdState copyWith({
    ConsentPhase? consent,
    bool? canRequestAds,
    bool? sdkInitialized,
    RewardedPhase? rewarded,
    bool? privacyOptionsRequired,
    bool? adsEnabled,
  }) =>
      AdState(
        consent: consent ?? this.consent,
        canRequestAds: canRequestAds ?? this.canRequestAds,
        sdkInitialized: sdkInitialized ?? this.sdkInitialized,
        rewarded: rewarded ?? this.rewarded,
        privacyOptionsRequired: privacyOptionsRequired ?? this.privacyOptionsRequired,
        adsEnabled: adsEnabled ?? this.adsEnabled,
      );
}
