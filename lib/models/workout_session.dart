import 'set_entry.dart';

class WorkoutSession {
  final String id;
  final String exerciseId;
  final String exerciseName;
  final String muscleGroup;
  final DateTime date;
  final List<SetEntry> sets;

  const WorkoutSession({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.muscleGroup,
    required this.date,
    required this.sets,
  });

  SetEntry? get topSet {
    if (sets.isEmpty) return null;
    return sets.reduce((a, b) => a.weight > b.weight ? a : b);
  }

  double get maxWeight {
    if (sets.isEmpty) return 0;
    return sets.map((s) => s.weight).reduce((a, b) => a > b ? a : b);
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'exerciseId': exerciseId,
        'exerciseName': exerciseName,
        'muscleGroup': muscleGroup,
        'date': date.toIso8601String(),
      };

  factory WorkoutSession.fromMap(Map<String, dynamic> map, List<SetEntry> sets) =>
      WorkoutSession(
        id: map['id'] as String,
        exerciseId: map['exerciseId'] as String,
        exerciseName: map['exerciseName'] as String,
        muscleGroup: map['muscleGroup'] as String,
        date: DateTime.parse(map['date'] as String),
        sets: sets,
      );
}
