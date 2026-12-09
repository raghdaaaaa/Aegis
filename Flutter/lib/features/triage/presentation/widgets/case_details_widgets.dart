import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';

import 'triage_shared_widgets.dart';

enum CaseDetailsTab { why, costs, cardHistory }

class CaseDetailsTopBar extends StatelessWidget {
  const CaseDetailsTopBar({
    required this.title,
    required this.statusLabel,
    required this.onBack,
  });

  final String title;
  final String? statusLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final tone = statusLabel == 'Verify' ? TriageTone.amber : TriageTone.red;

    return Row(
      children: [
        TriageIconButton(
          icon: Icons.chevron_left_rounded,
          tooltip: 'Back',
          onPressed: onBack,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.title.copyWith(
              fontSize: 16.5,
              letterSpacing: -0.2,
            ),
          ),
        ),
        if (statusLabel != null) ...[
          const SizedBox(width: 8),
          TriageStatusPill(
            label: statusLabel!,
            tone: tone,
            horizontalPadding: 11,
            verticalPadding: 5,
            fontSize: 11,
          ),
        ],
      ],
    );
  }
}

class SegmentedCaseTabs extends StatelessWidget {
  const SegmentedCaseTabs({
    required this.selectedTab,
    required this.onChanged,
  });

  final CaseDetailsTab selectedTab;
  final ValueChanged<CaseDetailsTab> onChanged;

  @override
  Widget build(BuildContext context) {
    const tabs = [
      (tab: CaseDetailsTab.why, label: 'Why'),
      (tab: CaseDetailsTab.costs, label: 'Costs'),
      (tab: CaseDetailsTab.cardHistory, label: 'Card history'),
    ];

    return Container(
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        color: AppColors.warm,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Row(
        children: [
          for (final entry in tabs)
            Expanded(
              child: Semantics(
                button: true,
                selected: selectedTab == entry.tab,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(entry.tab),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 6,
                    ),
                    decoration: BoxDecoration(
                      color: selectedTab == entry.tab
                          ? AppColors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadii.sm - 3),
                      boxShadow: selectedTab == entry.tab
                          ? [
                              BoxShadow(
                                color: AppColors.navy.withAlpha(10),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        entry.label,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: AppTypography.label.copyWith(
                          color: selectedTab == entry.tab
                              ? AppColors.navy
                              : AppColors.muted,
                          fontSize: 12,
                          fontWeight: selectedTab == entry.tab
                              ? FontWeight.w700
                              : FontWeight.w600,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
