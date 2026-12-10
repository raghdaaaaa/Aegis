import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../data/models/savings_models.dart';
import '../../../triage/presentation/widgets/triage_shared_widgets.dart';

class PeriodSegmentedControl extends StatelessWidget {
  const PeriodSegmentedControl({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final SavingsPeriod selected;
  final ValueChanged<SavingsPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    const tabs = [
      (period: SavingsPeriod.week, label: 'Week'),
      (period: SavingsPeriod.month, label: 'Month'),
      (period: SavingsPeriod.halfYear, label: 'Jun–Dec 2020'),
    ];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.warm,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Row(
        children: [
          for (final tab in tabs)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(tab.period),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 3),
                  decoration: BoxDecoration(
                    color: selected == tab.period ? AppColors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadii.sm - 3),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      tab.label,
                      maxLines: 1,
                      style: AppTypography.label.copyWith(
                        fontSize: 11,
                        color: selected == tab.period ? AppColors.navy : AppColors.muted,
                        fontWeight: selected == tab.period ? FontWeight.w700 : FontWeight.w500,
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

class SavingsErrorCard extends StatelessWidget {
  const SavingsErrorCard({required this.message, required this.onRetry, super.key});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Text('Could not load savings', style: AppTypography.sectionTitle),
            const SizedBox(height: 7),
            Text(message, textAlign: TextAlign.center, style: AppTypography.bodySmall),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
}

class PolicyComparisonContent extends StatelessWidget {
  const PolicyComparisonContent({
    required this.comparison,
    required this.scale,
    super.key,
  });

  final SavingsPolicyComparison? comparison;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final data = comparison;
    final adopted = data?.adopted;
    if (data == null || adopted == null || data.noModel == null) {
      return const AppCard(child: Text('Savings comparison unavailable'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(scale * 18),
          decoration: BoxDecoration(
            color: AppColors.teal,
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SAVED PER 100K PAYMENTS',
                style: AppTypography.label.copyWith(
                  color: Colors.white.withAlpha(220),
                  fontSize: 9.5,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                data.savedPer100kLabel,
                style: AppTypography.display.copyWith(
                  color: AppColors.white,
                  fontSize: 36,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                data.comparisonLine,
                style: AppTypography.bodySmall.copyWith(color: AppColors.white),
              ),
            ],
          ),
        ),
        SizedBox(height: scale * 14),
        AppCard(
          padding: EdgeInsets.all(scale * 16),
          child: Column(
            children: [
              for (var index = 0; index < data.strategies.length; index++) ...[
                _StrategyRow(strategy: data.strategies[index]),
                if (index != data.strategies.length - 1)
                  SizedBox(height: scale * 14),
              ],
            ],
          ),
        ),
        SizedBox(height: scale * 16),
        Text(
          data.adoptedCostHeading,
          style: AppTypography.title.copyWith(fontSize: 15),
        ),
        SizedBox(height: scale * 9),
        _AdoptedCostCard(strategy: adopted),
      ],
    );
  }
}

class _StrategyRow extends StatelessWidget {
  const _StrategyRow({required this.strategy});
  final SavingsStrategy strategy;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                strategy.name,
                style: AppTypography.label.copyWith(
                  color: strategy.adopted ? AppColors.teal : AppColors.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              strategy.costLabel,
              style: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: strategy.barFraction,
            minHeight: 6,
            backgroundColor: AppColors.warm,
            valueColor: AlwaysStoppedAnimation(
              strategy.adopted ? AppColors.teal : AppColors.muted,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          strategy.preventionLabel,
          style: AppTypography.caption.copyWith(fontSize: 10),
        ),
      ],
    );
  }
}

class _AdoptedCostCard extends StatelessWidget {
  const _AdoptedCostCard({required this.strategy});
  final SavingsStrategy strategy;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: SizedBox(
              height: 11,
              child: Row(
                children: [
                  if (strategy.fraudLossFlex > 0)
                    Expanded(
                      flex: strategy.fraudLossFlex,
                      child: const ColoredBox(color: AppColors.red),
                    ),
                  if (strategy.otpCostFlex > 0)
                    Expanded(
                      flex: strategy.otpCostFlex,
                      child: const ColoredBox(color: AppColors.amber),
                    ),
                  if (strategy.reviewCostFlex > 0)
                    Expanded(
                      flex: strategy.reviewCostFlex,
                      child: const ColoredBox(color: AppColors.navy),
                    ),
                  if (strategy.fraudLossFlex +
                          strategy.otpCostFlex +
                          strategy.reviewCostFlex ==
                      0)
                    const Expanded(child: ColoredBox(color: AppColors.warm)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 7,
            children: [
              _Legend(
                color: AppColors.red,
                text: '${strategy.fraudLossLabel} fraud missed',
              ),
              _Legend(
                color: AppColors.amber,
                text: '${strategy.otpCostLabel} OTPs',
              ),
              _Legend(
                color: AppColors.navy,
                text: '${strategy.reviewCostLabel} reviews',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(text, style: AppTypography.caption.copyWith(fontSize: 10)),
        ],
      );
}

class AnalyticsPeriodContent extends StatelessWidget {
  const AnalyticsPeriodContent({
    required this.analytics,
    required this.scale,
    super.key,
  });

  final SavingsAnalytics? analytics;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final data = analytics;
    if (data == null || !data.hasDecisions) {
      return AppCard(
        padding: EdgeInsets.all(scale * 22),
        child: Column(
          children: [
            const Icon(
              Icons.analytics_outlined,
              color: AppColors.muted,
              size: 30,
            ),
            const SizedBox(height: 9),
            Text(
              'No decisions in this period',
              style: AppTypography.sectionTitle,
            ),
            const SizedBox(height: 5),
            Text(
              'Analyst outcomes will appear here after decisions are recorded.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall,
            ),
          ],
        ),
      );
    }

    final rows = [
      (label: 'Reviewed', value: data.reviewedLabel),
      (label: 'Fraud confirmed', value: data.fraudConfirmedLabel),
      (label: 'OTPs sent', value: data.otpsSentLabel),
      (label: 'Escalated', value: data.escalatedLabel),
    ];
    return AppCard(
      padding: EdgeInsets.all(scale * 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final row in rows) ...[
            Row(
              children: [
                Expanded(
                  child: Text(row.label, style: AppTypography.bodySmall),
                ),
                Text(
                  row.value,
                  style: AppTypography.label.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  'Confirmed fraud value',
                  style: AppTypography.label,
                ),
              ),
              Text(
                data.confirmedFraudValueLabel,
                style: AppTypography.title.copyWith(fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
