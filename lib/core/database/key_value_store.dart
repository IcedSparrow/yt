import 'package:sqflite/sqflite.dart';

import 'app_database.dart';

/// Tiny persistent key/value store backed by the `kv` table.
class KeyValueStore {
  KeyValueStore(this._database);

  final AppDatabase _database;
  Database get _db => _database.db;

  Future<String?> get(String key) async {
    final rows = await _db.query('kv', where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<Map<String, String>> all() async {
    final rows = await _db.query('kv');
    return {for (final r in rows) r['key']! as String: r['value']! as String};
  }

  Future<void> set(String key, String value) => _db.insert(
        'kv',
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<void> remove(String key) => _db.delete('kv', where: 'key = ?', whereArgs: [key]);
}
