import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/widgets/app_card.dart';
import '../../data/models/savings_models.dart';
import '../../../triage/data/models/triage_models.dart';
import '../../../triage/presentation/widgets/triage_shared_widgets.dart';

class PeriodSegmentedControl extends StatelessWidget {
  const PeriodSegmentedControl({
    required this.selected,
    required this.onChanged,
  });

  final SavingsPeriod selected;
  final ValueChanged<SavingsPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    const periods = [
      (period: SavingsPeriod.week, label: 'Week'),
      (period: SavingsPeriod.month, label: 'Month'),
      (period: SavingsPeriod.halfYear, label: 'Jun – Dec 2020'),
    ];

    return Container(
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        color: AppColors.warm,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Row(
        children: [
          for (final entry in periods)
            Expanded(
              flex: entry.period == SavingsPeriod.halfYear ? 4 : 3,
              child: Semantics(
                button: true,
                selected: selected == entry.period,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(entry.period),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(
                      vertical: 7.5,
                      horizontal: 6,
                    ),
                    decoration: BoxDecoration(
                      color: selected == entry.period
                          ? AppColors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadii.sm - 3),
                      boxShadow: selected == entry.period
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
                          color: selected == entry.period
                              ? AppColors.navy
                              : AppColors.muted,
                          fontSize: 11.5,
                          fontWeight: selected == entry.period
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

class SavingsHeroCard extends StatelessWidget {
  const SavingsHeroCard({
    required this.snapshot,
    required this.scale,
  });

  final SavingsPeriodSnapshot snapshot;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(scale * 18),
      decoration: BoxDecoration(
        color: AppColors.teal,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: subtleCardShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CONFIRMED FRAUD VALUE',
            style: AppTypography.label.copyWith(
              color: Colors.white.withAlpha(205),
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              snapshot.savedPer100kLabel,
              style: AppTypography.display.copyWith(
                color: AppColors.white,
                fontSize: 34,
                height: 1.06,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            snapshot.comparisonLine,
            style: AppTypography.caption.copyWith(
              color: Colors.white.withAlpha(220),
              fontSize: 11,
              height: 1.35,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Confirmed fraud value (${snapshot.periodLabel}): ${snapshot.totalSavingsLabel}',
            style: AppTypography.caption.copyWith(
              color: Colors.white.withAlpha(190),
              fontSize: 10.5,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class ModelComparisonCard extends StatelessWidget {
  const ModelComparisonCard({
    required this.comparisons,
    required this.scale,
  });

  final List<SavingsModelComparison> comparisons;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.all(scale * 16),
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: Column(
        children: [
          for (var i = 0; i < comparisons.length; i++) ...[
            ComparisonRow(item: comparisons[i]),
            if (i != comparisons.length - 1) SizedBox(height: scale * 14),
          ],
        ],
      ),
    );
  }
}

class ComparisonRow extends StatelessWidget {
  const ComparisonRow({required this.item});

  final SavingsModelComparison item;

  @override
  Widget build(BuildContext context) {
    final titleColor = item.isAdopted ? AppColors.teal : AppColors.navy;
    final barColor =
        item.isAdopted ? AppColors.teal : AppColors.muted.withAlpha(85);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.name,
                style: AppTypography.label.copyWith(
                  color: titleColor,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              item.costLabel,
              style: AppTypography.label.copyWith(
                color: AppColors.navy,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 7,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: ColoredBox(
              color: AppColors.warm,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: item.barFraction.clamp(0.03, 1.0),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          item.subtitle,
          style: AppTypography.caption.copyWith(
            fontSize: 10,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

class CostBreakdownCard extends StatelessWidget {
  const CostBreakdownCard({
    required this.items,
    required this.scale,
  });

  final List<SavingsCostBreakdownItem> items;
  final double scale;

  Color _segmentColor(TriageSignalLevel level) {
    return switch (level) {
      TriageSignalLevel.critical => AppColors.red,
      TriageSignalLevel.warning => AppColors.amber,
      TriageSignalLevel.positive => AppColors.teal,
      TriageSignalLevel.neutral => AppColors.navy,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.all(scale * 14),
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: items.isEmpty
          ? Text(
              'No analyst decisions in this period',
              style: AppTypography.caption,
            )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  for (final item in items)
                    Expanded(
                      flex: item.weight,
                      child: ColoredBox(
                        color: _segmentColor(item.level),
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: scale * 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final item in items)
                Text.rich(
                  TextSpan(
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      letterSpacing: 0,
                    ),
                    children: [
                      TextSpan(
                        text: '${item.amountLabel} ',
                        style: TextStyle(
                          color: _segmentColor(item.level),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: item.label),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
