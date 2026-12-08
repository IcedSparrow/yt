import 'dart:async';

import 'package:sqflite/sqflite.dart';

import '../../core/database/app_database.dart';
import '../models/download_models.dart';

/// Persistence of the task queue and history.
class TaskRepository {
  TaskRepository(this._database);

  final AppDatabase _database;
  Database get db => _database.db;
  final StreamController<void> _changes = StreamController.broadcast();

  Stream<void> get changes => _changes.stream;
  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<void> insert(DownloadTask t, {DatabaseExecutor? executor}) async {
    await (executor ?? db).insert('tasks', t.toRow(), conflictAlgorithm: ConflictAlgorithm.replace);
    if (executor == null) _notify();
  }

  /// Call after a transaction that used [insert] with an executor.
  void notifyChanged() => _notify();

  Future<void> update(DownloadTask t) async {
    await db.update('tasks', t.toRow(), where: 'id = ?', whereArgs: [t.id]);
    _notify();
  }

  Future<DownloadTask?> byId(String id) async {
    final rows = await db.query('tasks', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : DownloadTask.fromRow(rows.first);
  }

  Future<List<DownloadTask>> all() async =>
      (await db.query('tasks', orderBy: 'created_at DESC')).map(DownloadTask.fromRow).toList();

  Future<List<DownloadTask>> byStatuses(List<DownloadStatus> statuses) async {
    final marks = List.filled(statuses.length, '?').join(',');
    final rows = await db.query('tasks',
        where: 'status IN ($marks)', whereArgs: statuses.map((s) => s.name).toList(), orderBy: 'created_at ASC');
    return rows.map(DownloadTask.fromRow).toList();
  }

  Future<void> delete(String id) async {
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    _notify();
  }

  Future<int> clearFinished() async {
    final n = await db.delete('tasks', where: 'status IN (?, ?)', whereArgs: ['completed', 'cancelled']);
    _notify();
    return n;
  }

  void dispose() => _changes.close();
}
