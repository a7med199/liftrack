import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import '../database/database_helper.dart';
import '../models/exercise.dart';
import '../models/workout_session.dart';
import '../models/set_entry.dart';
import '../models/program.dart';

class AppProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  static const _uuid = Uuid();

  // State
  List<Exercise> _exercises = [];
  List<WorkoutSession> _sessions = [];
  UserProgram? _program;
  bool _useKg = true;
  bool _hasCompletedOnboarding = false;
  bool _isLoading = true;

  // Getters
  List<Exercise> get exercises => _exercises;
  List<WorkoutSession> get sessions => _sessions;
  UserProgram? get program => _program;
  bool get useKg => _useKg;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get isLoading => _isLoading;
  String get unitLabel => _useKg ? 'kg' : 'lbs';

  Map<String, List<Exercise>> get exercisesByMuscle {
    final map = <String, List<Exercise>>{};
    for (final ex in _exercises) {
      map.putIfAbsent(ex.muscleGroup, () => []).add(ex);
    }
    return map;
  }

  Exercise? exerciseById(String id) {
    try {
      return _exercises.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Most recent session per exercise, built in one O(n) pass since
  /// [_sessions] is already ordered newest-first. Screens that need "the
  /// latest session for exercise X" (e.g. the exercises list) should use
  /// this instead of scanning [_sessions] themselves for every exercise —
  /// that turns an O(exercises × sessions) screen build into O(sessions).
  Map<String, WorkoutSession> get latestSessionByExercise {
    final map = <String, WorkoutSession>{};
    for (final s in _sessions) {
      map.putIfAbsent(s.exerciseId, () => s);
    }
    return map;
  }

  double convertWeight(double weightKg) {
    if (_useKg) return weightKg;
    return double.parse((weightKg * 2.20462).toStringAsFixed(1));
  }

  double toKg(double weight) {
    if (_useKg) return weight;
    return double.parse((weight / 2.20462).toStringAsFixed(2));
  }

  String formatWeight(double weightKg) {
    final w = convertWeight(weightKg);
    return w == w.roundToDouble() ? w.toInt().toString() : w.toStringAsFixed(1);
  }

  // --------------- INIT ---------------

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    _useKg = prefs.getBool('useKg') ?? true;
    _hasCompletedOnboarding = prefs.getBool('onboardingDone') ?? false;

    // Load program
    final programJson = prefs.getString('program');
    if (programJson != null) {
      try {
        _program = _deserializeProgram(jsonDecode(programJson));
      } catch (_) {}
    }

    await _loadExercises();
    await _loadSessions();
    _isLoading = false;
    notifyListeners();
  }

  // --------------- EXERCISES ---------------

  Future<void> _loadExercises() async {
    _exercises = await _db.getExercises();
  }

  Future<void> addCustomExercise(String name, String muscleGroup) async {
    final exercise = Exercise(
      id: _uuid.v4(),
      name: name,
      muscleGroup: muscleGroup,
      isCustom: true,
    );
    await _db.insertExercise(exercise);
    await _loadExercises();
    notifyListeners();
  }

  Future<void> deleteCustomExercise(String id) async {
    await _db.deleteExercise(id);
    await _loadExercises();
    notifyListeners();
  }

  // --------------- SESSIONS ---------------

  Future<void> _loadSessions() async {
    _sessions = await _db.getAllSessions();
  }

  Future<WorkoutSession?> getLastSession(String exerciseId) async {
    return await _db.getLastSessionForExercise(exerciseId);
  }

  Future<List<WorkoutSession>> getExerciseSessions(String exerciseId) async {
    return await _db.getSessionsForExercise(exerciseId);
  }

  /// Returns true if the saved session is a new PR
  Future<bool> saveSession({
    required String exerciseId,
    required String exerciseName,
    required String muscleGroup,
    required List<Map<String, dynamic>> sets, // [{weight, reps}]
  }) async {
    final sessionId = _uuid.v4();
    final setEntries = sets.asMap().entries.map((e) {
      final rawWeight = (e.value['weight'] as num).toDouble();
      return SetEntry(
        id: _uuid.v4(),
        sessionId: sessionId,
        weight: toKg(rawWeight), // Always store in kg
        reps: e.value['reps'] as int,
        setNumber: e.key + 1,
      );
    }).toList();

    final session = WorkoutSession(
      id: sessionId,
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      muscleGroup: muscleGroup,
      date: DateTime.now(),
      sets: setEntries,
    );

    await _db.insertSession(session);
    final maxWeight = setEntries.map((s) => s.weight).fold(0.0, (a, b) => a > b ? a : b);
    final isPR = await _db.isNewPR(exerciseId, maxWeight,
        currentSessionId: sessionId);
    await _loadSessions();
    notifyListeners();
    return isPR;
  }

  Future<void> deleteSession(String sessionId) async {
    await _db.deleteSession(sessionId);
    await _loadSessions();
    notifyListeners();
  }

  // --------------- UNIT TOGGLE ---------------

  Future<void> toggleUnit() async {
    _useKg = !_useKg;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('useKg', _useKg);
    notifyListeners();
  }

  // --------------- PROGRAM ---------------

  Future<void> saveProgram(UserProgram program) async {
    _program = program;
    _hasCompletedOnboarding = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('program', jsonEncode(_serializeProgram(program)));
    await prefs.setBool('onboardingDone', true);
    notifyListeners();
  }

  Future<void> clearProgram() async {
    _program = null;
    _hasCompletedOnboarding = true; // keep as done but no program
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('program');
    await prefs.setBool('onboardingDone', true);
    notifyListeners();
  }

  Future<void> resetOnboarding() async {
    _hasCompletedOnboarding = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboardingDone', false);
    notifyListeners();
  }

  Map<String, dynamic> _serializeProgram(UserProgram p) => {
        'daysPerWeek': p.daysPerWeek,
        'primarySplit': p.primarySplit,
        'secondarySplit': p.secondarySplit,
        'createdAt': p.createdAt.toIso8601String(),
        'days': p.days.map((d) => {
              'dayNumber': d.dayNumber,
              'dayType': d.dayType,
              'split': d.split,
              'exerciseIdsByMuscle': d.exerciseIdsByMuscle,
            }).toList(),
      };

  UserProgram _deserializeProgram(Map<String, dynamic> map) {
    final days = (map['days'] as List).map((d) {
      final rawMap = d['exerciseIdsByMuscle'] as Map<String, dynamic>;
      final exerciseMap = rawMap.map(
        (k, v) => MapEntry(k, List<String>.from(v as List)),
      );
      return ProgramDay(
        dayNumber: d['dayNumber'] as int,
        dayType: d['dayType'] as String,
        split: d['split'] as String,
        exerciseIdsByMuscle: exerciseMap,
      );
    }).toList();
    return UserProgram(
      daysPerWeek: map['daysPerWeek'] as int,
      primarySplit: map['primarySplit'] as String,
      secondarySplit: map['secondarySplit'] as String?,
      days: days,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
