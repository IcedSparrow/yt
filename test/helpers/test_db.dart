import 'dart:io';

import 'package:mediaconvert/core/database/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Real SQLite (via FFI) in a temporary file, so tests can close and reopen
/// the database to verify persistence "after an app restart".
class TestDb {
  TestDb._(this.dir);
  final Directory dir;
  String get path => '${dir.path}/test.db';

  static Future<TestDb> create() async {
    sqfliteFfiInit();
    return TestDb._(await Directory.systemTemp.createTemp('mc_db_'));
  }

  Future<AppDatabase> open() => AppDatabase.open(factory: databaseFactoryFfi, path: path);

  Future<void> dispose() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}
