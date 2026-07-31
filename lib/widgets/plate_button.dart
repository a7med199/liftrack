import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PlateButton extends StatelessWidget {
  final VoidCallback onPressed;
  final double size;

  const PlateButton({
    super.key,
    required this.onPressed,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.accent,
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.4),
              blurRadius: 16,
              spreadRadius: 2,
            ),
          ],
          border: Border.all(color: Colors.white.withValues(alpha: 0.15), width: 3),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer ring (weight plate visual)
            Container(
              width: size - 12,
              height: size - 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                  width: 2,
                ),
              ),
            ),
            Icon(
              Icons.add,
              color: Colors.white,
              size: size * 0.45,
              weight: 700,
            ),
          ],
        ),
      ),
    );
  }
}
