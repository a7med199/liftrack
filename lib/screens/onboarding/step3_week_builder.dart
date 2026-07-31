import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/program.dart';

class Step3WeekBuilder extends StatefulWidget {
  final List<ProgramDay> days;
  final String primarySplit;
  final String? secondarySplit;
  final void Function(List<ProgramDay>) onNext;
  final VoidCallback onBack;

  const Step3WeekBuilder({
    super.key,
    required this.days,
    required this.primarySplit,
    required this.secondarySplit,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step3WeekBuilder> createState() => _Step3WeekBuilderState();
}

class _Step3WeekBuilderState extends State<Step3WeekBuilder> {
  late List<ProgramDay> _days;

  @override
  void initState() {
    super.initState();
    _days = List.from(widget.days);
  }

  List<String> _availableTypes() {
    final primary = TrainingSplit.dayTypesFor(widget.primarySplit);
    final secondary = widget.secondarySplit != null
        ? TrainingSplit.dayTypesFor(widget.secondarySplit!)
        : <String>[];
    // A Set dedupes any day type that appears in both splits (e.g. "Legs"
    // showing up in two split types) — without this, the dropdown ends up
    // with two DropdownMenuItems sharing the same value, which Flutter
    // rejects with a "should be exactly one item" assertion.
    return {...primary, ...secondary}.toList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text('STEP 3', style: AppTheme.sectionHeader),
          const SizedBox(height: 8),
          const Text(
            'Build your week',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Override any day\'s session type if needed.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.separated(
              itemCount: _days.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final day = _days[i];
                final types = _availableTypes();
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            'D${day.dayNumber}',
                            style: const TextStyle(
                              color: AppColors.accent,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'DAY ${day.dayNumber}',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              day.dayType,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: day.dayType,
                          dropdownColor: AppColors.surfaceVariant,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.textMuted,
                          ),
                          items: types
                              .map((t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val == null) return;
                            setState(() {
                              final split = TrainingSplit.dayTypesFor(
                                          widget.primarySplit)
                                      .contains(val)
                                  ? widget.primarySplit
                                  : widget.secondarySplit!;
                              _days[i] = ProgramDay(
                                dayNumber: day.dayNumber,
                                dayType: val,
                                split: split,
                                exerciseIdsByMuscle: day.exerciseIdsByMuscle,
                              );
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              OutlinedButton(
                onPressed: widget.onBack,
                child: const Text('BACK'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => widget.onNext(_days),
                  child: const Text('CONTINUE'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
