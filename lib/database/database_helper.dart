import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/activity.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();

    final path = join(dbPath, 'fitness_tracker.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE activities(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        duration INTEGER NOT NULL,
        calories INTEGER NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  // ---------------- INSERT ----------------

  Future<int> insertActivity(Activity activity) async {
    final db = await database;

    return db.insert(
      'activities',
      activity.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------- READ ----------------

  Future<List<Activity>> getActivities() async {
    final db = await database;

    final result = await db.query(
      'activities',
      orderBy: 'date DESC',
    );

    return result.map((e) => Activity.fromMap(e)).toList();
  }

  // ---------------- UPDATE ----------------

  Future<int> updateActivity(Activity activity) async {
    final db = await database;

    return db.update(
      'activities',
      activity.toMap(),
      where: 'id = ?',
      whereArgs: [activity.id],
    );
  }

  // ---------------- DELETE ----------------

  Future<int> deleteActivity(int id) async {
    final db = await database;

    return db.delete(
      'activities',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---------------- TOTAL CALORIES ----------------

  Future<int> getTotalCalories() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(calories) as total FROM activities',
    );

    return (result.first['total'] as int?) ?? 0;
  }

  // ---------------- TOTAL MINUTES ----------------

  Future<int> getTotalDuration() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(duration) as total FROM activities',
    );

    return (result.first['total'] as int?) ?? 0;
  }

  // ---------------- TOTAL WORKOUTS ----------------

  Future<int> getWorkoutCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as total FROM activities',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}