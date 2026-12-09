import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/responsive.dart';

enum AppNavDestination { today, triage, activity, savings }

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.selected,
    this.onTapToday,
    this.onTapTriage,
    this.onTapActivity,
    this.onTapSavings,
  });

  final AppNavDestination? selected;
  final VoidCallback? onTapToday;
  final VoidCallback? onTapTriage;
  final VoidCallback? onTapActivity;
  final VoidCallback? onTapSavings;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final items = [
      (
        destination: AppNavDestination.today,
        label: 'Today',
        icon: Icons.home_outlined,
        onTap: onTapToday,
      ),
      (
        destination: AppNavDestination.triage,
        label: 'Triage',
        icon: Icons.inbox_outlined,
        onTap: onTapTriage,
      ),
      (
        destination: AppNavDestination.activity,
        label: 'Activity',
        icon: Icons.list_alt_outlined,
        onTap: onTapActivity,
      ),
      (
        destination: AppNavDestination.savings,
        label: 'Savings',
        icon: Icons.bar_chart_outlined,
        onTap: onTapSavings,
      ),
    ];

    return Container(
      height: scale * 68.049,
      decoration: BoxDecoration(
        color: AppColors.cream,
        border: Border(top: BorderSide(color: AppColors.border.withAlpha(150))),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: InkWell(
                onTap: item.destination == selected ? null : item.onTap,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: scale *
                          (item.destination == selected ? 43.903 : 38.415),
                      height: scale * 25.244,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: item.destination == selected
                            ? AppColors.tealTint
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Icon(
                        item.icon,
                        size: scale * 17,
                        color: item.destination == selected
                            ? AppColors.teal
                            : AppColors.muted,
                      ),
                    ),
                    SizedBox(height: scale * 3),
                    Text(
                      item.label,
                      maxLines: 1,
                      style: AppTypography.caption.copyWith(
                        color: item.destination == selected
                            ? AppColors.navy
                            : AppColors.muted,
                        fontSize: 9,
                        fontWeight: item.destination == selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
