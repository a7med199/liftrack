# IRON.LOG — Flutter Gym Tracking App

A dark, bold, minimal gym workout tracker for Android (and iOS), built with Flutter.

## Features

- **Exercise Library** — 90+ built-in exercises across 9 muscle groups + custom exercises
- **Training Split Wizard** — 4-step onboarding to build a weekly program (Upper/Lower, PPL, Arnold, Anterior/Posterior, Pro Split)
- **Daily Logging** — Program-driven day chips, logging card with a red "weight plate" add button, PR detection
- **History** — All sessions grouped by date, with inline set details
- **Exercise Progress Charts** — Bar chart of top-set weight across last 8 sessions
- **kg / lbs toggle** — Persisted across sessions
- **Fully offline** — All data stored locally via SQLite

## Tech Stack

- Flutter 3.x + Dart
- `sqflite` — local SQLite database
- `provider` — state management
- `fl_chart` — progress bar charts
- `google_fonts` — Inter + Roboto Mono typography
- `shared_preferences` — settings persistence
- `uuid` — unique IDs

## Getting Started

### Prerequisites

- Flutter SDK ≥ 3.0.0 ([install](https://flutter.dev/docs/get-started/install))
- Android Studio or VS Code with Flutter plugin

### Run

```bash
cd iron_log
flutter pub get
flutter run
```

### Build APK

```bash
flutter build apk --release
```
The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

## Project Structure

```
lib/
├── main.dart                    # App entry point + routing
├── theme/
│   └── app_theme.dart           # Dark theme, colors, typography
├── models/
│   ├── exercise.dart            # Exercise + MuscleGroup constants
│   ├── set_entry.dart           # Individual set (weight, reps)
│   ├── workout_session.dart     # Session (exercise + sets + date)
│   └── program.dart             # TrainingSplit, ProgramDay, UserProgram
├── database/
│   └── database_helper.dart     # SQLite CRUD via sqflite
├── providers/
│   └── app_provider.dart        # Central ChangeNotifier state
├── constants/
│   └── exercise_data.dart       # Built-in exercise seed data
├── screens/
│   ├── main_screen.dart         # Bottom nav + header
│   ├── log_screen.dart          # Log tab + logging bottom sheet
│   ├── exercises_screen.dart    # Exercise library + detail + chart
│   ├── history_screen.dart      # History grouped by date
│   └── onboarding/
│       ├── onboarding_screen.dart
│       ├── step1_frequency.dart
│       ├── step2_split.dart
│       ├── step3_week_builder.dart
│       └── step4_exercises.dart
└── widgets/
    ├── plate_button.dart         # Circular red "weight plate" button
    ├── set_pill.dart             # Set chip with weight×reps + delete
    └── muscle_group_chip.dart    # Filter chip for muscle categories
```

## Design

- **Background:** `#0A0A0B` (near-black)
- **Surface:** `#17171A` / `#1F1F23`
- **Accent:** `#E8283F` (vivid red)
- **Numbers:** Roboto Mono for that digital scoreboard feel
- **Headers:** Inter Bold, uppercase, wide letter-spacing
