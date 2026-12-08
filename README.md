# MediaConvert – All-in-One Media Downloader & Converter

Flutter (Dart) + Kotlin app for Android: download media from **direct links**,
import files from the device, and **convert audio/video locally** with FFmpeg.
Funded by Google AdMob (adaptive banners + optional rewarded ads that unlock
extra download credits). No backend, no login, no subscriptions, no paid APIs.

> The repository root also contains the pre-existing `index.html` (unrelated
> static page). The Flutter web shell lives in `web/index.html`.

## What the app does – and deliberately does not do

| Source | Detection | Metadata | Download | Alternative offered |
|---|---|---|---|---|
| Direct media links (`https://…/file.mp4`, `.mp3`, `.webm`, images …) | ✅ | ✅ HEAD/Range + ffprobe | ✅ streamed, resumable | – |
| Files on the device (file picker / Android share sheet) | ✅ | ✅ ffprobe | – (import) | – |
| YouTube (videos, Shorts, youtu.be) | ✅ | ✅ official oEmbed (title, channel, thumbnail); duration only with optional official Data API key | ❌ | Open in YouTube · import an officially downloaded file (e.g. YouTube Studio) |
| TikTok (incl. vm./vt. short links) | ✅ | ✅ official oEmbed | ❌ | Open · import a video saved with TikTok's own "Save video" |
| X / Twitter | ✅ | ✅ official oEmbed (publish.twitter.com) | ❌ | Open · import from your X data archive |
| Instagram (posts, reels) | ✅ | ❌ (Meta oEmbed requires an app token) | ❌ | Open · import a file saved with Instagram's download option |
| Facebook (watch, reels, fb.watch) | ✅ | ❌ (same) | ❌ | Open · import a file saved with "Download video" |

Why: the terms of YouTube, Instagram, Facebook, TikTok and X do not permit
third-party apps to download their content, Google Play rejects apps that
download from YouTube, and the specification forbids bypassing DRM, access
restrictions or authentication and forbids "fictional" platform support. The
adapters therefore recognise links, show what is officially public, explain the
limitation and offer the official route + local conversion. No scraping, no
private APIs, no hidden third-party converter servers.

### Features

* Analyse link → preview (title, author, thumbnail, size, duration, available
  formats/qualities that really exist for the source).
* Download queue: real progress, speed, ETA, pause/resume (HTTP Range), cancel,
  automatic retry with back-off on network loss / 5xx, manual retry, parallel
  limit (1–3), Wi-Fi-only mode, free-space check, 4 GiB size limit, validated
  redirects (max 5, no https→http, no private network targets), survives app
  restarts, foreground service + notifications.
* Local converter (free, no credits): MP3 / M4A / AAC / OGG / FLAC / WAV,
  64–320 kbps or lossless, extract audio from video, MP4 / WEBM / MKV / MOV,
  360p–2160p (never above the source), compression levels, codec choice
  (H.264 / HEVC / VP9 / VP8 / MPEG-4, only those the engine has), trim,
  rename, title/artist/album metadata, size estimate, warning that a higher
  bitrate than the source does not improve quality, real progress from FFmpeg.
* Library: list/grid, thumbnails, playback (video/audio/image), search, sort,
  filters (type, source), rename, share, delete, info, multi-select.
* Rewards: balance, free download of the day, max 10 bonus credits, watch-ad
  flow with the exact consent dialog, credit history, rules.
* Settings: theme (dark/light/system), Polish/English, defaults, save folder
  (SAF), Wi-Fi only, concurrency, notifications, cache, ad privacy (UMP),
  terms, privacy policy, open-source licences, version.
* Material 3 dark/light themes, glass cards, gradients, animated splash,
  onboarding (4 pages + skip), animated bottom navigation preserving state,
  haptics, skeleton loaders, custom logo drawn in code.

## Credits & ads

Configured in one place: `lib/core/ads/ad_config.dart`.

* 1 free download per day · 1 download = 1 credit · 1 rewarded ad = 1 credit ·
  max 10 bonus credits · local conversion is free.
* A credit is **reserved in the same SQLite transaction** that creates the
  task, **consumed** only after the file is saved, **refunded** on failure or
  cancellation (idempotent – never twice). Pending reservations survive restarts.
* Rewards are granted only from `onUserEarnedReward`, with a per-impression
  nonce stored under a `UNIQUE` constraint (double-callback safe); closing an ad
  early grants nothing; only one ad can be shown at a time; ads expire after
  55 min; no ad → clear message, never a simulated reward.
