import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SetPill extends StatelessWidget {
  final int setNumber;
  final double weight;
  final int reps;
  final String unit;
  final VoidCallback onDelete;

  const SetPill({
    super.key,
    required this.setNumber,
    required this.weight,
    required this.reps,
    required this.unit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final weightStr = weight == weight.roundToDouble()
        ? weight.toInt().toString()
        : weight.toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'S$setNumber',
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$weightStr$unit × $reps',
            style: AppTheme.mono(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(
              Icons.close,
              size: 14,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
