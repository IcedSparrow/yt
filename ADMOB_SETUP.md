# AdMob setup – MediaConvert

The app ships with **Google's official test ad units only**. Production IDs are
never invented in this repository; you create them in your AdMob account and
inject them at build time.

| Purpose | Test value (Google sample, safe to use) |
|---|---|
| Android App ID | `ca-app-pub-3940256099942544~3347511713` |
| Adaptive banner | `ca-app-pub-3940256099942544/9214589741` |
| Rewarded | `ca-app-pub-3940256099942544/5224354917` |

Source: https://developers.google.com/admob/android/test-ads

## 1. How the configuration works

There are two independent pieces:

1. **App ID** – lives in `AndroidManifest.xml` (`com.google.android.gms.ads.APPLICATION_ID`)
   and is injected by Gradle (`android/app/build.gradle.kts`, placeholder `${admobAppId}`).
   * debug builds always use the test App ID;
   * release builds read `admob.appId` from `android/key.properties`
     (or the `ADMOB_ANDROID_APP_ID` environment variable). If it is missing,
     malformed or Google's test ID, **the release build fails**. Only an explicit
     `-PallowTestAds` (or `ORG_GRADLE_PROJECT_allowTestAds=true`) allows a release
     build with the test App ID – for internal testing.
2. **Ad unit IDs + mode** – Dart side, `lib/core/ads/ad_config.dart`.
   * `ADS_MODE=test` → Google test units, always (default for debug/profile).
   * `ADS_MODE=production` → your units (default for release builds).
   * In production mode an empty, malformed or Google test unit ID **switches ads
     off completely** (fail-safe, logged at start). The app never silently shows
     test ads in production and never shows "fake" ads.
   * Users cannot edit IDs anywhere in the app.

Credit rules (1 ad = 1 credit, 1 download = 1 credit, 1 free download per day,
max 10 bonus credits) are constants at the top of `ad_config.dart`.

## 2. Create the app and ad units in AdMob

1. https://admob.google.com → Apps → Add app → Android. If the app is not yet on
   Google Play choose "No", later link it to the store listing.
2. Copy the **App ID** (`ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY`).
3. Ad units → Add ad unit:
   * **Banner** – name e.g. `mc_banner_adaptive`. (Adaptive size is chosen by the app.)
   * **Rewarded** – name e.g. `mc_rewarded_credit`. Reward settings: amount `1`,
     item `credit`. (The app grants exactly 1 credit per `onUserEarnedReward`;
     the AdMob value is informational.) Server-side verification is not used –
     the app has no backend.
4. Do **not** create interstitial or app-open units: the app intentionally uses
   only banners and voluntary rewarded ads.

## 3. Insert your IDs

`android/key.properties` (copy from `android/key.properties.example`, never commit it):

```properties
admob.appId=ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY
```

Ad unit IDs – either pass them at build time (recommended, nothing in git):

```bash
flutter build appbundle --release \
  --dart-define=ADS_MODE=production \
  --dart-define=ADMOB_ANDROID_BANNER_ID=ca-app-pub-XXXXXXXXXXXXXXXX/1111111111 \
  --dart-define=ADMOB_ANDROID_REWARDED_ID=ca-app-pub-XXXXXXXXXXXXXXXX/2222222222
```

or write them into the `_prodAndroidBannerId` / `_prodAndroidRewardedId`
constants in `lib/core/ads/ad_config.dart` (dart-defines take precedence).

## 4. Privacy & messaging (UMP / GDPR)

1. AdMob → Privacy & messaging → **European regulations**: create a GDPR message
   for the app (choose your consent purposes and ad partners, add the privacy
   policy URL). Publish it.
2. Optionally create **US state regulations** messages.
3. The app already:
   * calls `requestConsentInfoUpdate` on every start,
   * shows the form with `loadAndShowConsentFormIfRequired`,
   * requests ads only when `canRequestAds()` is true,
   * shows "Settings → Ad privacy" which opens the privacy options form when
     UMP reports it is required.
4. Test the EEA flow on a device:

```bash
flutter run --dart-define=ADS_MODE=test --dart-define=UMP_DEBUG_EEA=true \
  --dart-define=UMP_TEST_DEVICE_IDS=<hashed id printed in logcat by the UMP SDK>
```

`UMP_DEBUG_EEA` is ignored outside test mode.

## 5. app-ads.txt

Publish `app-ads.txt` on the developer website entered in your Play Console
listing (AdMob → Apps → app-ads.txt shows the exact line, of the form
`google.com, pub-XXXXXXXXXXXXXXXX, DIRECT, f08c47fec0942fa0`).

## 6. Google Play declarations

* **Ads**: "Yes, my app contains ads".
* **Advertising ID**: the Google Mobile Ads SDK adds the
  `com.google.android.gms.permission.AD_ID` permission (and Android Privacy
  Sandbox permissions); declare use for "Advertising or marketing".
* **Data safety** (from the SDK, see Google's guidance
  https://developers.google.com/admob/android/privacy/play-data-disclosure):
  device or other IDs, approximate location (from IP), app interactions,
  diagnostics – collected and shared with Google for advertising/analytics/
  fraud prevention, encrypted in transit. The app itself sends no other data
  to the publisher.
* **Target audience**: not designed for children (the ad configuration is not
  child-directed). If you ever target children you must change the ad
  request configuration and comply with the Families policy.

## 7. Testing rules

* Never click your own production ads. Use test ads (`ADS_MODE=test`) or add
  your device as a test device in AdMob → Settings → Test devices.
* Automated tests (`flutter test`) use scripted fakes – no ad requests at all.
  The on-device integration test asserts that only Google test units are used.

## 8. Rewarded ad policy compliance (implemented)

* The rewarded ad is shown only after the user taps "Watch ad" in the dialog
  "Unlock an extra download" – never automatically.
* The credit is granted only in `onUserEarnedReward`; closing the ad early
  grants nothing; double callbacks are ignored (per-impression nonce +
  UNIQUE constraint in SQLite); concurrent shows are blocked.
* If no ad is available the user gets a message; nothing is simulated.
* Banners are anchored adaptive, never overlap content or the bottom navigation,
  are hidden while the keyboard is open or the ad did not load, and are not
  placed next to download buttons. No custom refresh (AdMob console controls it).
