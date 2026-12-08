import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';
import 'ad_state.dart';

/// Thin abstraction over the Google User Messaging Platform so the consent
/// flow can be unit tested without the native SDK.
abstract class ConsentBackend {
  /// Updates consent information. Throws [ConsentException] on failure.
  Future<void> requestInfoUpdate({required bool debugEea, required List<String> testDeviceIds});

  /// Shows the consent form when required. Returns an error message or null.
  Future<String?> loadAndShowFormIfRequired();
  Future<bool> canRequestAds();
  Future<bool> privacyOptionsRequired();
  Future<String?> showPrivacyOptionsForm();
  Future<void> reset();
}

class ConsentException implements Exception {
  ConsentException(this.message);
  final String message;
  @override
  String toString() => 'ConsentException($message)';
}

/// Production implementation using `google_mobile_ads` UMP APIs.
class UmpConsentBackend implements ConsentBackend {
  @override
  Future<void> requestInfoUpdate({
    required bool debugEea,
    required List<String> testDeviceIds,
  }) {
    final completer = Completer<void>();
    final params = ConsentRequestParameters(
      consentDebugSettings: (debugEea || testDeviceIds.isNotEmpty)
          ? ConsentDebugSettings(
              debugGeography: debugEea ? DebugGeography.debugGeographyEea : null,
              testIdentifiers: testDeviceIds,
            )
          : null,
    );
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () => completer.complete(),
      (FormError e) => completer.completeError(ConsentException(e.message)),
    );
    return completer.future;
  }

  @override
  Future<String?> loadAndShowFormIfRequired() {
    final completer = Completer<String?>();
    ConsentForm.loadAndShowConsentFormIfRequired((FormError? e) => completer.complete(e?.message));
    return completer.future;
  }

  @override
  Future<bool> canRequestAds() => ConsentInformation.instance.canRequestAds();

  @override
  Future<bool> privacyOptionsRequired() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  @override
  Future<String?> showPrivacyOptionsForm() {
    final completer = Completer<String?>();
    ConsentForm.showPrivacyOptionsForm((FormError? e) => completer.complete(e?.message));
    return completer.future;
  }

  @override
  Future<void> reset() => ConsentInformation.instance.reset();
}

/// Result of the start-up consent flow.
class ConsentResult {
  const ConsentResult({
    required this.phase,
    required this.canRequestAds,
    required this.privacyOptionsRequired,
    this.error,
  });

  final ConsentPhase phase;
  final bool canRequestAds;
  final bool privacyOptionsRequired;
  final String? error;
}

/// Runs the UMP flow recommended by Google:
/// 1. `requestConsentInfoUpdate` on every app start,
/// 2. `loadAndShowConsentFormIfRequired`,
/// 3. only request ads when `canRequestAds()` is true.
class ConsentService {
  ConsentService(this._backend, this._config);

  final ConsentBackend _backend;
  final AdConfig _config;
  Future<ConsentResult>? _inFlight;

  /// Consent from a previous session may already allow requesting ads –
  /// checked before the update completes so the SDK can start in parallel.
  Future<bool> canRequestAds() async {
    try {
      return await _backend.canRequestAds();
    } catch (_) {
      return false;
    }
  }

  /// Gathers consent. Concurrent callers share the same flow.
  Future<ConsentResult> gather() => _inFlight ??= _gather().whenComplete(() => _inFlight = null);

  Future<ConsentResult> _gather() async {
    String? error;
    try {
      await _backend.requestInfoUpdate(
        debugEea: _config.consentDebugGeographyEea,
        testDeviceIds: _config.consentTestDeviceIds,
      );
      error = await _backend.loadAndShowFormIfRequired();
    } on ConsentException catch (e) {
      error = e.message;
    } catch (e) {
      error = e.toString();
    }
    final can = await canRequestAds();
    bool optionsRequired = false;
    try {
      optionsRequired = await _backend.privacyOptionsRequired();
    } catch (_) {}
    final phase = can
        ? (optionsRequired ? ConsentPhase.obtained : ConsentPhase.notRequired)
        : (error != null ? ConsentPhase.error : ConsentPhase.required);
    return ConsentResult(
      phase: phase,
      canRequestAds: can,
      privacyOptionsRequired: optionsRequired,
      error: error,
    );
  }

  /// Lets the user change their privacy choice (Settings → Ad privacy).
  Future<String?> showPrivacyOptions() => _backend.showPrivacyOptionsForm();

  Future<bool> privacyOptionsRequired() async {
    try {
      return await _backend.privacyOptionsRequired();
    } catch (_) {
      return false;
    }
  }
}
