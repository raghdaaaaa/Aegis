import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import '../../data/models/activity_models.dart';

class ActivityTabBar extends StatelessWidget {
  const ActivityTabBar({super.key, required this.selectedTab, required this.onSelect, this.width});
  final ActivityTab selectedTab;
  final ValueChanged<ActivityTab> onSelect;
  final double? width;

  @override
  Widget build(BuildContext context) {
    const tabs = [
      (tab: ActivityTab.all, label: 'All'),
      (tab: ActivityTab.review, label: 'Review'),
      (tab: ActivityTab.verify, label: 'Verify'),
      (tab: ActivityTab.allowed, label: 'Allowed'),
    ];
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(3.5),
        decoration: BoxDecoration(color: AppColors.warm, borderRadius: BorderRadius.circular(AppRadii.sm)),
        child: Row(children: [
          for (final entry in tabs)
            Expanded(child: Semantics(
              button: true,
              selected: selectedTab == entry.tab,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(entry.tab),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding: const EdgeInsets.symmetric(vertical: 7.5, horizontal: 4),
                  decoration: BoxDecoration(
                    color: selectedTab == entry.tab ? AppColors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadii.sm - 3),
                    boxShadow: selectedTab == entry.tab
                        ? [BoxShadow(color: AppColors.navy.withAlpha(10), blurRadius: 6, offset: const Offset(0, 2))]
                        : null,
                  ),
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(
                    entry.label, maxLines: 1, textAlign: TextAlign.center,
                    style: AppTypography.label.copyWith(
                      color: selectedTab == entry.tab ? AppColors.navy : AppColors.muted,
                      fontSize: 11.5,
                      fontWeight: selectedTab == entry.tab ? FontWeight.w700 : FontWeight.w600,
                      letterSpacing: 0,
                    ),
                  )),
                ),
              ),
            )),
        ]),
      ),
    );
  }
}