* **Limitation (by design, no backend):** credits live in the local database.
  A user with root access can edit it. The system protects against double
  grants, lost credits and races – not against a determined attacker. Credits
  have no monetary value (see Terms).

See [ADMOB_SETUP.md](ADMOB_SETUP.md) for IDs, UMP/GDPR, app-ads.txt and Play declarations.

## Architecture

Feature-first clean architecture, Riverpod 3 for DI/state, go_router.

```
lib/
  app/            app widget, router (StatefulShellRoute), theme, bootstrap
  core/
    ads/          AdConfig, AdManager, AdService(+Android/Web/Disabled), ConsentService (UMP),
                  RewardedAdService, BannerAdService, DownloadCreditService, RewardRepository, AdState
    database/     AppDatabase (sqflite, migrations), key-value store
    media/        MediaEngine (Android=FFmpegKit, Web=stub), ConversionEngine/Planner,
                  MediaSourceAdapter + AdapterRegistry
    networking/   SafeHttpClient (validated redirects), ConnectivityService
    platform/     PlatformBridge ↔ Kotlin (MethodChannel)
    security/     UrlValidator (https only, SSRF guard), FileNameSanitizer
    storage/      StorageService (work dirs, MediaStore/SAF publish, cache)
    utils/ widgets/ errors/ constants/
  features/       splash, onboarding, home, media_preview, downloads (DownloadManager),
                  converter, library, player, rewards, settings, legal
  platforms/      youtube, instagram, facebook, tiktok, twitter, direct_media, local_files, common
  shared/         models (MediaMetadata, MediaFormat, MediaQuality, MediaSource, DownloadTask,
                  DownloadProgress, DownloadResult, DownloadError, DownloadPermission…),
                  repositories, providers
  l10n/           app_en.arb, app_pl.arb (+ generated)
android/app/src/main/kotlin/com/mediaconvert/app/
  MainActivity.kt  NativeBridge.kt (MediaStore, SAF, thumbnails, share, permissions)
  ForegroundWorkService.kt (dataSync + mediaProcessing)  NotificationHelper.kt
```

Every adapter implements `MediaSourceAdapter`: `canHandleUrl`, `validateUrl`,
`fetchMetadata`, `getAvailableFormats`, `getAvailableQualities`, `download`,
`cancel`, `getCapabilities`. The ads module is independent from UI and the
download engine (UI → `AdManager` → `AdService`).

**Future Web/iOS:** `WebMediaEngine` / `WebAdService` exist as explicit
"unavailable" implementations. `google_mobile_ads` has no web support (use
AdSense/Ad Manager for web separately); conversion on web would need
`ffmpeg.wasm` (large download, COOP/COEP headers) and downloads are limited by
CORS. iOS needs its own App ID, `Info.plist` keys and test IDs (already in
`AdConfig`).

## Android specifics

* `applicationId` `com.mediaconvert.app`, minSdk 24, target/compile SDK 36,
  Kotlin, AGP 9, Gradle 9.
* Scoped Storage: MediaStore (`Music|Movies|Pictures|Download/MediaConvert`,
  `IS_PENDING`) on Android 10+, SAF folder if the user picks one,
  `WRITE_EXTERNAL_STORAGE` only up to Android 9. No broad storage permission,
  no root.
* Share intents (`text/plain`, `video/*`, `audio/*`), foreground service types
  `dataSync|mediaProcessing` with Android 15 `onTimeout`, `POST_NOTIFICATIONS`
  asked when the first task starts.
* `allowBackup=false`, cleartext traffic disabled, R8 + resource shrinking,
  FFmpegKit keep rules.
* All `.so` files are 16 KB page aligned (checked with `zipalign -c -P 16` and
  `llvm-readelf`: LOAD alignment 0x4000/0x10000).

## Build

Requirements: Flutter 3.50+ (Dart 3.12+), Android SDK 36, JDK 17+.

```bash
flutter pub get
flutter run                                   # debug, test ads
flutter test                                  # unit + widget tests
flutter analyze
```

Release (Play Store):

```bash
# 1. android/key.properties  (see android/key.properties.example)
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 \
        -validity 10000 -alias upload
# 2. production AdMob IDs (see ADMOB_SETUP.md)
flutter build appbundle --release \
  --dart-define=ADS_MODE=production \
  --dart-define=ADMOB_ANDROID_BANNER_ID=ca-app-pub-…/… \
  --dart-define=ADMOB_ANDROID_REWARDED_ID=ca-app-pub-…/…
# → build/app/outputs/bundle/release/app-release.aab
flutter build apk --release --split-per-abi …   # side-loadable APKs
```

