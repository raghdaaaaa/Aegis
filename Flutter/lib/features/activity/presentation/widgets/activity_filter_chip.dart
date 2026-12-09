import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_typography.dart';

class ActivityFilterChip extends StatelessWidget {
  const ActivityFilterChip({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(button: true, selected: selected, child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : AppColors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? AppColors.navy : AppColors.border),
        ),
        child: Text(label, style: AppTypography.label.copyWith(color: selected ? AppColors.white : AppColors.navy, fontSize: 12.5, fontWeight: FontWeight.w700, letterSpacing: 0)),
      ),
    ));
  }
}
