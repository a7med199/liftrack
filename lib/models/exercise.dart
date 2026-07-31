class MuscleGroup {
  static const String chest = 'Chest';
  static const String back = 'Back';
  static const String shoulders = 'Shoulders';
  static const String biceps = 'Biceps';
  static const String triceps = 'Triceps';
  static const String legs = 'Legs';
  static const String core = 'Core';
  static const String olympic = 'Olympic / Full Body';
  static const String cardio = 'Cardio';

  static const List<String> all = [
    chest, back, shoulders, biceps, triceps, legs, core, olympic, cardio
  ];
}

class Exercise {
  final String id;
  final String name;
  final String muscleGroup;
  final bool isCustom;

  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    this.isCustom = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'muscleGroup': muscleGroup,
        'isCustom': isCustom ? 1 : 0,
      };

  factory Exercise.fromMap(Map<String, dynamic> map) => Exercise(
        id: map['id'] as String,
        name: map['name'] as String,
        muscleGroup: map['muscleGroup'] as String,
        isCustom: (map['isCustom'] as int) == 1,
      );

  Exercise copyWith({
    String? id,
    String? name,
    String? muscleGroup,
    bool? isCustom,
  }) =>
      Exercise(
        id: id ?? this.id,
        name: name ?? this.name,
        muscleGroup: muscleGroup ?? this.muscleGroup,
        isCustom: isCustom ?? this.isCustom,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Exercise && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
