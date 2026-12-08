import 'dart:async';

import 'package:sqflite/sqflite.dart';

import '../../core/database/app_database.dart';
import '../models/library_item.dart';

class LibraryRepository {
  LibraryRepository(this._database);

  final AppDatabase _database;
  Database get _db => _database.db;
  final StreamController<void> _changes = StreamController.broadcast();

  Stream<void> get changes => _changes.stream;
  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<int> insert(LibraryItem item) async {
    final row = item.toRow();
    final id = await _db.insert('library', row, conflictAlgorithm: ConflictAlgorithm.replace);
    _notify();
    return id;
  }

  Future<List<LibraryItem>> all() async =>
      (await _db.query('library', orderBy: 'created_at DESC')).map(LibraryItem.fromRow).toList();

  Future<List<LibraryItem>> recent({int limit = 6}) async =>
      (await _db.query('library', orderBy: 'created_at DESC', limit: limit)).map(LibraryItem.fromRow).toList();

  Future<void> rename(int id, String displayName, {String? newUri}) async {
    await _db.update('library', {'display_name': displayName, 'uri': ?newUri},
        where: 'id = ?', whereArgs: [id]);
    _notify();
  }

  Future<void> delete(int id) async {
    await _db.delete('library', where: 'id = ?', whereArgs: [id]);
    _notify();
  }

  void dispose() => _changes.close();
}
