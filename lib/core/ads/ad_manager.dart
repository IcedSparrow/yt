import 'dart:async';

import 'package:flutter/foundation.dart';

import 'ad_config.dart';
import 'ad_service.dart';
import 'ad_state.dart';
import 'banner_ad_service.dart';
import 'download_credit_service.dart';

/// Orchestrates consent → SDK initialisation → ad loading, and connects the
/// rewarded flow with the credit system. Independent from UI and from the
/// download engine (they only see [state] and [watchAdForCredit]).
class AdManager {
  AdManager({
    required this.config,
    required AdService service,
    required DownloadCreditService credits,
  })  : _service = service,
        _credits = credits,
        state = ValueNotifier(AdState(adsEnabled: config.adsEnabled && service.isSupported));

  final AdConfig config;
  final AdService _service;
  final DownloadCreditService _credits;
  final ValueNotifier<AdState> state;

  Future<void>? _sdkInit;
  Future<void>? _initFlow;

  BannerAdService? get bannerService => state.value.bannersAllowed ? _service.banner : null;

  /// Starts the consent flow without blocking the UI. Safe to call repeatedly.
  Future<void> initialize() => _initFlow ??= _initialize();

  Future<void> _initialize() async {
    if (!state.value.adsEnabled) return;
    // Consent obtained in a previous session allows starting the SDK in
    // parallel with the consent update (Google recommended pattern).
    if (await _service.consent.canRequestAds()) {
      _set(state.value.copyWith(canRequestAds: true));
      unawaited(_ensureSdk());
    }
    _set(state.value.copyWith(consent: ConsentPhase.gathering));
    final result = await _service.consent.gather();
    _set(state.value.copyWith(
      consent: result.phase,
      canRequestAds: result.canRequestAds,
      privacyOptionsRequired: result.privacyOptionsRequired,
    ));
    if (result.canRequestAds) await _ensureSdk();
  }

  Future<void> _ensureSdk() => _sdkInit ??= () async {
        try {
          await _service.initializeSdk();
          _set(state.value.copyWith(sdkInitialized: true));
          _service.rewarded?.phase.addListener(_syncRewardedPhase);
        } catch (e) {
          debugPrint('Ads SDK init failed: $e');
          _sdkInit = null;
        }
      }();

  void _syncRewardedPhase() {
    final phase = _service.rewarded?.phase.value;
    if (phase != null) _set(state.value.copyWith(rewarded: phase));
  }

  void _set(AdState s) => state.value = s;

  /// Loads a rewarded ad in advance (e.g. when the user opens a screen where
  /// they may want an extra credit). Never shows anything.
  Future<void> preloadRewarded() async {
    final s = state.value;
    if (!s.adsEnabled || !s.canRequestAds) return;
    await _ensureSdk();
    if (!state.value.sdkInitialized) return;
    if ((await _credits.snapshot()).atMaximum) return;
    await _service.rewarded?.preload();
  }

  /// Shows a rewarded ad AFTER the user explicitly agreed in the dialog.
  /// A credit is granted only from the `onUserEarnedReward` callback.
  Future<RewardOutcome> watchAdForCredit() async {
    final rewarded = _service.rewarded;
    if (!state.value.adsEnabled || rewarded == null) return RewardOutcome.adsDisabled;
    if (rewarded.isShowing) return RewardOutcome.busy;
    if (!state.value.canRequestAds) {
      await initialize();
      if (!state.value.canRequestAds) return RewardOutcome.consentRequired;
    }
    await _ensureSdk();
    if (!state.value.sdkInitialized) return RewardOutcome.notAvailable;
    if ((await _credits.snapshot()).atMaximum) return RewardOutcome.maxCreditsReached;

    final outcome = await rewarded.show(
      onReward: (nonce) async => await _credits.grantReward(nonce) == GrantStatus.granted,
    );
    // Prepare the next ad quietly for a smoother next request.
    unawaited(preloadRewarded());
    return outcome;
  }

  /// Opens the UMP privacy options form (Settings → Ad privacy).
  Future<String?> showPrivacyOptions() async {
    final error = await _service.consent.showPrivacyOptions();
    final can = await _service.consent.canRequestAds();
    _set(state.value.copyWith(canRequestAds: can));
    if (can) unawaited(_ensureSdk());
    return error;
  }

  Future<void> refreshPrivacyRequirement() async {
    final required = await _service.consent.privacyOptionsRequired();
    _set(state.value.copyWith(privacyOptionsRequired: required));
  }
}
