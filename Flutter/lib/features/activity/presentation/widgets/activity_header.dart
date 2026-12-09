import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_typography.dart';

class ActivityHeader extends StatelessWidget {
  const ActivityHeader({super.key, required this.hasActiveFilters, required this.onFilter, this.title = 'Activity'});
  final bool hasActiveFilters;
  final VoidCallback onFilter;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: Text(title, style: AppTypography.sectionTitle.copyWith(fontSize: 24, height: 1.1))),
      Stack(clipBehavior: Clip.none, children: [
        IconButton(tooltip: 'Filter activity', onPressed: onFilter, icon: const Icon(Icons.tune_rounded, color: AppColors.navy)),
        if (hasActiveFilters) const Positioned(top: 5, right: 5, child: CircleAvatar(radius: 4, backgroundColor: AppColors.navy)),
      ]),
    ]);
  }
}
