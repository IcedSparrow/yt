import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/platform/native_bridge.dart';
import '../l10n/generated/app_localizations.dart';
import '../shared/providers/providers.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class MediaConvertApp extends ConsumerStatefulWidget {
  const MediaConvertApp({super.key});

  @override
  ConsumerState<MediaConvertApp> createState() => _MediaConvertAppState();
}

class _MediaConvertAppState extends ConsumerState<MediaConvertApp> {
  StreamSubscription<SharedPayload>? _shares;

  @override
  void initState() {
    super.initState();
    // Links/files shared while the app is running.
    _shares = ref.read(platformBridgeProvider).shares.listen((p) => handleSharedPayload(ref, p));
  }

  @override
  void dispose() {
    _shares?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'MediaConvert',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: settings.localeCode == null ? null : Locale(settings.localeCode!),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      routerConfig: router,
    );
  }
}
