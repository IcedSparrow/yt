/// Application-wide technical limits and identifiers.
///
/// Values that affect monetisation (credits, ads) live in
/// `lib/core/ads/ad_config.dart` instead, so they can be tuned from one file.
abstract final class AppConstants {
  static const String appName = 'MediaConvert';

  /// Method channel shared by all native (Kotlin) integrations.
  static const String nativeChannel = 'com.mediaconvert/native';

  /// Hard upper bound for a single downloaded file (4 GiB).
  static const int maxDownloadBytes = 4 * 1024 * 1024 * 1024;

  /// Extra free space kept untouched on the device (200 MiB).
  static const int freeSpaceSafetyMarginBytes = 200 * 1024 * 1024;

  /// Maximum number of HTTP redirects followed (each hop is validated).
  static const int maxRedirects = 5;

  /// Maximum number of parallel downloads that the user may select.
  static const int maxConcurrentDownloadsLimit = 3;

  /// Automatic retries for transient network failures before a task fails.
  static const int maxAutoRetries = 3;

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// UI progress updates are throttled to this interval.
  static const Duration progressThrottle = Duration(milliseconds: 250);

  /// Minimum time the animated splash stays visible.
  static const Duration minSplashDuration = Duration(milliseconds: 1100);

  /// Neutral User-Agent – no personal data is ever sent.
  static const String userAgent = 'MediaConvert/1.0 (Android; +local)';
}
