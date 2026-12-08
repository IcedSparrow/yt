import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_state.dart';

/// A loaded rewarded ad that can be shown exactly once.
abstract class RewardedAdHandle {
  void show({
    required void Function() onUserEarnedReward,
    required void Function() onDismissed,
    required void Function(String error) onFailedToShow,
  });
  void dispose();
}

/// Loads rewarded ads. Abstracted so tests can drive every callback order.
abstract class RewardedAdBackend {
  Future<RewardedAdHandle> load(String adUnitId);
}

/// Production backend based on `google_mobile_ads`.
class GoogleRewardedAdBackend implements RewardedAdBackend {
  @override
  Future<RewardedAdHandle> load(String adUnitId) {
    final completer = Completer<RewardedAdHandle>();
    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => completer.complete(_GoogleRewardedHandle(ad)),
        onAdFailedToLoad: (err) => completer.completeError(StateError(err.message)),
      ),
    );
    return completer.future;
  }
}

class _GoogleRewardedHandle implements RewardedAdHandle {
  _GoogleRewardedHandle(this._ad);
  final RewardedAd _ad;
  bool _disposed = false;

  @override
  void show({
    required void Function() onUserEarnedReward,
    required void Function() onDismissed,
    required void Function(String error) onFailedToShow,
  }) {
    _ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (ad) {
        dispose();
        onDismissed();
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        dispose();
        onFailedToShow(err.message);
      },
    );
    // The reward amount configured in the AdMob console is ignored on
    // purpose: the number of credits comes from AdConfig (single source).
    _ad.show(onUserEarnedReward: (_, _) => onUserEarnedReward());
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _ad.dispose();
  }
}

/// Manages one rewarded ad at a time and guarantees:
/// * no concurrent show (double-tap / parallel calls return [RewardOutcome.busy]),
/// * the reward is granted ONLY from `onUserEarnedReward`, at most once per
///   impression (unique nonce + local flag; the repository also enforces
///   uniqueness of the nonce),
/// * dismissing the ad never grants anything,
/// * no fake reward when no ad is available.
class RewardedAdService {
  RewardedAdService({
    required RewardedAdBackend backend,
    required String adUnitId,
    this.loadTimeout = const Duration(seconds: 12),
    this.adExpiry = const Duration(minutes: 55),
    this.lateRewardGrace = const Duration(milliseconds: 400),
    DateTime Function()? clock,
  })  : _backend = backend,
        _adUnitId = adUnitId,
        _clock = clock ?? DateTime.now;

  final RewardedAdBackend _backend;
  final String _adUnitId;
  final Duration loadTimeout;

  /// Google recommends not showing rewarded ads older than one hour.
  final Duration adExpiry;

  /// Some SDK versions deliver the reward callback just after dismissal.
  final Duration lateRewardGrace;
  final DateTime Function() _clock;

  final ValueNotifier<RewardedPhase> phase = ValueNotifier(RewardedPhase.idle);

  RewardedAdHandle? _ad;
  DateTime? _loadedAt;
  Future<bool>? _loading;
  bool _showing = false;
  final Random _random = Random.secure();

  bool get isShowing => _showing;
  bool get isReady =>
      _ad != null && _loadedAt != null && _clock().difference(_loadedAt!) < adExpiry;

  /// Preloads an ad (no-op when one is ready or loading).
  Future<bool> preload() {
    if (isReady) return Future.value(true);
    return _loading ??= _load().whenComplete(() => _loading = null);
  }

  Future<bool> _load() async {
    _ad?.dispose();
    _ad = null;
    phase.value = RewardedPhase.loading;
    try {
      _ad = await _backend.load(_adUnitId).timeout(loadTimeout);
      _loadedAt = _clock();
      phase.value = RewardedPhase.ready;
      return true;
    } catch (_) {
      phase.value = RewardedPhase.unavailable;
      return false;
    }
  }

  String _newNonce() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Shows the ad. [onReward] is invoked at most once with a unique nonce and
  /// must persist the reward; its result decides the [RewardOutcome.earned].
  Future<RewardOutcome> show({required Future<bool> Function(String nonce) onReward}) async {
    if (_showing) return RewardOutcome.busy;
    _showing = true;
    try {
      if (!isReady) {
        final loaded = await preload();
        if (!loaded || _ad == null) return RewardOutcome.notAvailable;
      }
      final ad = _ad!;
      _ad = null;
      _loadedAt = null;
      phase.value = RewardedPhase.showing;

      final nonce = _newNonce();
      final done = Completer<RewardOutcome>();
      Future<bool>? grant;
      var rewardCallbackSeen = false;

      ad.show(
        onUserEarnedReward: () {
          if (rewardCallbackSeen) return; // duplicate callback protection
          rewardCallbackSeen = true;
          grant = () async {
            try {
              return await onReward(nonce);
            } catch (_) {
              return false; // persisting failed – never report "earned"
            }
          }();
        },
        onDismissed: () async {
          if (!rewardCallbackSeen) await Future<void>.delayed(lateRewardGrace);
          final granted = grant == null ? false : await grant!;
          if (!done.isCompleted) {
            done.complete(granted ? RewardOutcome.earned : RewardOutcome.dismissedWithoutReward);
          }
        },
        onFailedToShow: (_) {
          if (!done.isCompleted) done.complete(RewardOutcome.failedToShow);
        },
      );
      // Safety net: if the SDK never reports dismissal, unlock the service.
      return await done.future.timeout(const Duration(minutes: 5), onTimeout: () async {
        final granted = grant == null ? false : await grant!;
        return granted ? RewardOutcome.earned : RewardOutcome.dismissedWithoutReward;
      });
    } finally {
      _showing = false;
      phase.value = RewardedPhase.idle;
    }
  }

  void dispose() {
    _ad?.dispose();
    _ad = null;
    phase.dispose();
  }
}
