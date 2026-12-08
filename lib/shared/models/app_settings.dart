import 'package:material_ui/material_ui.dart' show ThemeMode;

/// User preferences persisted in the `kv` table.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.localeCode,
    this.defaultMediaType = 'video',
    this.defaultAudioFormat = 'mp3',
    this.defaultAudioBitrate = 192,
    this.defaultVideoFormat = 'mp4',
    this.defaultVideoHeight = 720,
    this.saveTreeUri,
    this.saveTreeLabel,
    this.wifiOnly = false,
    this.maxConcurrent = 2,
    this.notifications = true,
    this.onboardingDone = false,
  });

  final ThemeMode themeMode;

  /// `pl`, `en` or null (system language).
  final String? localeCode;

  /// `video` or `audio` – preselected in the preview screen.
  final String defaultMediaType;
  final String defaultAudioFormat;
  final int defaultAudioBitrate;
  final String defaultVideoFormat;

  /// null = original resolution.
  final int? defaultVideoHeight;

  /// Storage Access Framework folder chosen by the user (null = public
  /// MediaStore folders Music/Movies/Pictures/Download → MediaConvert).
  final String? saveTreeUri;
  final String? saveTreeLabel;
  final bool wifiOnly;
  final int maxConcurrent;
  final bool notifications;
  final bool onboardingDone;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? localeCode,
    bool clearLocale = false,
    String? defaultMediaType,
    String? defaultAudioFormat,
    int? defaultAudioBitrate,
    String? defaultVideoFormat,
    int? defaultVideoHeight,
    bool clearVideoHeight = false,
    String? saveTreeUri,
    String? saveTreeLabel,
    bool clearSaveTree = false,
    bool? wifiOnly,
    int? maxConcurrent,
    bool? notifications,
    bool? onboardingDone,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        localeCode: clearLocale ? null : (localeCode ?? this.localeCode),
        defaultMediaType: defaultMediaType ?? this.defaultMediaType,
        defaultAudioFormat: defaultAudioFormat ?? this.defaultAudioFormat,
        defaultAudioBitrate: defaultAudioBitrate ?? this.defaultAudioBitrate,
        defaultVideoFormat: defaultVideoFormat ?? this.defaultVideoFormat,
        defaultVideoHeight: clearVideoHeight ? null : (defaultVideoHeight ?? this.defaultVideoHeight),
        saveTreeUri: clearSaveTree ? null : (saveTreeUri ?? this.saveTreeUri),
        saveTreeLabel: clearSaveTree ? null : (saveTreeLabel ?? this.saveTreeLabel),
        wifiOnly: wifiOnly ?? this.wifiOnly,
        maxConcurrent: maxConcurrent ?? this.maxConcurrent,
        notifications: notifications ?? this.notifications,
        onboardingDone: onboardingDone ?? this.onboardingDone,
      );

  Map<String, String> toMap() => {
        'themeMode': themeMode.name,
        'localeCode': localeCode ?? '',
        'defaultMediaType': defaultMediaType,
        'defaultAudioFormat': defaultAudioFormat,
        'defaultAudioBitrate': '$defaultAudioBitrate',
        'defaultVideoFormat': defaultVideoFormat,
        'defaultVideoHeight': defaultVideoHeight?.toString() ?? '',
        'saveTreeUri': saveTreeUri ?? '',
        'saveTreeLabel': saveTreeLabel ?? '',
        'wifiOnly': '$wifiOnly',
        'maxConcurrent': '$maxConcurrent',
        'notifications': '$notifications',
        'onboardingDone': '$onboardingDone',
      };

  static AppSettings fromMap(Map<String, String> m) {
    String? s(String k) => (m[k]?.isEmpty ?? true) ? null : m[k];
    const d = AppSettings();
    return AppSettings(
      themeMode: ThemeMode.values.where((t) => t.name == m['themeMode']).firstOrNull ?? d.themeMode,
      localeCode: s('localeCode'),
      defaultMediaType: s('defaultMediaType') ?? d.defaultMediaType,
      defaultAudioFormat: s('defaultAudioFormat') ?? d.defaultAudioFormat,
      defaultAudioBitrate: int.tryParse(m['defaultAudioBitrate'] ?? '') ?? d.defaultAudioBitrate,
      defaultVideoFormat: s('defaultVideoFormat') ?? d.defaultVideoFormat,
      defaultVideoHeight: m.containsKey('defaultVideoHeight')
          ? int.tryParse(m['defaultVideoHeight']!)
          : d.defaultVideoHeight,
      saveTreeUri: s('saveTreeUri'),
      saveTreeLabel: s('saveTreeLabel'),
      wifiOnly: m['wifiOnly'] == 'true',
      maxConcurrent: (int.tryParse(m['maxConcurrent'] ?? '') ?? d.maxConcurrent).clamp(1, 3),
      notifications: m['notifications'] != 'false',
      onboardingDone: m['onboardingDone'] == 'true',
    );
  }
}
