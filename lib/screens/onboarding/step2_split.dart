import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/program.dart';

class Step2Split extends StatefulWidget {
  final int daysPerWeek;
  final String initialPrimary;
  final String? initialSecondary;
  final bool initialCombine;
  final void Function(String primary, String? secondary, bool combine) onNext;
  final VoidCallback onBack;

  const Step2Split({
    super.key,
    required this.daysPerWeek,
    required this.initialPrimary,
    required this.initialSecondary,
    required this.initialCombine,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step2Split> createState() => _Step2SplitState();
}

class _Step2SplitState extends State<Step2Split> {
  late String _primary;
  String? _secondary;
  late bool _combine;

  @override
  void initState() {
    super.initState();
    _primary = widget.initialPrimary;
    _secondary = widget.initialSecondary;
    _combine = widget.initialCombine;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text('STEP 2', style: AppTheme.sectionHeader),
          const SizedBox(height: 8),
          const Text(
            'Choose your\ntraining split',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'How do you structure your training week?',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
          ),
          const SizedBox(height: 24),
          ...TrainingSplit.all.map((split) {
            final isSelected = split == _primary;
            return GestureDetector(
              onTap: () => setState(() => _primary = split),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.accent.withValues(alpha: 0.1)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.accent : AppColors.cardBorder,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            split.toUpperCase(),
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.textPrimary
                                  : AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            TrainingSplit.descriptionFor(split),
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: TrainingSplit.dayTypesFor(split)
                                .map((dt) => Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.accent.withValues(alpha: 0.2)
                                            : AppColors.surfaceVariant,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        dt,
                                        style: TextStyle(
                                          color: isSelected
                                              ? AppColors.accent
                                              : AppColors.textSecondary,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle,
                          color: AppColors.accent, size: 20),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          // Combine toggle
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'COMBINE WITH SECOND SPLIT',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Mix two split types across your ${widget.daysPerWeek} days',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _combine,
                      onChanged: (v) => setState(() {
                        _combine = v;
                        if (!v) _secondary = null;
                      }),
                      activeColor: AppColors.accent,
                    ),
                  ],
                ),
                if (_combine) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'SECOND SPLIT',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TrainingSplit.all
                        .where((s) => s != _primary)
                        .map((s) {
                      final sel = s == _secondary;
                      return GestureDetector(
                        onTap: () => setState(() => _secondary = s),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: sel
                                ? AppColors.accent
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color:
                                  sel ? AppColors.accent : AppColors.cardBorder,
                            ),
                          ),
                          child: Text(
                            s,
                            style: TextStyle(
                              color: sel
                                  ? Colors.white
                                  : AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              OutlinedButton(
                onPressed: widget.onBack,
                child: const Text('BACK'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => widget.onNext(
                    _primary,
                    _combine ? _secondary : null,
                    _combine,
                  ),
                  child: const Text('CONTINUE'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
