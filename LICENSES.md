# Third-party licences – MediaConvert

The complete licence texts of every Dart/Flutter package are bundled
automatically and shown in the app: **Settings → Open-source licences**
(Flutter `LicenseRegistry`). This file summarises the components that carry
obligations for the publisher.

## FFmpeg / FFmpegKit – LGPL-3.0 (most important)

* Package: `ffmpeg_kit_flutter_new_full` 3.0.0 (maintained fork of the
  discontinued FFmpegKit), Android artifact `com.antonkarpenko:ffmpeg-kit-full:2.3.0`,
  **FFmpeg 8.1.3**. Source: https://github.com/sk3llo/ffmpeg_kit_flutter and
  https://ffmpeg.org/download.html
* We deliberately use the **"full" (LGPL) variant**: it excludes the GPL codecs
  (x264, x265, xvidcore, vid.stab). The default `ffmpeg_kit_flutter_new` package
  includes them and would make the whole app GPL.
* External libraries in this variant (per the package README): chromaprint,
  dav1d, fontconfig, freetype, fribidi, gmp, gnutls, kvazaar, lame, libaom,
  libass, libiconv, libilbc, libtheora, libvorbis, libvpx, libwebp, libxml2,
  opencore-amr, openh264, openssl, opus, shine, snappy, soxr, speex, srt,
  tesseract, twolame, vo-amrwbenc, zimg; Android system: zlib, MediaCodec.
  Their licences are LGPL/BSD/MIT/Apache-2.0/ISC-style and LGPL-compatible.
* Obligations you must keep when publishing:
  1. Keep the FFmpeg libraries **dynamically linked** (`libav*.so` in the APK –
     already the case) so users can replace them.
  2. Provide the LGPL licence text (in-app licences page includes the package
     LICENSE) and an offer/link to the corresponding source code (links above;
     archive the exact source versions you ship).
  3. Do not forbid reverse engineering for debugging modifications of the
     LGPL libraries in your terms (our Terms do not).
* **Patents are not covered by the LGPL.** H.264 (openh264, MediaCodec), HEVC
  (kvazaar, MediaCodec) and AMR (opencore-amr, vo-amrwbenc) are patent-encumbered
  formats in some countries. Cisco's OpenH264 royalty coverage applies only to
  Cisco-distributed binaries, not to OpenH264 compiled into FFmpegKit. Obtain
  legal advice before commercial distribution; the encoder list in
  `lib/core/media/conversion_engine.dart` (`VideoCodec`) lets you drop a codec
  (e.g. prefer the device's own `*_mediacodec` encoders or VP9/WebM).

## Google Mobile Ads SDK / UMP

`google_mobile_ads` plugin – Apache-2.0. The native SDKs are governed by the
Google Mobile Ads SDK terms and AdMob policies
(https://developers.google.com/admob/terms).

## Dart / Flutter packages used directly

| Package | Licence |
|---|---|
| Flutter SDK, `material_ui`, `go_router`, `path_provider`, `video_player`, `connectivity_plus`, `intl` | BSD-3-Clause |
| `flutter_riverpod` | MIT |
| `dio` | MIT |
| `sqflite` (+ `sqflite_common`, `sqflite_common_ffi` for tests) | BSD-2-Clause |
| `file_picker` | MIT |
| `just_audio` | MIT |
| `google_mobile_ads` | Apache-2.0 |
| `ffmpeg_kit_flutter_new_full` | LGPL-3.0 |

Transitive dependencies are listed with their full texts in the in-app
licences page; regenerate the list after upgrading packages
(`flutter pub deps`).

## App assets

The logo, launcher icon and illustrations are original works drawn in code
(`lib/core/widgets/brand_logo.dart`) / generated for this project. Platform
icons are generic Material icons – no third-party trademarks or logos are
bundled. Platform names (YouTube, Instagram, Facebook, TikTok, X) are used only
descriptively to identify link types; the app is not affiliated with them.
