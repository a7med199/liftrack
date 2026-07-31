import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class Step1Frequency extends StatefulWidget {
  final int initialDays;
  final void Function(int) onNext;
  final VoidCallback onSkip;

  const Step1Frequency({
    super.key,
    required this.initialDays,
    required this.onNext,
    required this.onSkip,
  });

  @override
  State<Step1Frequency> createState() => _Step1FrequencyState();
}

class _Step1FrequencyState extends State<Step1Frequency> {
  late int _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDays;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(
            'STEP 1',
            style: AppTheme.sectionHeader,
          ),
          const SizedBox(height: 8),
          const Text(
            'How many days do you train?',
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
            'Per week, on average.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
          ),
          const SizedBox(height: 40),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(5, (i) {
                  final days = i + 2;
                  final isSelected = days == _selected;
                  return GestureDetector(
                    onTap: () => setState(() => _selected = days),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accent.withValues(alpha: 0.12)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.accent
                              : AppColors.cardBorder,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '$days',
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.accent
                                  : AppColors.textPrimary,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$days DAYS A WEEK',
                                  style: TextStyle(
                                    color: isSelected
                                        ? AppColors.textPrimary
                                        : AppColors.textSecondary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                Text(
                                  _descriptionFor(days),
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12,
                                  ),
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
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => widget.onNext(_selected),
              child: const Text('CONTINUE'),
            ),
          ),
        ],
      ),
    );
  }

  String _descriptionFor(int days) {
    switch (days) {
      case 2: return 'Minimalist — great for beginners';
      case 3: return 'Solid foundation — 3× full body or PPL';
      case 4: return 'Popular choice — upper/lower or PPL+rest';
      case 5: return 'High volume — for experienced lifters';
      case 6: return 'Elite — 6-day bro or PPL × 2';
      default: return '';
    }
  }
}
