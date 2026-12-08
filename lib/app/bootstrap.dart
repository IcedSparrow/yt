import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:path_provider/path_provider.dart';

import '../core/ads/ad_config.dart';
import '../core/ads/ad_service.dart';
import '../core/ads/web_ad_service.dart';
import '../core/database/app_database.dart';
import '../core/database/key_value_store.dart';
import '../core/media/android_media_engine.dart';
import '../core/media/media_engine.dart';
import '../core/media/web_media_engine.dart';
import '../core/platform/native_bridge.dart';
import '../core/storage/storage_service.dart';
import '../shared/providers/providers.dart';
import '../shared/repositories/settings_repository.dart';

/// Performs the minimal async start-up work and returns provider overrides.
/// Heavier work (queue restore, consent, ads) happens on the splash screen
/// without blocking the UI.
Future<List<Override>> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await AppDatabase.open();
  final bridge = MethodChannelBridge();
  final support = await getApplicationSupportDirectory();
  final cache = await getTemporaryDirectory();
  final storage = StorageService(
    bridge: bridge,
    workRoot: Directory('${support.path}/work'),
    cacheRoot: cache,
  );
  final settings = await SettingsRepository(KeyValueStore(db)).load();
  final config = AdConfig.fromEnvironment();
  if (config.problems.isNotEmpty) {
    debugPrint('AdMob configuration problems (ads disabled): ${config.problems}');
  }

  final AdService adService;
  final MediaEngine engine;
  if (kIsWeb) {
    adService = WebAdService(config);
    engine = WebMediaEngine();
  } else {
    adService = config.adsEnabled ? AndroidAdService(config) : DisabledAdService(config);
    engine = AndroidMediaEngine();
  }

  return [
    appDatabaseProvider.overrideWithValue(db),
    platformBridgeProvider.overrideWithValue(bridge),
    storageServiceProvider.overrideWithValue(storage),
    mediaEngineProvider.overrideWithValue(engine),
    adServiceProvider.overrideWithValue(adService),
    adConfigProvider.overrideWithValue(config),
    initialSettingsProvider.overrideWithValue(settings),
  ];
}
