import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ads/ad_config.dart';
import '../../core/ads/ad_manager.dart';
import '../../core/ads/ad_service.dart';
import '../../core/ads/ad_state.dart';
import '../../core/ads/download_credit_service.dart';
import '../../core/ads/reward_repository.dart';
import '../../core/database/app_database.dart';
import '../../core/database/key_value_store.dart';
import '../../core/media/conversion_engine.dart';
import '../../core/media/media_engine.dart';
import '../../core/media/media_source_adapter.dart';
import '../../core/networking/connectivity_service.dart';
import '../../core/networking/safe_http_client.dart';
import '../../core/platform/native_bridge.dart';
import '../../core/storage/storage_service.dart';
import '../../features/downloads/domain/download_manager.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../platforms/direct_media/direct_media_adapter.dart';
import '../../platforms/facebook/facebook_adapter.dart';
import '../../platforms/instagram/instagram_adapter.dart';
import '../../platforms/local_files/local_file_adapter.dart';
import '../../platforms/tiktok/tiktok_adapter.dart';
import '../../platforms/twitter/twitter_adapter.dart';
import '../../platforms/youtube/youtube_adapter.dart';
import '../models/app_settings.dart';
import '../models/download_models.dart';
import '../models/library_item.dart';
import '../repositories/library_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/task_repository.dart';

/// Riverpod 3 retries failing providers automatically. Here failures are
/// either final (validation, "not permitted") or must not hammer remote
/// servers, so retrying is always an explicit user action ("Try again").
Duration? noAutomaticRetry(int retryCount, Object error) => null;

// ----------------------------------------------------------------- overridden
// These are created in `bootstrap.dart` (they need async initialisation).

final appDatabaseProvider = Provider<AppDatabase>((_) => throw UnimplementedError('appDatabaseProvider'));
final platformBridgeProvider = Provider<PlatformBridge>((_) => throw UnimplementedError('platformBridgeProvider'));
final storageServiceProvider = Provider<StorageService>((_) => throw UnimplementedError('storageServiceProvider'));
final mediaEngineProvider = Provider<MediaEngine>((_) => throw UnimplementedError('mediaEngineProvider'));
final adServiceProvider = Provider<AdService>((_) => throw UnimplementedError('adServiceProvider'));
final initialSettingsProvider = Provider<AppSettings>((_) => const AppSettings());

// ------------------------------------------------------------------ services

final adConfigProvider = Provider<AdConfig>((_) => AdConfig.fromEnvironment());
final httpClientProvider = Provider<SafeHttpClient>((_) => SafeHttpClient());
final connectivityProvider = Provider<ConnectivityService>((_) => PlusConnectivityService());

final taskRepositoryProvider = Provider((ref) {
  final r = TaskRepository(ref.watch(appDatabaseProvider));
  ref.onDispose(r.dispose);
  return r;
});
final libraryRepositoryProvider = Provider((ref) {
  final r = LibraryRepository(ref.watch(appDatabaseProvider));
  ref.onDispose(r.dispose);
  return r;
});
final settingsRepositoryProvider =
    Provider((ref) => SettingsRepository(KeyValueStore(ref.watch(appDatabaseProvider))));
final rewardRepositoryProvider = Provider((ref) => RewardRepository(ref.watch(appDatabaseProvider)));

final creditServiceProvider = Provider((ref) {
  final s = DownloadCreditService(ref.watch(rewardRepositoryProvider), ref.watch(adConfigProvider));
  ref.onDispose(s.dispose);
  return s;
});

final conversionEngineProvider = Provider((ref) => ConversionEngine(ref.watch(mediaEngineProvider)));

final adapterRegistryProvider = Provider((ref) {
  final http = ref.watch(httpClientProvider);
  final engine = ref.watch(mediaEngineProvider);
  return AdapterRegistry([
    YouTubeAdapter(http),
    InstagramAdapter(http),
    FacebookAdapter(http),
    TikTokAdapter(http),
    TwitterAdapter(http),
    LocalFileAdapter(engine),
    DirectMediaAdapter(http, engine: engine), // fallback – must stay last
  ]);
});

final adManagerProvider = Provider((ref) => AdManager(
      config: ref.watch(adConfigProvider),
      service: ref.watch(adServiceProvider),
      credits: ref.watch(creditServiceProvider),
    ));

