import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/ads/ad_config.dart';
import 'package:mediaconvert/core/ads/ad_state.dart';
import 'package:mediaconvert/core/ads/consent_service.dart';

import '../helpers/fake_ads.dart';

AdConfig cfg({bool eea = false}) => AdConfig(
      mode: AdsMode.test,
      adsEnabled: true,
      androidBannerId: '',
      androidRewardedId: '',
      iosBannerId: '',
      iosRewardedId: '',
      consentDebugGeographyEea: eea,
    );

void main() {
  test('updates consent info on start, then shows the form if required', () async {
    final b = FakeConsent()..can = true;
    final r = await ConsentService(b, cfg(eea: true)).gather();
    expect(b.updates, 1);
    expect(b.forms, 1);
    expect(b.lastDebugEea, isTrue);
    expect(r.canRequestAds, isTrue);
  });

  test('ads are not requested when consent was not given', () async {
    final b = FakeConsent()..can = false;
    final r = await ConsentService(b, cfg()).gather();
    expect(r.canRequestAds, isFalse);
    expect(r.phase, ConsentPhase.required);
  });

  test('EEA user with consent: privacy options entry point is required', () async {
    final b = FakeConsent()
      ..can = true
      ..optionsRequired = true;
    final r = await ConsentService(b, cfg()).gather();
    expect(r.privacyOptionsRequired, isTrue);
    expect(r.phase, ConsentPhase.obtained);
  });

  test('update error is reported but a previous consent still allows ads', () async {
    final b = FakeConsent()
      ..throwOnUpdate = true
      ..can = true;
    final r = await ConsentService(b, cfg()).gather();
    expect(r.error, 'offline');
    expect(r.canRequestAds, isTrue);
  });

  test('update error without consent -> error phase, no ads', () async {
    final b = FakeConsent()..throwOnUpdate = true;
    final r = await ConsentService(b, cfg()).gather();
    expect(r.phase, ConsentPhase.error);
    expect(r.canRequestAds, isFalse);
  });

  test('concurrent gather() calls share one flow (single form)', () async {
    final b = FakeConsent()..can = true;
    final s = ConsentService(b, cfg());
    await Future.wait([s.gather(), s.gather(), s.gather()]);
    expect(b.updates, 1);
    expect(b.forms, 1);
  });
}
