import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pl'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'MediaConvert'**
  String get appName;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @unknownValue.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownValue;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get navDownloads;

  /// No description provided for @navConvert.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get navConvert;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Download & convert. Locally.'**
  String get splashTagline;

  /// No description provided for @splashPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your workspace…'**
  String get splashPreparing;

  /// No description provided for @onb1Title.
  ///
  /// In en, this message translates to:
  /// **'All your sources in one place'**
  String get onb1Title;

  /// No description provided for @onb1Body.
  ///
  /// In en, this message translates to:
  /// **'Paste or share a link from YouTube, Instagram, Facebook, TikTok, X or any direct media URL – MediaConvert recognises the platform automatically.'**
  String get onb1Body;

  /// No description provided for @onb2Title.
  ///
  /// In en, this message translates to:
  /// **'Download & convert'**
  String get onb2Title;

  /// No description provided for @onb2Body.
  ///
  /// In en, this message translates to:
  /// **'Save permitted files and convert audio and video to MP3, M4A, FLAC, MP4, WEBM and more – with trimming, compression and resolution control.'**
  String get onb2Body;

  /// No description provided for @onb3Title.
  ///
  /// In en, this message translates to:
  /// **'Private by design'**
  String get onb3Title;

  /// No description provided for @onb3Body.
  ///
  /// In en, this message translates to:
  /// **'Conversion happens entirely on your phone. Files are never uploaded to any server and no account is needed.'**
  String get onb3Body;

  /// No description provided for @onb4Title.
  ///
  /// In en, this message translates to:
  /// **'Free, with optional rewards'**
  String get onb4Title;

  /// No description provided for @onb4Body.
  ///
  /// In en, this message translates to:
  /// **'You get a free download every day. Need more? Watch an optional ad to earn an extra credit. Converting your own files is always free.'**
  String get onb4Body;

  /// No description provided for @onbStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onbStart;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Download &\nconvert media'**
  String get homeHeadline;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste a link or share it to MediaConvert.'**
  String get homeSubtitle;

  /// No description provided for @homePasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a link…'**
  String get homePasteHint;

  /// No description provided for @homePaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get homePaste;

  /// No description provided for @homeAnalyze.
  ///
  /// In en, this message translates to:
  /// **'Analyze link'**
  String get homeAnalyze;

  /// No description provided for @homeDetected.
  ///
  /// In en, this message translates to:
  /// **'Detected: {platform}'**
  String homeDetected(String platform);

  /// No description provided for @homeSupportedPlatforms.
  ///
  /// In en, this message translates to:
  /// **'Supported sources'**
  String get homeSupportedPlatforms;

  /// No description provided for @homeLocalConvertTitle.
  ///
  /// In en, this message translates to:
  /// **'Convert local files'**
  String get homeLocalConvertTitle;

  /// No description provided for @homeLocalConvertBody.
  ///
  /// In en, this message translates to:
  /// **'Offline, free, no ads needed'**
  String get homeLocalConvertBody;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent files'**
  String get homeRecent;

  /// No description provided for @homeRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your downloaded and converted files will appear here.'**
  String get homeRecentEmpty;

  /// No description provided for @homeFreeLimitInfo.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {perDay} free downloads left today'**
  String homeFreeLimitInfo(int remaining, int perDay);

  /// No description provided for @homeGetCredit.
  ///
  /// In en, this message translates to:
  /// **'Get credit'**
  String get homeGetCredit;

  /// No description provided for @creditsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No credits} =1{1 credit} other{{count} credits}}'**
  String creditsCount(int count);

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @platformYoutube.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get platformYoutube;

  /// No description provided for @platformInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get platformInstagram;

  /// No description provided for @platformFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get platformFacebook;

  /// No description provided for @platformTiktok.
  ///
  /// In en, this message translates to:
  /// **'TikTok'**
  String get platformTiktok;

  /// No description provided for @platformTwitter.
  ///
  /// In en, this message translates to:
  /// **'X / Twitter'**
  String get platformTwitter;

  /// No description provided for @platformDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct link'**
  String get platformDirect;

  /// No description provided for @platformLocal.
  ///
  /// In en, this message translates to:
  /// **'Local file'**
  String get platformLocal;

  /// No description provided for @contentVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get contentVideo;

  /// No description provided for @contentShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get contentShort;

  /// No description provided for @contentReel.
  ///
  /// In en, this message translates to:
  /// **'Reel'**
  String get contentReel;

  /// No description provided for @contentPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get contentPost;

  /// No description provided for @contentPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get contentPhoto;

  /// No description provided for @contentCarousel.
  ///
  /// In en, this message translates to:
  /// **'Carousel'**
  String get contentCarousel;

  /// No description provided for @contentStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get contentStory;

  /// No description provided for @contentTweet.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get contentTweet;

  /// No description provided for @contentFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get contentFile;

  /// No description provided for @previewTitle.
  ///
  /// In en, this message translates to:
  /// **'Media preview'**
  String get previewTitle;

  /// No description provided for @previewAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing link…'**
  String get previewAnalyzing;

  /// No description provided for @previewAuthor.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get previewAuthor;

  /// No description provided for @previewDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get previewDuration;

  /// No description provided for @previewSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get previewSize;

  /// No description provided for @previewEstimatedSize.
  ///
  /// In en, this message translates to:
  /// **'Estimated size: {size}'**
  String previewEstimatedSize(String size);

  /// No description provided for @previewType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get previewType;

  /// No description provided for @previewTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get previewTypeVideo;

  /// No description provided for @previewTypeAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get previewTypeAudio;

  /// No description provided for @previewFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get previewFormat;

  /// No description provided for @previewQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get previewQuality;

  /// No description provided for @previewFileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get previewFileName;

  /// No description provided for @previewOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original ({ext})'**
  String previewOriginal(String ext);

  /// No description provided for @previewCostFree.
  ///
  /// In en, this message translates to:
  /// **'Uses your free download for today'**
  String get previewCostFree;

  /// No description provided for @previewCost.
  ///
  /// In en, this message translates to:
  /// **'Costs {count, plural, =1{1 credit} other{{count} credits}}'**
  String previewCost(int count);

  /// No description provided for @previewNoCredits.
  ///
  /// In en, this message translates to:
  /// **'No credits left. Watch an optional ad to unlock one more download.'**
  String get previewNoCredits;

  /// No description provided for @previewDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get previewDownload;

  /// No description provided for @previewUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock with ad'**
  String get previewUnlock;

  /// No description provided for @previewRightsConfirm.
  ///
  /// In en, this message translates to:
  /// **'I own this file or have permission to download it.'**
  String get previewRightsConfirm;

  /// No description provided for @previewRestrictedTitle.
  ///
  /// In en, this message translates to:
  /// **'Download not available'**
  String get previewRestrictedTitle;

  /// No description provided for @restrictedTerms.
  ///
  /// In en, this message translates to:
  /// **'{platform} does not allow downloads by third-party apps. MediaConvert respects these rules and does not bypass them.'**
  String restrictedTerms(String platform);

  /// No description provided for @restrictedPrivate.
  ///
  /// In en, this message translates to:
  /// **'This content is private, requires login or is not publicly available.'**
  String get restrictedPrivate;

  /// No description provided for @restrictedRemoved.
  ///
  /// In en, this message translates to:
  /// **'This content was removed or is no longer available.'**
  String get restrictedRemoved;

  /// No description provided for @restrictedUnsupportedContent.
  ///
  /// In en, this message translates to:
  /// **'This link does not point directly to a media file (e.g. it is a web page).'**
  String get restrictedUnsupportedContent;

  /// No description provided for @previewOpenInApp.
  ///
  /// In en, this message translates to:
  /// **'Open original'**
  String get previewOpenInApp;

  /// No description provided for @previewImportFile.
  ///
  /// In en, this message translates to:
  /// **'Import downloaded file'**
  String get previewImportFile;

  /// No description provided for @hintYoutube.
  ///
  /// In en, this message translates to:
  /// **'Creators can download their own videos in YouTube Studio. Import that file to convert it.'**
  String get hintYoutube;

  /// No description provided for @hintInstagram.
  ///
  /// In en, this message translates to:
  /// **'Some public Reels can be saved with Instagram\'s own Download option. Import the saved file to convert it.'**
  String get hintInstagram;

  /// No description provided for @hintFacebook.
  ///
  /// In en, this message translates to:
  /// **'You can download your own videos with Facebook\'s “Download video” option and import the file here.'**
  String get hintFacebook;

  /// No description provided for @hintTiktok.
  ///
  /// In en, this message translates to:
  /// **'Use “Save video” in TikTok (when the creator allows it). The file keeps TikTok\'s watermark – then import it here.'**
  String get hintTiktok;

  /// No description provided for @hintTwitter.
  ///
  /// In en, this message translates to:
  /// **'You can get your own media from X\'s “Download an archive of your data” and import it here.'**
  String get hintTwitter;

  /// No description provided for @qualitySource.
  ///
  /// In en, this message translates to:
  /// **'Source quality'**
  String get qualitySource;

  /// No description provided for @qualityLossless.
  ///
  /// In en, this message translates to:
  /// **'Lossless'**
  String get qualityLossless;

  /// No description provided for @qualityOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get qualityOriginal;

  /// No description provided for @qualityKbps.
  ///
  /// In en, this message translates to:
  /// **'{kbps} kbps'**
  String qualityKbps(int kbps);

  /// No description provided for @qualityHeight.
  ///
  /// In en, this message translates to:
  /// **'{height}p'**
  String qualityHeight(int height);

  /// No description provided for @upsampleWarning.
  ///
  /// In en, this message translates to:
  /// **'Higher bitrate than the source does not improve quality – it only makes the file bigger.'**
  String get upsampleWarning;

  /// No description provided for @previewQueued.
  ///
  /// In en, this message translates to:
  /// **'Added to downloads'**
  String get previewQueued;

  /// No description provided for @previewWaitingForCredit.
  ///
  /// In en, this message translates to:
  /// **'Saved in Downloads – unlock it when you have a credit.'**
  String get previewWaitingForCredit;

  /// No description provided for @previewImageNoConversion.
  ///
  /// In en, this message translates to:
  /// **'Images are saved in their original format.'**
  String get previewImageNoConversion;

  /// No description provided for @previewNoConversionEngine.
  ///
  /// In en, this message translates to:
  /// **'Conversion is not available on this device.'**
  String get previewNoConversionEngine;

  /// No description provided for @rewardDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock an extra download'**
  String get rewardDialogTitle;

  /// No description provided for @rewardDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad to receive 1 extra download credit.'**
  String get rewardDialogBody;

  /// No description provided for @rewardDialogWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch ad'**
  String get rewardDialogWatch;

  /// No description provided for @rewardEarned.
  ///
  /// In en, this message translates to:
  /// **'Credit added. Thank you!'**
  String get rewardEarned;

  /// No description provided for @rewardDismissed.
  ///
  /// In en, this message translates to:
  /// **'The ad was closed before the end – no credit was added.'**
  String get rewardDismissed;

  /// No description provided for @rewardNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'No ad is available right now. Please try again later.'**
  String get rewardNotAvailable;

  /// No description provided for @rewardFailedToShow.
  ///
  /// In en, this message translates to:
  /// **'The ad could not be shown. Please try again later.'**
  String get rewardFailedToShow;

  /// No description provided for @rewardBusy.
  ///
  /// In en, this message translates to:
  /// **'An ad is already being shown.'**
  String get rewardBusy;

  /// No description provided for @rewardAdsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Ads are not available in this version.'**
  String get rewardAdsDisabled;

  /// No description provided for @rewardConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Ads cannot be shown with your current privacy choices. You can change them in Settings.'**
  String get rewardConsentRequired;

  /// No description provided for @rewardMaxReached.
  ///
  /// In en, this message translates to:
  /// **'You already have the maximum number of credits.'**
  String get rewardMaxReached;

  /// No description provided for @downloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloadsTitle;

  /// No description provided for @sectionActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get sectionActive;

  /// No description provided for @sectionQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get sectionQueue;

  /// No description provided for @sectionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get sectionCompleted;

  /// No description provided for @sectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed & cancelled'**
  String get sectionFailed;

  /// No description provided for @downloadsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No downloads yet. Analyze a link on the Home screen.'**
  String get downloadsEmpty;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusWaitingForReward.
  ///
  /// In en, this message translates to:
  /// **'Waiting for credit'**
  String get statusWaitingForReward;

  /// No description provided for @statusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get statusQueued;

  /// No description provided for @statusDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get statusDownloading;

  /// No description provided for @statusConverting.
  ///
  /// In en, this message translates to:
  /// **'Converting'**
  String get statusConverting;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @actionPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get actionPause;

  /// No description provided for @actionResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get actionResume;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get actionRemove;

  /// No description provided for @actionUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get actionUnlock;

  /// No description provided for @clearFinished.
  ///
  /// In en, this message translates to:
  /// **'Clear finished'**
  String get clearFinished;

  /// No description provided for @speedEta.
  ///
  /// In en, this message translates to:
  /// **'{speed} • {eta} left'**
  String speedEta(String speed, String eta);

  /// No description provided for @bytesOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String bytesOf(String done, String total);

  /// No description provided for @convertingPercent.
  ///
  /// In en, this message translates to:
  /// **'Converting… {percent}%'**
  String convertingPercent(int percent);

  /// No description provided for @savingFile.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingFile;

  /// No description provided for @waitingNetwork.
  ///
  /// In en, this message translates to:
  /// **'Waiting for network'**
  String get waitingNetwork;

  /// No description provided for @errUnsupportedUrl.
  ///
  /// In en, this message translates to:
  /// **'This link is not supported.'**
  String get errUnsupportedUrl;

  /// No description provided for @errInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid link.'**
  String get errInvalidUrl;

  /// No description provided for @errInsecureUrl.
  ///
  /// In en, this message translates to:
  /// **'Only secure (https) links are allowed.'**
  String get errInsecureUrl;

  /// No description provided for @errUnsafeRedirect.
  ///
  /// In en, this message translates to:
  /// **'The link redirects to an unsafe address.'**
  String get errUnsafeRedirect;

  /// No description provided for @errTooManyRedirects.
  ///
  /// In en, this message translates to:
  /// **'Too many redirects.'**
  String get errTooManyRedirects;

  /// No description provided for @errNotPermitted.
  ///
  /// In en, this message translates to:
  /// **'Downloading this content is not permitted.'**
  String get errNotPermitted;

  /// No description provided for @errContentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The content is unavailable or was removed.'**
  String get errContentUnavailable;

  /// No description provided for @errNetworkLost.
  ///
  /// In en, this message translates to:
  /// **'The connection was lost.'**
  String get errNetworkLost;

  /// No description provided for @errNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get errNoConnection;

  /// No description provided for @errWifiRequired.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Wi-Fi (Wi-Fi only is enabled).'**
  String get errWifiRequired;

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server did not respond in time.'**
  String get errTimeout;

  /// No description provided for @errHttpError.
  ///
  /// In en, this message translates to:
  /// **'The server returned an error.'**
  String get errHttpError;

  /// No description provided for @errFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is too large.'**
  String get errFileTooLarge;

  /// No description provided for @errInsufficientStorage.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space on the device.'**
  String get errInsufficientStorage;

  /// No description provided for @errConversionFailed.
  ///
  /// In en, this message translates to:
  /// **'Conversion failed.'**
  String get errConversionFailed;

  /// No description provided for @errUnsupportedFormat.
  ///
  /// In en, this message translates to:
  /// **'This format or codec is not supported for this file.'**
  String get errUnsupportedFormat;

  /// No description provided for @errStorageWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be saved.'**
  String get errStorageWriteFailed;

  /// No description provided for @errCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled.'**
  String get errCancelled;

  /// No description provided for @errNoCredits.
  ///
  /// In en, this message translates to:
  /// **'No download credits left.'**
  String get errNoCredits;

  /// No description provided for @errAdNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'No ad available.'**
  String get errAdNotAvailable;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errUnknown;

  /// No description provided for @converterTitle.
  ///
  /// In en, this message translates to:
  /// **'Local converter'**
  String get converterTitle;

  /// No description provided for @converterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Works offline. No ads, no credits.'**
  String get converterSubtitle;

  /// No description provided for @converterPick.
  ///
  /// In en, this message translates to:
  /// **'Choose files'**
  String get converterPick;

  /// No description provided for @converterAddMore.
  ///
  /// In en, this message translates to:
  /// **'Add files'**
  String get converterAddMore;

  /// No description provided for @converterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose audio or video files from your phone to convert, compress, trim or extract audio.'**
  String get converterEmpty;

  /// No description provided for @converterOutput.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get converterOutput;

  /// No description provided for @converterResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get converterResolution;

  /// No description provided for @converterCodec.
  ///
  /// In en, this message translates to:
  /// **'Video codec'**
  String get converterCodec;

  /// No description provided for @converterCompression.
  ///
  /// In en, this message translates to:
  /// **'Compression'**
  String get converterCompression;

  /// No description provided for @compressionHigh.
  ///
  /// In en, this message translates to:
  /// **'High quality'**
  String get compressionHigh;

  /// No description provided for @compressionBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get compressionBalanced;

  /// No description provided for @compressionSmall.
  ///
  /// In en, this message translates to:
  /// **'Smallest file'**
  String get compressionSmall;

  /// No description provided for @converterTrim.
  ///
  /// In en, this message translates to:
  /// **'Trim'**
  String get converterTrim;

  /// No description provided for @trimStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get trimStart;

  /// No description provided for @trimEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get trimEnd;

  /// No description provided for @trimHint.
  ///
  /// In en, this message translates to:
  /// **'mm:ss'**
  String get trimHint;

  /// No description provided for @invalidTime.
  ///
  /// In en, this message translates to:
  /// **'Invalid time range'**
  String get invalidTime;

  /// No description provided for @converterMetadata.
  ///
  /// In en, this message translates to:
  /// **'Metadata'**
  String get converterMetadata;

  /// No description provided for @metaTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get metaTitle;

  /// No description provided for @metaArtist.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get metaArtist;

  /// No description provided for @metaAlbum.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get metaAlbum;

  /// No description provided for @converterStart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Convert file} other{Convert {count} files}}'**
  String converterStart(int count);

  /// No description provided for @converterQueued.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Conversion started} other{{count} conversions started}}'**
  String converterQueued(int count);

  /// No description provided for @converterEngineUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The conversion engine is not available on this platform.'**
  String get converterEngineUnavailable;

  /// No description provided for @converterNoAudio.
  ///
  /// In en, this message translates to:
  /// **'This file has no audio track.'**
  String get converterNoAudio;

  /// No description provided for @converterAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Reading file…'**
  String get converterAnalyzing;

  /// No description provided for @converterBatchNote.
  ///
  /// In en, this message translates to:
  /// **'The same settings will be applied to all files.'**
  String get converterBatchNote;

  /// No description provided for @kindAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get kindAudio;

  /// No description provided for @kindVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get kindVideo;

  /// No description provided for @kindImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get kindImage;

  /// No description provided for @kindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get kindOther;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @librarySearch.
  ///
  /// In en, this message translates to:
  /// **'Search files'**
  String get librarySearch;

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No files yet.'**
  String get libraryEmpty;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get sortOldest;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sortSize;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterPlatform.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get filterPlatform;

  /// No description provided for @filterFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get filterFormat;

  /// No description provided for @viewGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get viewGrid;

  /// No description provided for @viewList.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get viewList;

  /// No description provided for @librarySelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected} other{{count} selected}}'**
  String librarySelected(int count);

  /// No description provided for @libraryDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete this file from the device?} other{Delete {count} files from the device?}}'**
  String libraryDeleteConfirm(int count);

  /// No description provided for @libraryRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename file'**
  String get libraryRenameTitle;

  /// No description provided for @libraryInfo.
  ///
  /// In en, this message translates to:
  /// **'File info'**
  String get libraryInfo;

  /// No description provided for @libraryRemoveFromList.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get libraryRemoveFromList;

  /// No description provided for @infoName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get infoName;

  /// No description provided for @infoType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get infoType;

  /// No description provided for @infoSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get infoSize;

  /// No description provided for @infoDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get infoDate;

  /// No description provided for @infoSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get infoSource;

  /// No description provided for @infoDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get infoDuration;

  /// No description provided for @infoLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get infoLocation;

  /// No description provided for @fileMissing.
  ///
  /// In en, this message translates to:
  /// **'The file no longer exists on the device.'**
  String get fileMissing;

  /// No description provided for @actionFailed.
  ///
  /// In en, this message translates to:
  /// **'The action could not be completed.'**
  String get actionFailed;

  /// No description provided for @convertThis.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get convertThis;

  /// No description provided for @playerTitle.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get playerTitle;

  /// No description provided for @playerError.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be played.'**
  String get playerError;

  /// No description provided for @rewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewardsTitle;

  /// No description provided for @rewardsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Downloads available'**
  String get rewardsAvailable;

  /// No description provided for @rewardsBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus credits'**
  String get rewardsBonus;

  /// No description provided for @rewardsFreeToday.
  ///
  /// In en, this message translates to:
  /// **'Free today'**
  String get rewardsFreeToday;

  /// No description provided for @rewardsFreeTodayValue.
  ///
  /// In en, this message translates to:
  /// **'{remaining} / {perDay}'**
  String rewardsFreeTodayValue(int remaining, int perDay);

  /// No description provided for @rewardsMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum bonus credits: {max}'**
  String rewardsMax(int max);

  /// No description provided for @rewardsWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad for +1 credit'**
  String get rewardsWatch;

  /// No description provided for @rewardsAtMax.
  ///
  /// In en, this message translates to:
  /// **'You have reached the credit limit.'**
  String get rewardsAtMax;

  /// No description provided for @rewardsEarnedHistory.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get rewardsEarnedHistory;

  /// No description provided for @rewardsUsedHistory.
  ///
  /// In en, this message translates to:
  /// **'Used & refunded'**
  String get rewardsUsedHistory;

  /// No description provided for @rewardsHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No history yet.'**
  String get rewardsHistoryEmpty;

  /// No description provided for @ledgerEarned.
  ///
  /// In en, this message translates to:
  /// **'Credit earned (ad)'**
  String get ledgerEarned;

  /// No description provided for @ledgerSpentFree.
  ///
  /// In en, this message translates to:
  /// **'Free download used'**
  String get ledgerSpentFree;

  /// No description provided for @ledgerSpentBonus.
  ///
  /// In en, this message translates to:
  /// **'Credit used'**
  String get ledgerSpentBonus;

  /// No description provided for @ledgerRefunded.
  ///
  /// In en, this message translates to:
  /// **'Credit returned (download failed or cancelled)'**
  String get ledgerRefunded;

  /// No description provided for @rewardsRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'How rewards work'**
  String get rewardsRulesTitle;

  /// No description provided for @rewardsRules.
  ///
  /// In en, this message translates to:
  /// **'• You get {perDay} free download every day.\n• Watching an optional ad gives {perAd} extra credit, up to {max} credits.\n• One download costs {perDownload} credit. If a download fails or is cancelled, the credit is returned.\n• Converting your own local files is always free.\n• You never have to click an ad or install anything.\n• Credits are free, have no monetary value, cannot be exchanged for money, transferred to other people or used outside the app.'**
  String rewardsRules(int perDay, int perAd, int max, int perDownload);

  /// No description provided for @rewardsLocalNote.
  ///
  /// In en, this message translates to:
  /// **'Credits are stored only on this device (there is no account or server). Uninstalling the app or clearing its data removes them.'**
  String get rewardsLocalNote;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get languageSystem;

  /// No description provided for @languagePolish.
  ///
  /// In en, this message translates to:
  /// **'Polski'**
  String get languagePolish;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @sectionDefaults.
  ///
  /// In en, this message translates to:
  /// **'Defaults'**
  String get sectionDefaults;

  /// No description provided for @defaultType.
  ///
  /// In en, this message translates to:
  /// **'Default type'**
  String get defaultType;

  /// No description provided for @defaultAudioFormat.
  ///
  /// In en, this message translates to:
  /// **'Default audio format'**
  String get defaultAudioFormat;

  /// No description provided for @defaultAudioQuality.
  ///
  /// In en, this message translates to:
  /// **'Default audio quality'**
  String get defaultAudioQuality;

  /// No description provided for @defaultVideoFormat.
  ///
  /// In en, this message translates to:
  /// **'Default video format'**
  String get defaultVideoFormat;

  /// No description provided for @defaultVideoQuality.
  ///
  /// In en, this message translates to:
  /// **'Default video quality'**
  String get defaultVideoQuality;

  /// No description provided for @sectionStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get sectionStorage;

  /// No description provided for @saveLocation.
  ///
  /// In en, this message translates to:
  /// **'Save location'**
  String get saveLocation;

  /// No description provided for @saveLocationDefault.
  ///
  /// In en, this message translates to:
  /// **'Music / Movies / Pictures / Download → MediaConvert'**
  String get saveLocationDefault;

  /// No description provided for @chooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get chooseFolder;

  /// No description provided for @resetFolder.
  ///
  /// In en, this message translates to:
  /// **'Use default folders'**
  String get resetFolder;

  /// No description provided for @sectionNetwork.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get sectionNetwork;

  /// No description provided for @wifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Download over Wi-Fi only'**
  String get wifiOnly;

  /// No description provided for @wifiOnlySub.
  ///
  /// In en, this message translates to:
  /// **'Downloads wait until Wi-Fi is available.'**
  String get wifiOnlySub;

  /// No description provided for @concurrent.
  ///
  /// In en, this message translates to:
  /// **'Simultaneous downloads'**
  String get concurrent;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsSub.
  ///
  /// In en, this message translates to:
  /// **'Progress and completion notifications'**
  String get notificationsSub;

  /// No description provided for @cache.
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get cache;

  /// No description provided for @cacheSize.
  ///
  /// In en, this message translates to:
  /// **'Temporary files: {size}'**
  String cacheSize(String size);

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clearCache;

  /// No description provided for @cacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get cacheCleared;

  /// No description provided for @sectionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & legal'**
  String get sectionPrivacy;

  /// No description provided for @adPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy settings'**
  String get adPrivacy;

  /// No description provided for @adPrivacySub.
  ///
  /// In en, this message translates to:
  /// **'Change your consent for personalised ads'**
  String get adPrivacySub;

  /// No description provided for @adPrivacyNotRequired.
  ///
  /// In en, this message translates to:
  /// **'No privacy choices are required in your region.'**
  String get adPrivacyNotRequired;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get terms;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get licenses;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @adsTestMode.
  ///
  /// In en, this message translates to:
  /// **'Test ads mode'**
  String get adsTestMode;

  /// No description provided for @adsMisconfigured.
  ///
  /// In en, this message translates to:
  /// **'Ads are disabled: production ad unit IDs are not configured.'**
  String get adsMisconfigured;

  /// No description provided for @notifActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{MediaConvert: 1 task running} other{MediaConvert: {count} tasks running}}'**
  String notifActive(int count);

  /// No description provided for @notifProgress.
  ///
  /// In en, this message translates to:
  /// **'{title} – {percent}%'**
  String notifProgress(String title, int percent);

  /// No description provided for @notifCompleted.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get notifCompleted;

  /// No description provided for @notifFailed.
  ///
  /// In en, this message translates to:
  /// **'Task failed'**
  String get notifFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
