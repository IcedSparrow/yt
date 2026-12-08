import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/media/conversion_engine.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/localized_names.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/ui_kit.dart';
import '../../shared/providers/providers.dart';
import '../media_preview/media_preview_screen.dart' show qualityLabel;
import '../../shared/models/media_models.dart';

final _cacheSizeProvider = FutureProvider.autoDispose((ref) => ref.read(storageServiceProvider).cacheSize());
final _appInfoProvider = FutureProvider((ref) => ref.read(platformBridgeProvider).appInfo());

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<T?> _pick<T>(BuildContext context, String title, List<(T, String)> options, T current) =>
      showModalBottomSheet<T>(
        context: context,
        builder: (c) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(title, style: Theme.of(context).textTheme.titleMedium),
            ),
            Flexible(
              child: RadioGroup<T>(
                groupValue: current,
                onChanged: (v) => Navigator.pop(c, v),
                child: ListView(shrinkWrap: true, children: [
                  for (final (v, label) in options) RadioListTile<T>(value: v, title: Text(label)),
                ]),
              ),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = BrandTokens.of(context);
    final s = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);
    final adState = ref.watch(adStateProvider);
    final config = ref.watch(adConfigProvider);
    final caps = ref.watch(engineCapabilitiesProvider).value ?? EngineCapabilities.none;
    final cache = ref.watch(_cacheSizeProvider).value;
    final info = ref.watch(_appInfoProvider).value ?? const {};

    String themeName(ThemeMode m) => switch (m) {
          ThemeMode.light => l.themeLight,
          ThemeMode.dark => l.themeDark,
          ThemeMode.system => l.themeSystem,
        };
    String langName(String? c) => switch (c) {
          'pl' => l.languagePolish,
          'en' => l.languageEnglish,
          _ => l.languageSystem,
        };

    Widget tile(IconData icon, String title, {String? subtitle, VoidCallback? onTap, Widget? trailing}) => ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle, style: TextStyle(color: t.textSecondary)),
          trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right_rounded) : null),
          onTap: onTap,
        );

    Widget section(String title, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectionHeader(title),
            GlassCard(padding: const EdgeInsets.symmetric(vertical: 4), child: Column(children: children)),
          ]),
        );

    final audioFormats = caps.audioOutputs.isEmpty ? OutputFormat.audioFormats : caps.audioOutputs;
    final videoFormats = caps.videoOutputs.isEmpty ? OutputFormat.videoFormats : caps.videoOutputs;

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          section(l.sectionAppearance, [
            tile(Icons.palette_rounded, l.themeTitle, subtitle: themeName(s.themeMode), onTap: () async {
              final v = await _pick(context, l.themeTitle,
                  [(ThemeMode.dark, l.themeDark), (ThemeMode.light, l.themeLight), (ThemeMode.system, l.themeSystem)], s.themeMode);
              if (v != null) await ctrl.change((x) => x.copyWith(themeMode: v));
            }),
            tile(Icons.translate_rounded, l.language, subtitle: langName(s.localeCode), onTap: () async {
              final v = await _pick<String>(context, l.language,
                  [('system', l.languageSystem), ('pl', l.languagePolish), ('en', l.languageEnglish)], s.localeCode ?? 'system');
              if (v != null) {
                await ctrl.change((x) => v == 'system' ? x.copyWith(clearLocale: true) : x.copyWith(localeCode: v));
              }
            }),
          ]),
          section(l.sectionDefaults, [
            tile(Icons.category_rounded, l.defaultType,
                subtitle: s.defaultMediaType == 'audio' ? l.previewTypeAudio : l.previewTypeVideo, onTap: () async {
              final v = await _pick(context, l.defaultType, [('video', l.previewTypeVideo), ('audio', l.previewTypeAudio)], s.defaultMediaType);
              if (v != null) await ctrl.change((x) => x.copyWith(defaultMediaType: v));
            }),
            tile(Icons.audio_file_rounded, l.defaultAudioFormat, subtitle: s.defaultAudioFormat.toUpperCase(), onTap: () async {
              final v = await _pick(context, l.defaultAudioFormat,
                  [for (final f in audioFormats) (f.name, f.extension.toUpperCase())], s.defaultAudioFormat);
              if (v != null) await ctrl.change((x) => x.copyWith(defaultAudioFormat: v));
            }),
            tile(Icons.equalizer_rounded, l.defaultAudioQuality, subtitle: l.qualityKbps(s.defaultAudioBitrate), onTap: () async {
              final v = await _pick(context, l.defaultAudioQuality,
                  [for (final b in kAudioBitrates) (b, qualityLabel(l, MediaQuality(id: '${b}k', audioBitrateKbps: b)))],
                  s.defaultAudioBitrate);
              if (v != null) await ctrl.change((x) => x.copyWith(defaultAudioBitrate: v));
            }),
            tile(Icons.video_file_rounded, l.defaultVideoFormat, subtitle: s.defaultVideoFormat.toUpperCase(), onTap: () async {
              final v = await _pick(context, l.defaultVideoFormat,
                  [for (final f in videoFormats) (f.name, f.extension.toUpperCase())], s.defaultVideoFormat);
              if (v != null) await ctrl.change((x) => x.copyWith(defaultVideoFormat: v));
            }),
            tile(Icons.high_quality_rounded, l.defaultVideoQuality,
                subtitle: s.defaultVideoHeight == null ? l.qualityOriginal : l.qualityHeight(s.defaultVideoHeight!),
                onTap: () async {
              final v = await _pick<int>(context, l.defaultVideoQuality,
                  [(0, l.qualityOriginal), for (final h in kVideoHeights) (h, l.qualityHeight(h))], s.defaultVideoHeight ?? 0);
              if (v != null) {
                await ctrl.change((x) => v == 0 ? x.copyWith(clearVideoHeight: true) : x.copyWith(defaultVideoHeight: v));
              }
            }),
          ]),
          section(l.sectionStorage, [
            tile(Icons.folder_special_rounded, l.saveLocation, subtitle: s.saveTreeLabel ?? l.saveLocationDefault, onTap: () async {
              final uri = await ref.read(platformBridgeProvider).pickFolder();
              if (uri != null) {
                final label = Uri.decodeComponent(uri.split('/').last).replaceAll('primary:', '');
                await ctrl.change((x) => x.copyWith(saveTreeUri: uri, saveTreeLabel: label));
              }
            }),
            if (s.saveTreeUri != null)
              tile(Icons.restart_alt_rounded, l.resetFolder, onTap: () => ctrl.change((x) => x.copyWith(clearSaveTree: true))),
            tile(Icons.cleaning_services_rounded, l.clearCache,
                subtitle: l.cacheSize(cache == null ? '…' : Formatters.bytes(cache)), onTap: () async {
              final keep = await ref.read(downloadManagerProvider).activeTaskIds();
              await ref.read(storageServiceProvider).clearCache(keepTaskIds: keep);
              ref.invalidate(_cacheSizeProvider);
              if (context.mounted) showSnack(context, l.cacheCleared);
            }),
          ]),
          section(l.sectionNetwork, [
            SwitchListTile(
              secondary: const Icon(Icons.wifi_rounded),
              title: Text(l.wifiOnly),
              subtitle: Text(l.wifiOnlySub, style: TextStyle(color: t.textSecondary)),
              value: s.wifiOnly,
              onChanged: (v) => ctrl.change((x) => x.copyWith(wifiOnly: v)),
            ),
            ListTile(
              leading: const Icon(Icons.layers_rounded),
              title: Text(l.concurrent),
              trailing: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 1, label: Text('1')),
                  ButtonSegment(value: 2, label: Text('2')),
                  ButtonSegment(value: 3, label: Text('3')),
                ],
                selected: {s.maxConcurrent},
                onSelectionChanged: (v) => ctrl.change((x) => x.copyWith(maxConcurrent: v.first)),
              ),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_rounded),
              title: Text(l.notifications),
              subtitle: Text(l.notificationsSub, style: TextStyle(color: t.textSecondary)),
              value: s.notifications,
              onChanged: (v) async {
                await ctrl.change((x) => x.copyWith(notifications: v));
                if (v) await ref.read(platformBridgeProvider).requestNotificationPermission();
              },
            ),
          ]),
          section(l.sectionPrivacy, [
            tile(Icons.privacy_tip_rounded, l.adPrivacy, subtitle: l.adPrivacySub, onTap: () async {
              if (!adState.adsEnabled || !adState.privacyOptionsRequired) {
                showSnack(context, l.adPrivacyNotRequired);
                return;
              }
              await ref.read(adManagerProvider).showPrivacyOptions();
            }),
            tile(Icons.policy_rounded, l.privacyPolicy, onTap: () => context.push(Routes.legal('privacy'))),
            tile(Icons.gavel_rounded, l.terms, onTap: () => context.push(Routes.legal('terms'))),
            tile(Icons.code_rounded, l.licenses, onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'MediaConvert',
                  applicationVersion: info['versionName'],
                  applicationIcon: const Padding(padding: EdgeInsets.all(12), child: BrandLogo(size: 56)),
                )),
          ]),
          const SizedBox(height: 24),
          const Center(child: BrandWordmark(size: 26)),
          const SizedBox(height: 6),
          Center(
            child: Text(l.version('${info['versionName'] ?? '1.0.0'} (${info['versionCode'] ?? '1'})'),
                style: TextStyle(color: t.textSecondary)),
          ),
          if (config.isTestMode && adState.adsEnabled)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(child: InfoPill(icon: Icons.science_rounded, color: t.warning, label: l.adsTestMode)),
            ),
        ],
      ),
    );
  }
}
