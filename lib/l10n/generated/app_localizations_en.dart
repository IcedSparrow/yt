// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'MediaConvert';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get delete => 'Delete';

  @override
  String get rename => 'Rename';

  @override
  String get share => 'Share';

  @override
  String get save => 'Save';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get open => 'Open';

  @override
  String get notNow => 'Not now';

  @override
  String get loading => 'Loading…';

  @override
  String get unknownValue => 'Unknown';

  @override
  String get navHome => 'Home';

  @override
  String get navDownloads => 'Downloads';

  @override
  String get navConvert => 'Convert';

  @override
  String get navLibrary => 'Library';

  @override
  String get navSettings => 'Settings';

  @override
  String get splashTagline => 'Download & convert. Locally.';

  @override
  String get splashPreparing => 'Preparing your workspace…';

  @override
  String get onb1Title => 'All your sources in one place';

  @override
  String get onb1Body =>
      'Paste or share a link from YouTube, Instagram, Facebook, TikTok, X or any direct media URL – MediaConvert recognises the platform automatically.';

  @override
  String get onb2Title => 'Download & convert';

  @override
  String get onb2Body =>
      'Save permitted files and convert audio and video to MP3, M4A, FLAC, MP4, WEBM and more – with trimming, compression and resolution control.';

  @override
  String get onb3Title => 'Private by design';

  @override
  String get onb3Body =>
      'Conversion happens entirely on your phone. Files are never uploaded to any server and no account is needed.';

  @override
  String get onb4Title => 'Free, with optional rewards';

  @override
  String get onb4Body =>
      'You get a free download every day. Need more? Watch an optional ad to earn an extra credit. Converting your own files is always free.';

  @override
  String get onbStart => 'Get started';

  @override
  String get homeHeadline => 'Download &\nconvert media';

  @override
  String get homeSubtitle => 'Paste a link or share it to MediaConvert.';

  @override
  String get homePasteHint => 'Paste a link…';

  @override
  String get homePaste => 'Paste';

  @override
  String get homeAnalyze => 'Analyze link';

  @override
  String homeDetected(String platform) {
    return 'Detected: $platform';
  }

  @override
  String get homeSupportedPlatforms => 'Supported sources';

  @override
  String get homeLocalConvertTitle => 'Convert local files';

  @override
  String get homeLocalConvertBody => 'Offline, free, no ads needed';

  @override
  String get homeRecent => 'Recent files';

  @override
  String get homeRecentEmpty =>
      'Your downloaded and converted files will appear here.';

  @override
  String homeFreeLimitInfo(int remaining, int perDay) {
    return '$remaining of $perDay free downloads left today';
  }

  @override
  String get homeGetCredit => 'Get credit';

  @override
  String creditsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count credits',
      one: '1 credit',
      zero: 'No credits',
    );
    return '$_temp0';
  }

  @override
  String get seeAll => 'See all';

  @override
  String get platformYoutube => 'YouTube';

  @override
  String get platformInstagram => 'Instagram';

  @override
  String get platformFacebook => 'Facebook';

  @override
  String get platformTiktok => 'TikTok';

  @override
  String get platformTwitter => 'X / Twitter';

  @override
  String get platformDirect => 'Direct link';

  @override
  String get platformLocal => 'Local file';

  @override
  String get contentVideo => 'Video';

  @override
  String get contentShort => 'Short';

  @override
  String get contentReel => 'Reel';

  @override
  String get contentPost => 'Post';

  @override
  String get contentPhoto => 'Photo';

  @override
  String get contentCarousel => 'Carousel';

  @override
  String get contentStory => 'Story';

  @override
  String get contentTweet => 'Post';

  @override
  String get contentFile => 'File';

  @override
  String get previewTitle => 'Media preview';

  @override
  String get previewAnalyzing => 'Analyzing link…';

  @override
  String get previewAuthor => 'Author';

  @override
  String get previewDuration => 'Duration';

  @override
  String get previewSize => 'Size';

  @override
  String previewEstimatedSize(String size) {
    return 'Estimated size: $size';
  }

  @override
  String get previewType => 'Type';

  @override
  String get previewTypeVideo => 'Video';

  @override
  String get previewTypeAudio => 'Audio';

  @override
  String get previewFormat => 'Format';

  @override
  String get previewQuality => 'Quality';

  @override
  String get previewFileName => 'File name';

  @override
  String previewOriginal(String ext) {
    return 'Original ($ext)';
  }

  @override
  String get previewCostFree => 'Uses your free download for today';

  @override
  String previewCost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count credits',
      one: '1 credit',
    );
    return 'Costs $_temp0';
  }

  @override
  String get previewNoCredits =>
      'No credits left. Watch an optional ad to unlock one more download.';

  @override
  String get previewDownload => 'Download';

  @override
  String get previewUnlock => 'Unlock with ad';

  @override
  String get previewRightsConfirm =>
      'I own this file or have permission to download it.';

  @override
  String get previewRestrictedTitle => 'Download not available';

  @override
  String restrictedTerms(String platform) {
    return '$platform does not allow downloads by third-party apps. MediaConvert respects these rules and does not bypass them.';
  }

  @override
  String get restrictedPrivate =>
      'This content is private, requires login or is not publicly available.';

  @override
  String get restrictedRemoved =>
      'This content was removed or is no longer available.';

  @override
  String get restrictedUnsupportedContent =>
      'This link does not point directly to a media file (e.g. it is a web page).';

  @override
  String get previewOpenInApp => 'Open original';

  @override
  String get previewImportFile => 'Import downloaded file';

  @override
  String get hintYoutube =>
      'Creators can download their own videos in YouTube Studio. Import that file to convert it.';

  @override
  String get hintInstagram =>
      'Some public Reels can be saved with Instagram\'s own Download option. Import the saved file to convert it.';

  @override
  String get hintFacebook =>
      'You can download your own videos with Facebook\'s “Download video” option and import the file here.';

  @override
  String get hintTiktok =>
      'Use “Save video” in TikTok (when the creator allows it). The file keeps TikTok\'s watermark – then import it here.';

  @override
  String get hintTwitter =>
      'You can get your own media from X\'s “Download an archive of your data” and import it here.';

  @override
  String get qualitySource => 'Source quality';

  @override
  String get qualityLossless => 'Lossless';

  @override
  String get qualityOriginal => 'Original';

  @override
  String qualityKbps(int kbps) {
    return '$kbps kbps';
  }

  @override
  String qualityHeight(int height) {
    return '${height}p';
  }

  @override
  String get upsampleWarning =>
      'Higher bitrate than the source does not improve quality – it only makes the file bigger.';

  @override
  String get previewQueued => 'Added to downloads';

  @override
  String get previewWaitingForCredit =>
      'Saved in Downloads – unlock it when you have a credit.';

  @override
  String get previewImageNoConversion =>
      'Images are saved in their original format.';

  @override
  String get previewNoConversionEngine =>
      'Conversion is not available on this device.';

  @override
  String get rewardDialogTitle => 'Unlock an extra download';

  @override
  String get rewardDialogBody =>
      'Watch an ad to receive 1 extra download credit.';

  @override
  String get rewardDialogWatch => 'Watch ad';

  @override
  String get rewardEarned => 'Credit added. Thank you!';

  @override
  String get rewardDismissed =>
      'The ad was closed before the end – no credit was added.';

  @override
  String get rewardNotAvailable =>
      'No ad is available right now. Please try again later.';

  @override
  String get rewardFailedToShow =>
      'The ad could not be shown. Please try again later.';

  @override
  String get rewardBusy => 'An ad is already being shown.';

  @override
  String get rewardAdsDisabled => 'Ads are not available in this version.';

  @override
  String get rewardConsentRequired =>
      'Ads cannot be shown with your current privacy choices. You can change them in Settings.';

  @override
  String get rewardMaxReached =>
      'You already have the maximum number of credits.';

  @override
  String get downloadsTitle => 'Downloads';

  @override
  String get sectionActive => 'Active';

  @override
  String get sectionQueue => 'Queue';

  @override
  String get sectionCompleted => 'Completed';

  @override
  String get sectionFailed => 'Failed & cancelled';

  @override
  String get downloadsEmpty =>
      'No downloads yet. Analyze a link on the Home screen.';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusWaitingForReward => 'Waiting for credit';

  @override
  String get statusQueued => 'Queued';

  @override
  String get statusDownloading => 'Downloading';

  @override
  String get statusConverting => 'Converting';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get actionPause => 'Pause';

  @override
  String get actionResume => 'Resume';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionRemove => 'Remove';

  @override
  String get actionUnlock => 'Unlock';

  @override
  String get clearFinished => 'Clear finished';

  @override
  String speedEta(String speed, String eta) {
    return '$speed • $eta left';
  }

  @override
  String bytesOf(String done, String total) {
    return '$done of $total';
  }

  @override
  String convertingPercent(int percent) {
    return 'Converting… $percent%';
  }

  @override
  String get savingFile => 'Saving…';

  @override
  String get waitingNetwork => 'Waiting for network';

  @override
  String get errUnsupportedUrl => 'This link is not supported.';

  @override
  String get errInvalidUrl => 'This is not a valid link.';

  @override
  String get errInsecureUrl => 'Only secure (https) links are allowed.';

  @override
  String get errUnsafeRedirect => 'The link redirects to an unsafe address.';

  @override
  String get errTooManyRedirects => 'Too many redirects.';

  @override
  String get errNotPermitted => 'Downloading this content is not permitted.';

  @override
  String get errContentUnavailable =>
      'The content is unavailable or was removed.';

  @override
  String get errNetworkLost => 'The connection was lost.';

  @override
  String get errNoConnection => 'No internet connection.';

  @override
  String get errWifiRequired => 'Waiting for Wi-Fi (Wi-Fi only is enabled).';

  @override
  String get errTimeout => 'The server did not respond in time.';

  @override
  String get errHttpError => 'The server returned an error.';

  @override
  String get errFileTooLarge => 'The file is too large.';

  @override
  String get errInsufficientStorage => 'Not enough free space on the device.';

  @override
  String get errConversionFailed => 'Conversion failed.';

  @override
  String get errUnsupportedFormat =>
      'This format or codec is not supported for this file.';

  @override
  String get errStorageWriteFailed => 'The file could not be saved.';

  @override
  String get errCancelled => 'Cancelled.';

  @override
  String get errNoCredits => 'No download credits left.';

  @override
  String get errAdNotAvailable => 'No ad available.';

  @override
  String get errUnknown => 'Something went wrong.';

  @override
  String get converterTitle => 'Local converter';

  @override
  String get converterSubtitle => 'Works offline. No ads, no credits.';

  @override
  String get converterPick => 'Choose files';

  @override
  String get converterAddMore => 'Add files';

  @override
  String get converterEmpty =>
      'Choose audio or video files from your phone to convert, compress, trim or extract audio.';

  @override
  String get converterOutput => 'Output';

  @override
  String get converterResolution => 'Resolution';

  @override
  String get converterCodec => 'Video codec';

  @override
  String get converterCompression => 'Compression';

  @override
  String get compressionHigh => 'High quality';

  @override
  String get compressionBalanced => 'Balanced';

  @override
  String get compressionSmall => 'Smallest file';

  @override
  String get converterTrim => 'Trim';

  @override
  String get trimStart => 'Start';

  @override
  String get trimEnd => 'End';

  @override
  String get trimHint => 'mm:ss';

  @override
  String get invalidTime => 'Invalid time range';

  @override
  String get converterMetadata => 'Metadata';

  @override
  String get metaTitle => 'Title';

  @override
  String get metaArtist => 'Artist';

  @override
  String get metaAlbum => 'Album';

  @override
  String converterStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Convert $count files',
      one: 'Convert file',
    );
    return '$_temp0';
  }

  @override
  String converterQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conversions started',
      one: 'Conversion started',
    );
    return '$_temp0';
  }

  @override
  String get converterEngineUnavailable =>
      'The conversion engine is not available on this platform.';

  @override
  String get converterNoAudio => 'This file has no audio track.';

  @override
  String get converterAnalyzing => 'Reading file…';

  @override
  String get converterBatchNote =>
      'The same settings will be applied to all files.';

  @override
  String get kindAudio => 'Audio';

  @override
  String get kindVideo => 'Video';

  @override
  String get kindImage => 'Image';

  @override
  String get kindOther => 'Other';

  @override
  String get libraryTitle => 'Library';

  @override
  String get librarySearch => 'Search files';

  @override
  String get libraryEmpty => 'No files yet.';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortOldest => 'Oldest';

  @override
  String get sortName => 'Name';

  @override
  String get sortSize => 'Size';

  @override
  String get filterAll => 'All';

  @override
  String get filterPlatform => 'Source';

  @override
  String get filterFormat => 'Format';

  @override
  String get viewGrid => 'Grid view';

  @override
  String get viewList => 'List view';

  @override
  String librarySelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String libraryDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count files from the device?',
      one: 'Delete this file from the device?',
    );
    return '$_temp0';
  }

  @override
  String get libraryRenameTitle => 'Rename file';

  @override
  String get libraryInfo => 'File info';

  @override
  String get libraryRemoveFromList => 'Remove from list';

  @override
  String get infoName => 'Name';

  @override
  String get infoType => 'Type';

  @override
  String get infoSize => 'Size';

  @override
  String get infoDate => 'Date';

  @override
  String get infoSource => 'Source';

  @override
  String get infoDuration => 'Duration';

  @override
  String get infoLocation => 'Location';

  @override
  String get fileMissing => 'The file no longer exists on the device.';

  @override
  String get actionFailed => 'The action could not be completed.';

  @override
  String get convertThis => 'Convert';

  @override
  String get playerTitle => 'Player';

  @override
  String get playerError => 'This file cannot be played.';

  @override
  String get rewardsTitle => 'Rewards';

  @override
  String get rewardsAvailable => 'Downloads available';

  @override
  String get rewardsBonus => 'Bonus credits';

  @override
  String get rewardsFreeToday => 'Free today';

  @override
  String rewardsFreeTodayValue(int remaining, int perDay) {
    return '$remaining / $perDay';
  }

  @override
  String rewardsMax(int max) {
    return 'Maximum bonus credits: $max';
  }

  @override
  String get rewardsWatch => 'Watch an ad for +1 credit';

  @override
  String get rewardsAtMax => 'You have reached the credit limit.';

  @override
  String get rewardsEarnedHistory => 'Earned';

  @override
  String get rewardsUsedHistory => 'Used & refunded';

  @override
  String get rewardsHistoryEmpty => 'No history yet.';

  @override
  String get ledgerEarned => 'Credit earned (ad)';

  @override
  String get ledgerSpentFree => 'Free download used';

  @override
  String get ledgerSpentBonus => 'Credit used';

  @override
  String get ledgerRefunded => 'Credit returned (download failed or cancelled)';

  @override
  String get rewardsRulesTitle => 'How rewards work';

  @override
  String rewardsRules(int perDay, int perAd, int max, int perDownload) {
    return '• You get $perDay free download every day.\n• Watching an optional ad gives $perAd extra credit, up to $max credits.\n• One download costs $perDownload credit. If a download fails or is cancelled, the credit is returned.\n• Converting your own local files is always free.\n• You never have to click an ad or install anything.\n• Credits are free, have no monetary value, cannot be exchanged for money, transferred to other people or used outside the app.';
  }

  @override
  String get rewardsLocalNote =>
      'Credits are stored only on this device (there is no account or server). Uninstalling the app or clearing its data removes them.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System language';

  @override
  String get languagePolish => 'Polski';

  @override
  String get languageEnglish => 'English';

  @override
  String get sectionDefaults => 'Defaults';

  @override
  String get defaultType => 'Default type';

  @override
  String get defaultAudioFormat => 'Default audio format';

  @override
  String get defaultAudioQuality => 'Default audio quality';

  @override
  String get defaultVideoFormat => 'Default video format';

  @override
  String get defaultVideoQuality => 'Default video quality';

  @override
  String get sectionStorage => 'Storage';

  @override
  String get saveLocation => 'Save location';

  @override
  String get saveLocationDefault =>
      'Music / Movies / Pictures / Download → MediaConvert';

  @override
  String get chooseFolder => 'Choose folder';

  @override
  String get resetFolder => 'Use default folders';

  @override
  String get sectionNetwork => 'Downloads';

  @override
  String get wifiOnly => 'Download over Wi-Fi only';

  @override
  String get wifiOnlySub => 'Downloads wait until Wi-Fi is available.';

  @override
  String get concurrent => 'Simultaneous downloads';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsSub => 'Progress and completion notifications';

  @override
  String get cache => 'Cache';

  @override
  String cacheSize(String size) {
    return 'Temporary files: $size';
  }

  @override
  String get clearCache => 'Clear cache';

  @override
  String get cacheCleared => 'Cache cleared';

  @override
  String get sectionPrivacy => 'Privacy & legal';

  @override
  String get adPrivacy => 'Ad privacy settings';

  @override
  String get adPrivacySub => 'Change your consent for personalised ads';

  @override
  String get adPrivacyNotRequired =>
      'No privacy choices are required in your region.';

  @override
  String get terms => 'Terms of service';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get licenses => 'Open source licenses';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get adsTestMode => 'Test ads mode';

  @override
  String get adsMisconfigured =>
      'Ads are disabled: production ad unit IDs are not configured.';

  @override
  String notifActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'MediaConvert: $count tasks running',
      one: 'MediaConvert: 1 task running',
    );
    return '$_temp0';
  }

  @override
  String notifProgress(String title, int percent) {
    return '$title – $percent%';
  }

  @override
  String get notifCompleted => 'File saved';

  @override
  String get notifFailed => 'Task failed';
}
