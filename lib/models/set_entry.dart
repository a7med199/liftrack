class SetEntry {
  final String id;
  final String sessionId;
  final double weight;
  final int reps;
  final int setNumber;

  const SetEntry({
    required this.id,
    required this.sessionId,
    required this.weight,
    required this.reps,
    required this.setNumber,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'sessionId': sessionId,
        'weight': weight,
        'reps': reps,
        'setNumber': setNumber,
      };

  factory SetEntry.fromMap(Map<String, dynamic> map) => SetEntry(
        id: map['id'] as String,
        sessionId: map['sessionId'] as String,
        weight: (map['weight'] as num).toDouble(),
        reps: map['reps'] as int,
        setNumber: map['setNumber'] as int,
      );

  double get volume => weight * reps;
}
