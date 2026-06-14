import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/mood_entry.dart';
import '../models/journal_entry.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'mindease.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE moods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mood TEXT NOT NULL,
        note TEXT NOT NULL,
        dateTime TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE journal (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entry TEXT NOT NULL,
        dateTime TEXT NOT NULL
      )
    ''');
  }

  // ─── Mood CRUD ───────────────────────────────────────────────────────────────

  Future<int> insertMood(MoodEntry mood) async {
    final db = await database;
    return await db.insert('moods', mood.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<MoodEntry>> getAllMoods() async {
    final db = await database;
    final maps = await db.query('moods', orderBy: 'dateTime DESC');
    return maps.map((m) => MoodEntry.fromMap(m)).toList();
  }

  Future<int> deleteMood(int id) async {
    final db = await database;
    return await db.delete('moods', where: 'id = ?', whereArgs: [id]);
  }

  // ─── Journal CRUD ────────────────────────────────────────────────────────────

  Future<int> insertJournal(JournalEntry entry) async {
    final db = await database;
    return await db.insert('journal', entry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<JournalEntry>> getAllJournalEntries() async {
    final db = await database;
    final maps = await db.query('journal', orderBy: 'dateTime DESC');
    return maps.map((m) => JournalEntry.fromMap(m)).toList();
  }

  Future<int> deleteJournal(int id) async {
    final db = await database;
    return await db.delete('journal', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateJournal(JournalEntry entry) async {
    final db = await database;
    return await db.update('journal', entry.toMap(),
        where: 'id = ?', whereArgs: [entry.id]);
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
