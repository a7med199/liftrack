class TrainingSplit {
  static const String upperLower = 'Upper / Lower';
  static const String pushPullLegs = 'Push / Pull / Legs';
  static const String arnoldSplit = 'Arnold Split';
  static const String anteriorPosterior = 'Anterior / Posterior';
  static const String proSplit = 'Pro Split';

  static const List<String> all = [
    upperLower,
    pushPullLegs,
    arnoldSplit,
    anteriorPosterior,
    proSplit,
  ];

  static List<String> dayTypesFor(String split) {
    switch (split) {
      case upperLower:
        return ['Upper', 'Lower'];
      case pushPullLegs:
        return ['Push', 'Pull', 'Legs'];
      case arnoldSplit:
        return ['Chest & Back', 'Shoulders & Arms', 'Legs'];
      case anteriorPosterior:
        return ['Anterior', 'Posterior'];
      case proSplit:
        return ['Chest', 'Back', 'Shoulders', 'Legs', 'Arms'];
      default:
        return [];
    }
  }

  static List<String> muscleGroupsForDayType(String split, String dayType) {
    final Map<String, Map<String, List<String>>> mapping = {
      upperLower: {
        'Upper': ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps'],
        'Lower': ['Legs', 'Core'],
      },
      pushPullLegs: {
        'Push': ['Chest', 'Shoulders', 'Triceps'],
        'Pull': ['Back', 'Biceps'],
        'Legs': ['Legs', 'Core'],
      },
      arnoldSplit: {
        'Chest & Back': ['Chest', 'Back'],
        'Shoulders & Arms': ['Shoulders', 'Biceps', 'Triceps'],
        'Legs': ['Legs', 'Core'],
      },
      anteriorPosterior: {
        'Anterior': ['Chest', 'Shoulders', 'Biceps', 'Core'],
        'Posterior': ['Back', 'Legs', 'Triceps'],
      },
      proSplit: {
        'Chest': ['Chest'],
        'Back': ['Back'],
        'Shoulders': ['Shoulders'],
        'Legs': ['Legs', 'Core'],
        'Arms': ['Biceps', 'Triceps'],
      },
    };
    return mapping[split]?[dayType] ?? [];
  }

  static String descriptionFor(String split) {
    switch (split) {
      case upperLower:
        return 'Upper body & Lower body alternating days';
      case pushPullLegs:
        return 'Push (chest/shoulders/triceps), Pull (back/biceps), Legs';
      case arnoldSplit:
        return 'Chest & Back / Shoulders & Arms / Legs';
      case anteriorPosterior:
        return 'Anterior (front chain) / Posterior (back chain)';
      case proSplit:
        return 'One muscle group focused per day — classic bro split';
      default:
        return '';
    }
  }
}

class ProgramDay {
  final int dayNumber;
  String dayType;
  final String split;
  Map<String, List<String>> exerciseIdsByMuscle;

  ProgramDay({
    required this.dayNumber,
    required this.dayType,
    required this.split,
    Map<String, List<String>>? exerciseIdsByMuscle,
  }) : exerciseIdsByMuscle = exerciseIdsByMuscle ?? {};

  Map<String, dynamic> toMap() => {
        'dayNumber': dayNumber,
        'dayType': dayType,
        'split': split,
        'exerciseIdsByMuscle': exerciseIdsByMuscle.map(
          (k, v) => MapEntry(k, v.join(',')),
        ),
      };

  List<String> get muscleGroups =>
      TrainingSplit.muscleGroupsForDayType(split, dayType);

  List<String> exercisesForMuscle(String muscle) =>
      exerciseIdsByMuscle[muscle] ?? [];

  bool get isComplete {
    for (final muscle in muscleGroups) {
      if (exerciseIdsByMuscle[muscle]?.isEmpty ?? true) return false;
    }
    return true;
  }

  ProgramDay copyWith({
    String? dayType,
    Map<String, List<String>>? exerciseIdsByMuscle,
  }) =>
      ProgramDay(
        dayNumber: dayNumber,
        dayType: dayType ?? this.dayType,
        split: split,
        exerciseIdsByMuscle: exerciseIdsByMuscle ?? Map.from(this.exerciseIdsByMuscle),
      );
}

class UserProgram {
  final int daysPerWeek;
  final String primarySplit;
  final String? secondarySplit;
  final List<ProgramDay> days;
  final DateTime createdAt;

  const UserProgram({
    required this.daysPerWeek,
    required this.primarySplit,
    this.secondarySplit,
    required this.days,
    required this.createdAt,
  });

  UserProgram copyWith({
    int? daysPerWeek,
    String? primarySplit,
    String? secondarySplit,
    List<ProgramDay>? days,
    DateTime? createdAt,
  }) =>
      UserProgram(
        daysPerWeek: daysPerWeek ?? this.daysPerWeek,
        primarySplit: primarySplit ?? this.primarySplit,
        secondarySplit: secondarySplit ?? this.secondarySplit,
        days: days ?? this.days,
        createdAt: createdAt ?? this.createdAt,
      );
}
