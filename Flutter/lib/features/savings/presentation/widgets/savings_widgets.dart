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
  const PolicyComparisonContent({required this.comparison, required this.scale, super.key});
  final SavingsPolicyComparison? comparison;
  final double scale;

  String _money(double value) => '\$ ${value.toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context) {
    final data = comparison;
    final baseline = data?.noModel;
    final adopted = data?.adopted;
    if (data == null || baseline == null || adopted == null) {
      return const AppCard(child: Text('Savings comparison unavailable'));
    }
    final saved = baseline.costPer100k - adopted.costPer100k;
    final percent = baseline.costPer100k == 0
        ? null
        : (1 - adopted.costPer100k / baseline.costPer100k) * 100;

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
              Text('SAVED PER 100K PAYMENTS',
                  style: AppTypography.label.copyWith(
                    color: Colors.white.withAlpha(220),
                    fontSize: 9.5,
                    letterSpacing: 1,
                  )),
              const SizedBox(height: 7),
              Text(_money(saved),
                  style: AppTypography.display.copyWith(
                    color: AppColors.white, fontSize: 36, height: 1.05,
                  )),
              const SizedBox(height: 7),
              Text(
                '${_money(baseline.costPer100k)} without a model → ${_money(adopted.costPer100k)} with Aegis (${percent?.toStringAsFixed(1) ?? '—'}%)',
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
                _StrategyRow(
                  strategy: data.strategies[index],
                  baselineCost: baseline.costPer100k,
                ),
                if (index != data.strategies.length - 1) SizedBox(height: scale * 14),
              ],
            ],
          ),
        ),
        SizedBox(height: scale * 16),
        Text('Where the ${_money(adopted.costPer100k)} goes',
            style: AppTypography.title.copyWith(fontSize: 15)),
        SizedBox(height: scale * 9),
        _AdoptedCostCard(strategy: adopted),
      ],
    );
  }
}

class _StrategyRow extends StatelessWidget {
  const _StrategyRow({required this.strategy, required this.baselineCost});
  final SavingsStrategy strategy;
  final double baselineCost;

  @override
  Widget build(BuildContext context) {
    final fraction = baselineCost <= 0 ? 0.0 : (strategy.costPer100k / baselineCost).clamp(0.0, 1.0).toDouble();
    final prevention = (strategy.preventionRate * 100).toStringAsFixed(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(strategy.name, style: AppTypography.label.copyWith(
              color: strategy.adopted ? AppColors.teal : AppColors.navy,
              fontWeight: FontWeight.w700,
            ))),
            Text('\$ ${strategy.costPer100k.toStringAsFixed(0)}',
                style: AppTypography.label.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6,
            backgroundColor: AppColors.warm,
            valueColor: AlwaysStoppedAnimation(strategy.adopted ? AppColors.teal : AppColors.muted),
          ),
        ),
        const SizedBox(height: 5),
        Text('$prevention% stopped${strategy.note == null || strategy.note!.isEmpty ? '' : ' · ${strategy.note}'}',
            style: AppTypography.caption.copyWith(fontSize: 10)),
      ],
    );
  }
}

class _AdoptedCostCard extends StatelessWidget {
  const _AdoptedCostCard({required this.strategy});
  final SavingsStrategy strategy;

  @override
  Widget build(BuildContext context) {
    final total = strategy.fraudLoss + strategy.otpCost + strategy.reviewCost;
    final parts = [
      (value: strategy.fraudLoss, color: AppColors.red),
      (value: strategy.otpCost, color: AppColors.amber),
      (value: strategy.reviewCost, color: AppColors.navy),
    ].where((part) => part.value > 0).toList(growable: false);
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
                  if (total > 0)
                    for (final part in parts)
                      Expanded(
                        flex: (part.value / total * 1000).round().clamp(1, 1000).toInt(),
                        child: ColoredBox(color: part.color),
                      )
                  else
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
              _Legend(color: AppColors.red, text: '${_money(strategy.fraudLoss)} fraud missed'),
              _Legend(color: AppColors.amber, text: '${_money(strategy.otpCost)} OTPs'),
              _Legend(color: AppColors.navy, text: '${_money(strategy.reviewCost)} reviews'),
            ],
          ),
        ],
      ),
    );
  }

  String _money(double value) => '\$ ${value.toStringAsFixed(0)}';
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Text(text, style: AppTypography.caption.copyWith(fontSize: 10)),
        ],
      );
}

class AnalyticsPeriodContent extends StatelessWidget {
  const AnalyticsPeriodContent({required this.analytics, required this.scale, super.key});
  final SavingsAnalytics? analytics;
  final double scale;

  String _count(int? value) => value?.toString() ?? '—';
  String _money(double? value) => value == null ? '—' : '\$ ${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final data = analytics;
    if (data == null || !data.hasDecisions) {
      return AppCard(
        padding: EdgeInsets.all(scale * 22),
        child: Column(
          children: [
            const Icon(Icons.analytics_outlined, color: AppColors.muted, size: 30),
            const SizedBox(height: 9),
            Text('No decisions in this period', style: AppTypography.sectionTitle),
            const SizedBox(height: 5),
            Text('Analyst outcomes will appear here after decisions are recorded.',
                textAlign: TextAlign.center, style: AppTypography.bodySmall),
          ],
        ),
      );
    }
    final rows = [
      (label: 'Reviewed', value: _count(data.reviewed)),
      (label: 'Fraud confirmed', value: _count(data.fraudConfirmed)),
      (label: 'OTPs sent', value: _count(data.otpsSent)),
      (label: 'Escalated', value: _count(data.escalated)),
    ];
    return AppCard(
      padding: EdgeInsets.all(scale * 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final row in rows) ...[
            Row(
              children: [
                Expanded(child: Text(row.label, style: AppTypography.bodySmall)),
                Text(row.value, style: AppTypography.label.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const Divider(height: 18),
          ],
          Row(
            children: [
              Expanded(child: Text('Confirmed fraud value', style: AppTypography.label)),
              Text(_money(data.confirmedFraudValue),
                  style: AppTypography.title.copyWith(fontSize: 16)),
            ],
          ),
        ],
      ),
    );
  }
}
