import 'dart:io';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:mediaconvert/core/ads/ad_config.dart';
import 'package:mediaconvert/core/database/app_database.dart';
import 'package:mediaconvert/core/media/web_media_engine.dart';
import 'package:mediaconvert/core/storage/storage_service.dart';
import 'package:mediaconvert/shared/models/app_settings.dart';
import 'package:mediaconvert/shared/providers/providers.dart';
import 'package:sqflite_common/utils/utils.dart' as sqflite_utils;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'fake_ads.dart';
import 'fakes.dart';

/// Everything a widget test needs to run the real app without a device:
/// real SQLite (synchronous FFI, works inside fake-async), fake native
/// bridge, scripted ads.
class TestApp {
  TestApp._(this.db, this.bridge, this.ads, this.overrides, this.dir);
  final AppDatabase db;
  final FakeBridge bridge;
  final TestAdService ads;
  final List<Override> overrides;
  final Directory dir;

  static final AdConfig config = AdConfig.resolve(
      mode: AdsMode.test, adsEnabled: true, productionAndroidBannerId: '', productionAndroidRewardedId: '');

  static Future<TestApp> create({AppSettings settings = const AppSettings(), TestAdService? ads}) async {
    sqfliteFfiInit();
    // The 10 s lock-warning timer would be reported as a leaked fake timer.
    // ignore: deprecated_member_use
    sqflite_utils.lockWarningDuration = null;
    final dir = Directory.systemTemp.createTempSync('mc_widget_');
    final db = await AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath);
    final bridge = FakeBridge(Directory('${dir.path}/public'));
    final adService = ads ?? TestAdService(config);
    return TestApp._(db, bridge, adService, [
      appDatabaseProvider.overrideWithValue(db),
      platformBridgeProvider.overrideWithValue(bridge),
      storageServiceProvider.overrideWithValue(StorageService(
          bridge: bridge, workRoot: Directory('${dir.path}/work'), cacheRoot: Directory('${dir.path}/cache'))),
      mediaEngineProvider.overrideWithValue(WebMediaEngine()),
      adServiceProvider.overrideWithValue(adService),
      adConfigProvider.overrideWithValue(config),
      initialSettingsProvider.overrideWithValue(settings),
      connectivityProvider.overrideWithValue(FakeConnectivity()),
    ], dir);
  }

  Future<void> dispose() async {
    await db.close();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
}
