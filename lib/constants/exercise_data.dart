import 'package:uuid/uuid.dart';
import '../models/exercise.dart';

const _uuid = Uuid();

List<Exercise> buildDefaultExercises() {
  return [
    // --- CHEST ---
    Exercise(id: _uuid.v4(), name: 'Barbell chest Press', muscleGroup: MuscleGroup.chest),
    Exercise(id: _uuid.v4(), name: 'Dumbbell chest Press', muscleGroup: MuscleGroup.chest),
    Exercise(id: _uuid.v4(), name: 'Incline Barbell Press', muscleGroup: MuscleGroup.chest),
    Exercise(id: _uuid.v4(), name: 'Incline Dumbbell Press', muscleGroup: MuscleGroup.chest),
    Exercise(id: _uuid.v4(), name: 'Decline Bench Press', muscleGroup: MuscleGroup.chest),
    Exercise(id: _uuid.v4(), name: 'Dumbbell Fly', muscleGroup: MuscleGroup.chest),
    Exercise(id: _uuid.v4(), name: 'Cable Crossover', muscleGroup: MuscleGroup.chest),
    Exercise(id: _uuid.v4(), name: 'Chest Dips', muscleGroup: MuscleGroup.chest),
    Exercise(id: _uuid.v4(), name: 'Push-Ups', muscleGroup: MuscleGroup.chest),
    Exercise(id: _uuid.v4(), name: 'Machine Chest Press', muscleGroup: MuscleGroup.chest),
    Exercise(id: _uuid.v4(), name: 'Pec Deck', muscleGroup: MuscleGroup.chest),
    Exercise(id: _uuid.v4(), name: 'Svend Press', muscleGroup: MuscleGroup.chest),

    // --- BACK ---
    Exercise(id: _uuid.v4(), name: 'Conventional Deadlift', muscleGroup: MuscleGroup.back),
    Exercise(id: _uuid.v4(), name: 'Sumo Deadlift', muscleGroup: MuscleGroup.back),
    Exercise(id: _uuid.v4(), name: 'Pull-Ups', muscleGroup: MuscleGroup.back),
    Exercise(id: _uuid.v4(), name: 'Chin-Ups', muscleGroup: MuscleGroup.back),
    Exercise(id: _uuid.v4(), name: 'Barbell Row', muscleGroup: MuscleGroup.back),
    Exercise(id: _uuid.v4(), name: 'Dumbbell Row', muscleGroup: MuscleGroup.back),
    Exercise(id: _uuid.v4(), name: 'Cable Row', muscleGroup: MuscleGroup.back),
    Exercise(id: _uuid.v4(), name: 'Lat Pulldown', muscleGroup: MuscleGroup.back),
    Exercise(id: _uuid.v4(), name: 'T-Bar Row', muscleGroup: MuscleGroup.back),
    Exercise(id: _uuid.v4(), name: 'Face Pulls', muscleGroup: MuscleGroup.back),
    Exercise(id: _uuid.v4(), name: 'Meadows Row', muscleGroup: MuscleGroup.back),
    Exercise(id: _uuid.v4(), name: 'Rack Pull', muscleGroup: MuscleGroup.back),
    Exercise(id: _uuid.v4(), name: 'Straight-Arm Pulldown', muscleGroup: MuscleGroup.back),

    // --- SHOULDERS ---
    Exercise(id: _uuid.v4(), name: 'Barbell Overhead Press', muscleGroup: MuscleGroup.shoulders),
    Exercise(id: _uuid.v4(), name: 'Dumbbell Shoulder Press', muscleGroup: MuscleGroup.shoulders),
    Exercise(id: _uuid.v4(), name: 'Lateral Raises', muscleGroup: MuscleGroup.shoulders),
    Exercise(id: _uuid.v4(), name: 'Front Raises', muscleGroup: MuscleGroup.shoulders),
    Exercise(id: _uuid.v4(), name: 'Rear Delt Flye', muscleGroup: MuscleGroup.shoulders),
    Exercise(id: _uuid.v4(), name: 'Arnold Press', muscleGroup: MuscleGroup.shoulders),
    Exercise(id: _uuid.v4(), name: 'Upright Row', muscleGroup: MuscleGroup.shoulders),
    Exercise(id: _uuid.v4(), name: 'Barbell Shrug', muscleGroup: MuscleGroup.shoulders),
    Exercise(id: _uuid.v4(), name: 'Dumbbell Shrug', muscleGroup: MuscleGroup.shoulders),
    Exercise(id: _uuid.v4(), name: 'Machine Shoulder Press', muscleGroup: MuscleGroup.shoulders),
    Exercise(id: _uuid.v4(), name: 'Cable Lateral Raise', muscleGroup: MuscleGroup.shoulders),

    // --- BICEPS ---
    Exercise(id: _uuid.v4(), name: 'Barbell Curl', muscleGroup: MuscleGroup.biceps),
    Exercise(id: _uuid.v4(), name: 'Dumbbell Curl', muscleGroup: MuscleGroup.biceps),
    Exercise(id: _uuid.v4(), name: 'Hammer Curl', muscleGroup: MuscleGroup.biceps),
    Exercise(id: _uuid.v4(), name: 'Preacher Curl', muscleGroup: MuscleGroup.biceps),
    Exercise(id: _uuid.v4(), name: 'Cable Curl', muscleGroup: MuscleGroup.biceps),
    Exercise(id: _uuid.v4(), name: 'Concentration Curl', muscleGroup: MuscleGroup.biceps),
    Exercise(id: _uuid.v4(), name: 'Incline Dumbbell Curl', muscleGroup: MuscleGroup.biceps),
    Exercise(id: _uuid.v4(), name: 'Spider Curl', muscleGroup: MuscleGroup.biceps),
    Exercise(id: _uuid.v4(), name: 'EZ-Bar Curl', muscleGroup: MuscleGroup.biceps),

    // --- TRICEPS ---
    Exercise(id: _uuid.v4(), name: 'Tricep Pushdown (Cable)', muscleGroup: MuscleGroup.triceps),
    Exercise(id: _uuid.v4(), name: 'Skull Crushers', muscleGroup: MuscleGroup.triceps),
    Exercise(id: _uuid.v4(), name: 'Close-Grip Bench Press', muscleGroup: MuscleGroup.triceps),
    Exercise(id: _uuid.v4(), name: 'Overhead Tricep Extension', muscleGroup: MuscleGroup.triceps),
    Exercise(id: _uuid.v4(), name: 'Tricep Dips', muscleGroup: MuscleGroup.triceps),
    Exercise(id: _uuid.v4(), name: 'Diamond Push-Ups', muscleGroup: MuscleGroup.triceps),
    Exercise(id: _uuid.v4(), name: 'Rope Pushdown', muscleGroup: MuscleGroup.triceps),
    Exercise(id: _uuid.v4(), name: 'Kickbacks', muscleGroup: MuscleGroup.triceps),
    Exercise(id: _uuid.v4(), name: 'Single-Arm Cable Pushdown', muscleGroup: MuscleGroup.triceps),

    // --- LEGS ---
    Exercise(id: _uuid.v4(), name: 'Back Squat', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Front Squat', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Leg Press', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Romanian Deadlift', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Lunges', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Bulgarian Split Squat', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Leg Extension', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Leg Curl', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Standing Calf Raise', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Seated Calf Raise', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Hip Thrust', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Goblet Squat', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Hack Squat', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Step-Ups', muscleGroup: MuscleGroup.legs),
    Exercise(id: _uuid.v4(), name: 'Glute Kickback', muscleGroup: MuscleGroup.legs),

    // --- CORE ---
    Exercise(id: _uuid.v4(), name: 'Plank', muscleGroup: MuscleGroup.core),
    Exercise(id: _uuid.v4(), name: 'Hanging Leg Raise', muscleGroup: MuscleGroup.core),
    Exercise(id: _uuid.v4(), name: 'Cable Crunch', muscleGroup: MuscleGroup.core),
    Exercise(id: _uuid.v4(), name: 'Ab Wheel Rollout', muscleGroup: MuscleGroup.core),
    Exercise(id: _uuid.v4(), name: 'Russian Twist', muscleGroup: MuscleGroup.core),
    Exercise(id: _uuid.v4(), name: 'Decline Sit-Up', muscleGroup: MuscleGroup.core),
    Exercise(id: _uuid.v4(), name: 'Side Plank', muscleGroup: MuscleGroup.core),
    Exercise(id: _uuid.v4(), name: 'Leg Raises', muscleGroup: MuscleGroup.core),
    Exercise(id: _uuid.v4(), name: 'Dragon Flag', muscleGroup: MuscleGroup.core),
    Exercise(id: _uuid.v4(), name: 'Bicycle Crunches', muscleGroup: MuscleGroup.core),

    // --- OLYMPIC / FULL BODY ---
    Exercise(id: _uuid.v4(), name: 'Clean & Jerk', muscleGroup: MuscleGroup.olympic),
    Exercise(id: _uuid.v4(), name: 'Snatch', muscleGroup: MuscleGroup.olympic),
    Exercise(id: _uuid.v4(), name: 'Power Clean', muscleGroup: MuscleGroup.olympic),
    Exercise(id: _uuid.v4(), name: 'Kettlebell Swing', muscleGroup: MuscleGroup.olympic),
    Exercise(id: _uuid.v4(), name: "Farmer's Carry", muscleGroup: MuscleGroup.olympic),
    Exercise(id: _uuid.v4(), name: 'Thruster', muscleGroup: MuscleGroup.olympic),
    Exercise(id: _uuid.v4(), name: 'Box Jump', muscleGroup: MuscleGroup.olympic),
    Exercise(id: _uuid.v4(), name: 'Battle Ropes', muscleGroup: MuscleGroup.olympic),
    Exercise(id: _uuid.v4(), name: 'Turkish Get-Up', muscleGroup: MuscleGroup.olympic),
    Exercise(id: _uuid.v4(), name: 'Wall Ball', muscleGroup: MuscleGroup.olympic),

    // --- CARDIO ---
    Exercise(id: _uuid.v4(), name: 'Treadmill', muscleGroup: MuscleGroup.cardio),
    Exercise(id: _uuid.v4(), name: 'Rowing Machine', muscleGroup: MuscleGroup.cardio),
    Exercise(id: _uuid.v4(), name: 'Stationary Bike', muscleGroup: MuscleGroup.cardio),
    Exercise(id: _uuid.v4(), name: 'Elliptical', muscleGroup: MuscleGroup.cardio),
    Exercise(id: _uuid.v4(), name: 'Jump Rope', muscleGroup: MuscleGroup.cardio),
    Exercise(id: _uuid.v4(), name: 'Stair Climber', muscleGroup: MuscleGroup.cardio),
    Exercise(id: _uuid.v4(), name: 'Ski Erg', muscleGroup: MuscleGroup.cardio),
    Exercise(id: _uuid.v4(), name: 'Swimming', muscleGroup: MuscleGroup.cardio),
  ];
}