// ------------------------------------------------------------------ settings

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(initialSettingsProvider);

  Future<void> change(AppSettings Function(AppSettings s) update) async {
    state = update(state);
    await ref.read(settingsRepositoryProvider).save(state);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// Resolves the language for texts generated outside widgets (notifications).
AppLocalizations localizationsFor(AppSettings s) {
  final code = s.localeCode ?? ui.PlatformDispatcher.instance.locale.languageCode;
  return lookupAppLocalizations(ui.Locale(code == 'pl' ? 'pl' : 'en'));
}

class _NotificationTexts implements NotificationTexts {
  _NotificationTexts(this.l);
  final AppLocalizations l;
  @override
  String activeTitle(int count) => l.notifActive(count);
  @override
  String progressText(String title, int? percent) => percent == null ? title : l.notifProgress(title, percent);
  @override
  String completedTitle() => l.notifCompleted;
  @override
  String failedTitle() => l.notifFailed;
}

final downloadManagerProvider = Provider((ref) {
  final m = DownloadManager(
    tasks: ref.watch(taskRepositoryProvider),
    library: ref.watch(libraryRepositoryProvider),
    credits: ref.watch(creditServiceProvider),
    registry: ref.watch(adapterRegistryProvider),
    conversion: ref.watch(conversionEngineProvider),
    storage: ref.watch(storageServiceProvider),
    connectivity: ref.watch(connectivityProvider),
    bridge: ref.watch(platformBridgeProvider),
    settings: () => ref.read(settingsProvider),
    texts: () => _NotificationTexts(localizationsFor(ref.read(settingsProvider))),
  );
  ref.onDispose(m.dispose);
  return m;
});

// ------------------------------------------------------------------- streams

Stream<T> _watch<T>(Stream<void> changes, Future<T> Function() load) async* {
  yield await load();
  await for (final _ in changes) {
    yield await load();
  }
}

final tasksProvider = StreamProvider<List<DownloadTask>>((ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return _watch(repo.changes, repo.all);
});

final progressProvider = StreamProvider<Map<String, DownloadProgress>>((ref) async* {
  final m = ref.watch(downloadManagerProvider);
  yield m.currentProgress;
  yield* m.progress;
});

final libraryProvider = StreamProvider<List<LibraryItem>>((ref) {
  final repo = ref.watch(libraryRepositoryProvider);
  return _watch(repo.changes, repo.all);
});

final creditsProvider = StreamProvider<CreditSnapshot>((ref) async* {
  final s = ref.watch(creditServiceProvider);
  yield await s.snapshot();
  // Day rollover: refresh every minute while visible.
  final ticker = Stream<void>.periodic(const Duration(minutes: 1));
  yield* StreamGroupLite.merge([s.changes, ticker.asyncMap((_) => s.snapshot())]);
});

final creditHistoryProvider = FutureProvider((ref) {
  ref.watch(creditsProvider);
  return ref.watch(creditServiceProvider).history();
});

final engineCapabilitiesProvider =
    FutureProvider<EngineCapabilities>((ref) => ref.watch(conversionEngineProvider).capabilities());

class AdStateNotifier extends Notifier<AdState> {
  @override
  AdState build() {
    final m = ref.watch(adManagerProvider);
    void listener() => state = m.state.value;
    m.state.addListener(listener);
    ref.onDispose(() => m.state.removeListener(listener));
    return m.state.value;
  }
}

final adStateProvider = NotifierProvider<AdStateNotifier, AdState>(AdStateNotifier.new);

/// Files handed to the converter (share intent / import from preview).
class PendingImports extends Notifier<List<String>> {
  @override
  List<String> build() => const [];
  void add(List<String> paths) => state = [...state, ...paths];
  List<String> take() {
    final v = state;
    state = const [];
    return v;
  }
}

final pendingImportsProvider = NotifierProvider<PendingImports, List<String>>(PendingImports.new);

/// Minimal stream merge helper (avoids an extra dependency).
abstract final class StreamGroupLite {
  static Stream<T> merge<T>(List<Stream<T>> streams) {
    late final StreamController<T> c;
    final subs = <StreamSubscription<T>>[];
    var done = 0;
    c = StreamController<T>(
      onListen: () {
        for (final s in streams) {
          subs.add(s.listen(c.add, onError: c.addError, onDone: () {
            if (++done == streams.length) c.close();
          }));
        }
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
      },
    );
    return c.stream;
  }
}
