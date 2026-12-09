import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('sqflite is not supported on web');
    }
    _database ??= await _initDatabase();
    return _database!;
  }

  bool get isAvailable => !kIsWeb;

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'metronome_pro.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE practice_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        durationSeconds INTEGER NOT NULL,
        bpm INTEGER NOT NULL,
        instrument TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE setlists (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        songsJson TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // Create indexes for common queries
    await db.execute('''
      CREATE INDEX idx_practice_date ON practice_sessions(date)
    ''');
  }

  // Practice Sessions
  Future<int> insertPracticeSession(Map<String, dynamic> session) async {
    final db = await database;
    return await db.insert('practice_sessions', session);
  }

  Future<List<Map<String, dynamic>>> getPracticeSessions({
    DateTime? from,
    DateTime? to,
  }) async {
    final db = await database;
    String where = '';
    List<dynamic> args = [];

    if (from != null) {
      where = 'date >= ?';
      args.add(from.toIso8601String());
    }
    if (to != null) {
      where += where.isEmpty ? 'date <= ?' : ' AND date <= ?';
      args.add(to.toIso8601String());
    }

    return await db.query(
      'practice_sessions',
      where: where.isEmpty ? null : where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date DESC',
    );
  }

  Future<double> getTotalPracticeHours() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(durationSeconds), 0) as total FROM practice_sessions',
    );
    final totalSeconds = (result.first['total'] as num?)?.toDouble() ?? 0;
    return totalSeconds / 3600.0;
  }

  Future<int> getCurrentStreak() async {
    final db = await database;
    final sessions = await db.rawQuery('''
      SELECT DISTINCT date(date) as practiceDate
      FROM practice_sessions
      ORDER BY practiceDate DESC
    ''');

    if (sessions.isEmpty) return 0;

    int streak = 0;
    DateTime checkDate = DateTime.now();

    for (final session in sessions) {
      final sessionDate = DateTime.parse(session['practiceDate'] as String);
      final diff = checkDate.difference(sessionDate).inDays;

      if (diff <= 1) {
        streak++;
        checkDate = sessionDate;
      } else {
        break;
      }
    }

    return streak;
  }

  // Setlists
  Future<void> saveSetlist(Map<String, dynamic> setlist) async {
    final db = await database;
    await db.insert(
      'setlists',
      setlist,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getSetlists() async {
    final db = await database;
    return await db.query('setlists', orderBy: 'updatedAt DESC');
  }

  Future<void> deleteSetlist(String id) async {
    final db = await database;
    await db.delete('setlists', where: 'id = ?', whereArgs: [id]);
  }

  // Settings
  Future<void> saveSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final results = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (results.isEmpty) return null;
    return results.first['value'] as String;
  }
}
