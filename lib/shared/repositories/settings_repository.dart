import '../../core/database/key_value_store.dart';
import '../models/app_settings.dart';

class SettingsRepository {
  SettingsRepository(this._kv);
  final KeyValueStore _kv;
  static const _prefix = 'settings.';

  Future<AppSettings> load() async {
    final all = await _kv.all();
    return AppSettings.fromMap({
      for (final e in all.entries)
        if (e.key.startsWith(_prefix)) e.key.substring(_prefix.length): e.value,
    });
  }

  Future<void> save(AppSettings s) async {
    for (final e in s.toMap().entries) {
      await _kv.set('$_prefix${e.key}', e.value);
    }
  }
}
