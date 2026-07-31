import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import '../models/exercise.dart';
import '../models/set_entry.dart';
import '../models/workout_session.dart';
import '../constants/exercise_data.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;
  static const _uuid = Uuid();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'ironlog.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE exercises (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        muscleGroup TEXT NOT NULL,
        isCustom INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE workout_sessions (
        id TEXT PRIMARY KEY,
        exerciseId TEXT NOT NULL,
        exerciseName TEXT NOT NULL,
        muscleGroup TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE set_entries (
        id TEXT PRIMARY KEY,
        sessionId TEXT NOT NULL,
        weight REAL NOT NULL,
        reps INTEGER NOT NULL,
        setNumber INTEGER NOT NULL,
        FOREIGN KEY (sessionId) REFERENCES workout_sessions(id) ON DELETE CASCADE
      )
    ''');

    // Indexes: every session/set lookup below filters by these columns, so
    // without an index sqlite falls back to a full table scan that gets
    // slower as a user logs more history.
    await db.execute(
        'CREATE INDEX idx_sessions_exerciseId ON workout_sessions(exerciseId)');
    await db.execute(
        'CREATE INDEX idx_sessions_date ON workout_sessions(date)');
    await db.execute(
        'CREATE INDEX idx_set_entries_sessionId ON set_entries(sessionId)');

    // Seed default exercises
    final batch = db.batch();
    for (final ex in buildDefaultExercises()) {
      batch.insert('exercises', ex.toMap());
    }
    await batch.commit(noResult: true);
  }

  // --------------- EXERCISES ---------------

  Future<List<Exercise>> getExercises() async {
    final db = await database;
    final maps = await db.query('exercises', orderBy: 'muscleGroup, name');
    return maps.map(Exercise.fromMap).toList();
  }

  Future<Exercise?> getExercise(String id) async {
    final db = await database;
    final maps = await db.query('exercises', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Exercise.fromMap(maps.first);
  }

  Future<void> insertExercise(Exercise exercise) async {
    final db = await database;
    await db.insert('exercises', exercise.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteExercise(String id) async {
    final db = await database;
    await db.delete('exercises', where: 'id = ?', whereArgs: [id]);
  }

  // --------------- SESSIONS ---------------

  Future<List<WorkoutSession>> getAllSessions() async {
    final db = await database;
    final sessionMaps =
        await db.query('workout_sessions', orderBy: 'date DESC');
    return _hydrateSessions(db, sessionMaps);
  }

  Future<List<WorkoutSession>> getSessionsForExercise(
      String exerciseId) async {
    final db = await database;
    final sessionMaps = await db.query(
      'workout_sessions',
      where: 'exerciseId = ?',
      whereArgs: [exerciseId],
      orderBy: 'date DESC',
    );
    return _hydrateSessions(db, sessionMaps);
  }

  /// Attaches set_entries to a list of session rows using a single batched
  /// query (`sessionId IN (...)`), instead of the previous approach which
  /// issued one extra query per session (N+1) — that meant loading history
  /// got slower the more workouts a user logged.
  Future<List<WorkoutSession>> _hydrateSessions(
      Database db, List<Map<String, Object?>> sessionMaps) async {
    if (sessionMaps.isEmpty) return [];

    final sessionIds = sessionMaps.map((sm) => sm['id'] as String).toList();
    final placeholders = List.filled(sessionIds.length, '?').join(',');
    final setMaps = await db.query(
      'set_entries',
      where: 'sessionId IN ($placeholders)',
      whereArgs: sessionIds,
      orderBy: 'setNumber ASC',
    );

    final setsBySession = <String, List<SetEntry>>{};
    for (final row in setMaps) {
      final entry = SetEntry.fromMap(row);
      setsBySession.putIfAbsent(entry.sessionId, () => []).add(entry);
    }

    return sessionMaps
        .map((sm) => WorkoutSession.fromMap(
            sm, setsBySession[sm['id'] as String] ?? const []))
        .toList();
  }

  Future<WorkoutSession?> getLastSessionForExercise(
      String exerciseId) async {
    final sessions = await getSessionsForExercise(exerciseId);
    if (sessions.isEmpty) return null;
    return sessions.first;
  }

  Future<String> insertSession(WorkoutSession session) async {
    final db = await database;
    await db.insert('workout_sessions', session.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    final batch = db.batch();
    for (final set in session.sets) {
      batch.insert('set_entries', set.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
    return session.id;
  }

  Future<void> deleteSession(String sessionId) async {
    final db = await database;
    await db.delete('workout_sessions',
        where: 'id = ?', whereArgs: [sessionId]);
    await db.delete('set_entries',
        where: 'sessionId = ?', whereArgs: [sessionId]);
  }

  // --------------- PR CHECK ---------------

  /// [currentSessionId] is excluded from the comparison so a session that
  /// was just inserted doesn't count against itself.
  Future<bool> isNewPR(
    String exerciseId,
    double weight, {
    required String currentSessionId,
  }) async {
    final db = await database;
    // A single aggregate query — this used to load every past session and
    // all of its sets into Dart objects just to find one number.
    final result = await db.rawQuery('''
      SELECT MAX(se.weight) as maxWeight
      FROM set_entries se
      INNER JOIN workout_sessions ws ON ws.id = se.sessionId
      WHERE ws.exerciseId = ? AND ws.id != ?
    ''', [exerciseId, currentSessionId]);

    final previousMax = (result.first['maxWeight'] as num?)?.toDouble() ?? 0.0;
    return weight > previousMax && previousMax > 0;
  }

  String generateId() => _uuid.v4();
}
