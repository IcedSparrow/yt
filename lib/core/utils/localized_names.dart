import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/models/download_models.dart';
import '../../shared/models/media_models.dart';
import '../ads/ad_state.dart';
import '../errors/app_failure.dart';

extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Maps domain enums to localized texts (no text is hardcoded in widgets).
extension LocalizedNames on AppLocalizations {
  String platformName(SourcePlatform p) => switch (p) {
        SourcePlatform.youtube => platformYoutube,
        SourcePlatform.instagram => platformInstagram,
        SourcePlatform.facebook => platformFacebook,
        SourcePlatform.tiktok => platformTiktok,
        SourcePlatform.twitter => platformTwitter,
        SourcePlatform.direct => platformDirect,
        SourcePlatform.local => platformLocal,
      };

  String contentTypeName(MediaContentType t) => switch (t) {
        MediaContentType.video => contentVideo,
        MediaContentType.short => contentShort,
        MediaContentType.reel => contentReel,
        MediaContentType.post => contentPost,
        MediaContentType.photo => contentPhoto,
        MediaContentType.carousel => contentCarousel,
        MediaContentType.story => contentStory,
        MediaContentType.tweet => contentTweet,
        MediaContentType.file => contentFile,
      };

  String kindName(MediaKind k) => switch (k) {
        MediaKind.audio => kindAudio,
        MediaKind.video => kindVideo,
        MediaKind.image => kindImage,
        MediaKind.unknown => kindOther,
      };

  String statusName(DownloadStatus s) => switch (s) {
        DownloadStatus.pending => statusPending,
        DownloadStatus.waitingForReward => statusWaitingForReward,
        DownloadStatus.queued => statusQueued,
        DownloadStatus.downloading => statusDownloading,
        DownloadStatus.converting => statusConverting,
        DownloadStatus.paused => statusPaused,
        DownloadStatus.completed => statusCompleted,
        DownloadStatus.failed => statusFailed,
        DownloadStatus.cancelled => statusCancelled,
      };

  String errorMessage(ErrorCode code) => switch (code) {
        ErrorCode.unsupportedUrl => errUnsupportedUrl,
        ErrorCode.invalidUrl => errInvalidUrl,
        ErrorCode.insecureUrl => errInsecureUrl,
        ErrorCode.unsafeRedirect => errUnsafeRedirect,
        ErrorCode.tooManyRedirects => errTooManyRedirects,
        ErrorCode.notPermitted => errNotPermitted,
        ErrorCode.contentUnavailable => errContentUnavailable,
        ErrorCode.networkLost => errNetworkLost,
        ErrorCode.noConnection => errNoConnection,
        ErrorCode.wifiRequired => errWifiRequired,
        ErrorCode.timeout => errTimeout,
        ErrorCode.httpError => errHttpError,
        ErrorCode.fileTooLarge => errFileTooLarge,
        ErrorCode.insufficientStorage => errInsufficientStorage,
        ErrorCode.conversionFailed => errConversionFailed,
        ErrorCode.unsupportedFormat => errUnsupportedFormat,
        ErrorCode.storageWriteFailed => errStorageWriteFailed,
        ErrorCode.cancelled => errCancelled,
        ErrorCode.noCredits => errNoCredits,
        ErrorCode.adNotAvailable => errAdNotAvailable,
        ErrorCode.unknown => errUnknown,
      };

  String failureMessage(Object error) =>
      error is AppFailure ? errorMessage(error.code) : errUnknown;

  String rewardOutcomeMessage(RewardOutcome o) => switch (o) {
        RewardOutcome.earned => rewardEarned,
        RewardOutcome.dismissedWithoutReward => rewardDismissed,
        RewardOutcome.notAvailable => rewardNotAvailable,
        RewardOutcome.failedToShow => rewardFailedToShow,
        RewardOutcome.busy => rewardBusy,
        RewardOutcome.adsDisabled => rewardAdsDisabled,
        RewardOutcome.consentRequired => rewardConsentRequired,
        RewardOutcome.maxCreditsReached => rewardMaxReached,
      };

  String officialHint(SourcePlatform p) => switch (p) {
        SourcePlatform.youtube => hintYoutube,
        SourcePlatform.instagram => hintInstagram,
        SourcePlatform.facebook => hintFacebook,
        SourcePlatform.tiktok => hintTiktok,
        SourcePlatform.twitter => hintTwitter,
        _ => '',
      };
}

IconData platformIcon(SourcePlatform p) => switch (p) {
      SourcePlatform.youtube => Icons.smart_display_rounded,
      SourcePlatform.instagram => Icons.camera_alt_rounded,
      SourcePlatform.facebook => Icons.groups_rounded,
      SourcePlatform.tiktok => Icons.music_note_rounded,
      SourcePlatform.twitter => Icons.alternate_email_rounded,
      SourcePlatform.direct => Icons.link_rounded,
      SourcePlatform.local => Icons.folder_rounded,
    };

/// Neutral accent colours per source (not the platforms' brand colours).
Color platformTint(SourcePlatform p) => switch (p) {
      SourcePlatform.youtube => const Color(0xFFF87171),
      SourcePlatform.instagram => const Color(0xFFF472B6),
      SourcePlatform.facebook => const Color(0xFF60A5FA),
      SourcePlatform.tiktok => const Color(0xFF2DD4BF),
      SourcePlatform.twitter => const Color(0xFFCBD5E1),
      SourcePlatform.direct => const Color(0xFFA78BFA),
      SourcePlatform.local => const Color(0xFFFBBF24),
    };

IconData kindIcon(MediaKind k) => switch (k) {
      MediaKind.audio => Icons.graphic_eq_rounded,
      MediaKind.video => Icons.movie_rounded,
      MediaKind.image => Icons.image_rounded,
      MediaKind.unknown => Icons.insert_drive_file_rounded,
    };
