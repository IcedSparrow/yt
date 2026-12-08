import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/ads/ad_state.dart';
import 'package:mediaconvert/core/ads/rewarded_ad_service.dart';

import '../helpers/fake_ads.dart';

void main() {
  RewardedAdService service(FakeBackend b) => RewardedAdService(
        backend: b,
        adUnitId: 'test',
        lateRewardGrace: const Duration(milliseconds: 20),
      );

  test('reward is granted only after onUserEarnedReward', () async {
    final s = service(FakeBackend(() => FakeAd((reward, dismiss, _) {
          reward();
          dismiss();
        })));
    final nonces = <String>[];
    final outcome = await s.show(onReward: (n) async {
      nonces.add(n);
      return true;
    });
    expect(outcome, RewardOutcome.earned);
    expect(nonces, hasLength(1));
  });

  test('closing the ad early grants nothing', () async {
    final s = service(FakeBackend(() => FakeAd((_, dismiss, _) => dismiss())));
    var called = false;
    final outcome = await s.show(onReward: (_) async => called = true);
    expect(outcome, RewardOutcome.dismissedWithoutReward);
    expect(called, isFalse);
  });

  test('duplicate reward callbacks grant once', () async {
    final s = service(FakeBackend(() => FakeAd((reward, dismiss, _) {
          reward();
          reward();
          reward();
          dismiss();
        })));
    var count = 0;
    await s.show(onReward: (_) async {
      count++;
      return true;
    });
    expect(count, 1);
  });

  test('reward delivered just after dismissal is still honoured', () async {
    final s = service(FakeBackend(() => FakeAd((reward, dismiss, _) {
          dismiss();
          Timer(const Duration(milliseconds: 5), reward);
        })));
    final outcome = await s.show(onReward: (_) async => true);
    expect(outcome, RewardOutcome.earned);
  });

  test('no ad available -> notAvailable, never a simulated reward', () async {
    final s = service(FakeBackend(() => null));
    var called = false;
    final outcome = await s.show(onReward: (_) async => called = true);
    expect(outcome, RewardOutcome.notAvailable);
    expect(called, isFalse);
  });

  test('failed to show -> failedToShow, no reward', () async {
    final s = service(FakeBackend(() => FakeAd((_, _, fail) => fail('internal'))));
    var called = false;
    expect(await s.show(onReward: (_) async => called = true), RewardOutcome.failedToShow);
    expect(called, isFalse);
  });

  test('a second show while one is running is rejected (no concurrent ads)', () async {
    late void Function() dismissLater;
    final s = service(FakeBackend(() => FakeAd((_, dismiss, _) => dismissLater = dismiss)));
    final first = s.show(onReward: (_) async => true);
    await Future<void>.delayed(Duration.zero);
    expect(s.isShowing, isTrue);
    expect(await s.show(onReward: (_) async => true), RewardOutcome.busy);
    dismissLater();
    expect(await first, RewardOutcome.dismissedWithoutReward);
  });

  test('each impression uses a fresh nonce and an ad is shown only once', () async {
    final ads = <FakeAd>[];
    final s = service(FakeBackend(() {
      final ad = FakeAd((reward, dismiss, _) {
        reward();
        dismiss();
      });
      ads.add(ad);
      return ad;
    }));
    final nonces = <String>{};
    await s.show(onReward: (n) async => nonces.add(n));
    await s.show(onReward: (n) async => nonces.add(n));
    expect(nonces, hasLength(2));
    expect(ads.every((a) => a.shows == 1), isTrue);
  });

  test('persisting the reward fails -> outcome is not "earned"', () async {
    final s = service(FakeBackend(() => FakeAd((reward, dismiss, _) {
          reward();
          dismiss();
        })));
    expect(await s.show(onReward: (_) async => throw Exception('db')), RewardOutcome.dismissedWithoutReward);
  });

  test('expired preloaded ad is reloaded before showing', () async {
    var now = DateTime(2026);
    final backend = FakeBackend(() => FakeAd((reward, dismiss, _) {
          reward();
          dismiss();
        }));
    final s = RewardedAdService(
        backend: backend, adUnitId: 'x', clock: () => now, lateRewardGrace: Duration.zero);
    await s.preload();
    now = now.add(const Duration(hours: 2));
    expect(s.isReady, isFalse);
    await s.show(onReward: (_) async => true);
    expect(backend.loads, 2);
  });
}