Internal test build with Google test ads (what was built here):

```bash
ORG_GRADLE_PROJECT_allowTestAds=true flutter build apk --release --split-per-abi --dart-define=ADS_MODE=test
ORG_GRADLE_PROJECT_allowTestAds=true flutter build appbundle --release --dart-define=ADS_MODE=test
```

Without a production App ID (and without `allowTestAds`) the release build
fails on purpose. Without `key.properties` the release is signed with the debug
key (only for local testing – Play rejects it).

Optional: `--dart-define=YOUTUBE_DATA_API_KEY=…` (free official key) adds
YouTube durations to the preview.

## Tests

`flutter test` – 141 tests:

* URL validation (https only, SSRF/private hosts, ports, redirects), file-name sanitising.
* Platform detection for all adapters, oEmbed metadata via fake HTTP, restricted
  platforms never download.
* Direct downloader against a local HTTP server: metadata, HEAD fallback,
  redirects/loops/private redirect, progress, Range resume, server ignoring
  Range, size limit, connection loss, cancel.
* Credits on real SQLite (FFI): reserve/consume/refund, idempotency, day rollover,
  caps, concurrent grants, duplicate nonce, rollback with the outer transaction,
  **persistence after reopening the database**.
* Rewarded ads with scripted SDK: earned, skipped, late reward, double callback,
  no fill, failed to show, busy, expiry, storage failure. AdManager: consent gate,
  max credits, disabled ads. UMP flow incl. errors and concurrent calls. AdConfig
  fail-safe rules.
* Download queue: credit consumption, waiting for reward → unlock, refund on
  failure, automatic retry, cancel → retry, pause → resume, concurrency limit,
  Wi-Fi only, restore after restart, orphan reservation, no space, not permitted.
* Conversion: planner arguments/estimates/no-upscale/upsampling warning, plus
  **real FFmpeg conversions** (host `ffmpeg`, encoders restricted to the LGPL
  build): all 6 audio + 4 video formats, extraction, trim, metadata, portrait,
  compression, cancel. Skipped automatically if `ffmpeg` is not installed.
* Widgets: exact PL reward dialog texts, "Not now", earned/skip outcomes, double
  tap; full app flow splash → onboarding → home, all tabs (phone viewport),
  unsafe link rejection.

`integration_test/app_test.dart` runs on a device/emulator
(`flutter test integration_test`): boot, FFmpegKit encoders, DB, test-ad IDs only.

## Verification status (honest)

Verified in the build environment (Linux container, **no Android device/emulator**):

* `flutter analyze` – no issues; `flutter test` – 141/141 passing (repeated runs).
* Debug APK and release APKs (`armeabi-v7a` 99.7 MB, `arm64-v8a` 66.3 MB,
  `x86_64` 76.8 MB) and release AAB (145.2 MB) build successfully; release
  build refuses a missing/test AdMob App ID; merged manifest, permissions, R8
  keep rules and 16 KB alignment checked.

**Not verified** (requires a real device, so do this before publishing):

* Running the APK: MediaStore/SAF saving, share intents, notifications,
  foreground service, thumbnails, playback, FFmpegKit on-device conversion
  speed, real AdMob test ads and the UMP form (EEA debug), Android 7–9 storage path.
* Run `flutter test integration_test` and a manual pass of all screens on
  Android 8, 10, 13, 14 and 15.

## Publishing checklist

1. Production AdMob App ID + ad units, GDPR message published, app-ads.txt.
2. `key.properties` with your upload key; enable Play App Signing.
3. Fill the `[UZUPEŁNIJ]/[FILL IN]` placeholders in `PRIVACY_POLICY.md` and
   `TERMS_OF_SERVICE.md`; host the privacy policy at a public URL for Play.
4. Play Console: Data safety (see ADMOB_SETUP.md), Ads = yes, Advertising ID
   declaration, content rating, target audience (not children), foreground
   service declarations (`dataSync`, `mediaProcessing` – user-initiated
   downloads/conversions; provide a short video), store listing that does not
   claim downloading from YouTube/Instagram/Facebook/TikTok/X.
5. Legal review: FFmpeg LGPL obligations and codec patents (see LICENSES.md).
6. Bump `version:` in `pubspec.yaml` for every upload.

Documents: [ADMOB_SETUP.md](ADMOB_SETUP.md) · [PRIVACY_POLICY.md](PRIVACY_POLICY.md) ·
[TERMS_OF_SERVICE.md](TERMS_OF_SERVICE.md) · [LICENSES.md](LICENSES.md)
