import 'package:sqflite/sqflite.dart';

/// Opens the single local SQLite database and owns its schema.
///
/// Tables
/// * `tasks`               – download / conversion queue and history
/// * `library`             – files saved by the app
/// * `credit_state`        – one row: bonus credits + daily free usage
/// * `credit_reservations` – credit reserved per task (reserve → consume/refund)
/// * `credit_ledger`       – append-only history of earned/used/refunded credits
/// * `kv`                  – app settings (key/value)
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const int schemaVersion = 1;
  static const String fileName = 'mediaconvert.db';

  /// Opens (and migrates) the database. [factory] and [path] are injectable
  /// for tests (`sqflite_common_ffi`, in-memory databases).
  static Future<AppDatabase> open({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final dbPath = path ?? '${await f.getDatabasesPath()}/$fileName';
    final db = await f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) => _migrate(db, 0, version),
        onUpgrade: _migrate,
      ),
    );
    return AppDatabase._(db);
  }

  static Future<void> _migrate(Database db, int from, int to) async {
    final batch = db.batch();
    if (from < 1) {
      batch.execute('''
        CREATE TABLE tasks (
          id TEXT PRIMARY KEY,
          kind TEXT NOT NULL,
          platform TEXT NOT NULL,
          source TEXT NOT NULL,
          title TEXT NOT NULL,
          file_base_name TEXT NOT NULL,
          status TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          media_kind TEXT NOT NULL DEFAULT 'unknown',
          format_id TEXT NOT NULL DEFAULT 'original',
          options_json TEXT,
          thumbnail_url TEXT,
          received_bytes INTEGER NOT NULL DEFAULT 0,
          total_bytes INTEGER,
          error_code TEXT,
          output_uri TEXT,
          output_name TEXT,
          temp_path TEXT,
          attempts INTEGER NOT NULL DEFAULT 0,
          credit_reserved INTEGER NOT NULL DEFAULT 0
        )''');
      batch.execute('CREATE INDEX idx_tasks_status ON tasks(status)');
      batch.execute('''
        CREATE TABLE library (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          uri TEXT NOT NULL UNIQUE,
          display_name TEXT NOT NULL,
          mime_type TEXT NOT NULL,
          kind TEXT NOT NULL,
          platform TEXT NOT NULL,
          size_bytes INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL,
          duration_ms INTEGER,
          source_url TEXT,
          task_id TEXT,
          converted INTEGER NOT NULL DEFAULT 0
        )''');
      batch.execute('''
        CREATE TABLE credit_state (
          id INTEGER PRIMARY KEY CHECK (id = 1),
          bonus_credits INTEGER NOT NULL DEFAULT 0 CHECK (bonus_credits >= 0),
          free_day TEXT NOT NULL DEFAULT '',
          free_used INTEGER NOT NULL DEFAULT 0 CHECK (free_used >= 0)
        )''');
      batch.insert('credit_state', {'id': 1, 'bonus_credits': 0, 'free_day': '', 'free_used': 0});
      batch.execute('''
        CREATE TABLE credit_reservations (
          task_id TEXT PRIMARY KEY,
          source TEXT NOT NULL,
          day TEXT NOT NULL,
          status TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        )''');
      batch.execute('''
        CREATE TABLE credit_ledger (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          type TEXT NOT NULL,
          source TEXT NOT NULL,
          amount INTEGER NOT NULL,
          task_id TEXT,
          reward_nonce TEXT UNIQUE,
          created_at INTEGER NOT NULL
        )''');
      batch.execute('CREATE TABLE kv (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() => db.close();
}
