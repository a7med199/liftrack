import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/program.dart';
import '../../providers/app_provider.dart';

class Step4Exercises extends StatefulWidget {
  final List<ProgramDay> days;
  final void Function(List<ProgramDay>) onFinish;
  final VoidCallback onBack;

  const Step4Exercises({
    super.key,
    required this.days,
    required this.onFinish,
    required this.onBack,
  });

  @override
  State<Step4Exercises> createState() => _Step4ExercisesState();
}

class _Step4ExercisesState extends State<Step4Exercises> {
  late List<ProgramDay> _days;
  int _currentDayTypeIndex = 0;

  // Unique day types across all days
  late List<String> _uniqueDayTypes;
  late Map<String, String> _dayTypeSplitMap;

  @override
  void initState() {
    super.initState();
    _days = widget.days.map((d) => d.copyWith()).toList();

    // Build unique day-type list
    final seen = <String>{};
    _uniqueDayTypes = [];
    _dayTypeSplitMap = {};
    for (final d in _days) {
      final key = '${d.split}::${d.dayType}';
      if (!seen.contains(key)) {
        seen.add(key);
        _uniqueDayTypes.add(d.dayType);
        _dayTypeSplitMap[d.dayType] = d.split;
      }
    }
  }

  bool get _isLastDayType => _currentDayTypeIndex == _uniqueDayTypes.length - 1;

  bool _isCurrentDayTypeComplete() {
    final dayType = _uniqueDayTypes[_currentDayTypeIndex];
    final split = _dayTypeSplitMap[dayType]!;
    final muscleGroups = TrainingSplit.muscleGroupsForDayType(split, dayType);
    for (final day in _days.where((d) => d.dayType == dayType)) {
      for (final muscle in muscleGroups) {
        if (day.exerciseIdsByMuscle[muscle]?.isEmpty ?? true) return false;
      }
      break; // All days of same type share exercises
    }
    return true;
  }

  void _toggleExercise(String dayType, String muscle, String exerciseId) {
    setState(() {
      for (int i = 0; i < _days.length; i++) {
        if (_days[i].dayType == dayType) {
          final map = Map<String, List<String>>.from(_days[i].exerciseIdsByMuscle);
          final list = List<String>.from(map[muscle] ?? []);
          if (list.contains(exerciseId)) {
            list.remove(exerciseId);
          } else {
            list.add(exerciseId);
          }
          map[muscle] = list;
          _days[i] = _days[i].copyWith(exerciseIdsByMuscle: map);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final exercisesByMuscle = appProvider.exercisesByMuscle;
    final dayType = _uniqueDayTypes[_currentDayTypeIndex];
    final split = _dayTypeSplitMap[dayType]!;
    final muscleGroups = TrainingSplit.muscleGroupsForDayType(split, dayType);

    // Get selected exercises for current day type
    final selectedByMuscle = <String, Set<String>>{};
    for (final day in _days.where((d) => d.dayType == dayType)) {
      for (final muscle in muscleGroups) {
        selectedByMuscle[muscle] =
            Set<String>.from(day.exerciseIdsByMuscle[muscle] ?? []);
      }
      break;
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text('STEP 4', style: AppTheme.sectionHeader),
          const SizedBox(height: 8),
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Assign exercises',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Select at least 1 exercise per muscle group for each day type.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          // Day type tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _uniqueDayTypes.asMap().entries.map((e) {
                final isActive = e.key == _currentDayTypeIndex;
                return GestureDetector(
                  onTap: () => setState(() => _currentDayTypeIndex = e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.accent : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isActive
                            ? AppColors.accent
                            : AppColors.cardBorder,
                      ),
                    ),
                    child: Text(
                      e.value.toUpperCase(),
                      style: TextStyle(
                        color: isActive
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: muscleGroups.length,
              itemBuilder: (context, mi) {
                final muscle = muscleGroups[mi];
                final exercises = exercisesByMuscle[muscle] ?? [];
                final selected = selectedByMuscle[muscle] ?? {};
                final hasSelection = selected.isNotEmpty;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          muscle.toUpperCase(),
                          style: AppTheme.sectionHeader,
                        ),
                        const SizedBox(width: 8),
                        if (!hasSelection)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'REQUIRED',
                              style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        if (hasSelection)
                          Text(
                            '${selected.length} selected',
                            style: const TextStyle(
                              color: AppColors.success,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: exercises.map((ex) {
                        final isSel = selected.contains(ex.id);
                        return GestureDetector(
                          onTap: () =>
                              _toggleExercise(dayType, muscle, ex.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 100),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? AppColors.accent.withValues(alpha: 0.15)
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSel
                                    ? AppColors.accent
                                    : AppColors.cardBorder,
                                width: isSel ? 1.5 : 1,
                              ),
                            ),
                            child: Text(
                              ex.name,
                              style: TextStyle(
                                color: isSel
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: isSel
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              OutlinedButton(
                onPressed: widget.onBack,
                child: const Text('BACK'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isCurrentDayTypeComplete()
                      ? () {
                          if (_isLastDayType) {
                            widget.onFinish(_days);
                          } else {
                            setState(() => _currentDayTypeIndex++);
                          }
                        }
                      : null,
                  child: Text(
                    _isLastDayType ? 'FINISH SETUP' : 'NEXT DAY TYPE',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
