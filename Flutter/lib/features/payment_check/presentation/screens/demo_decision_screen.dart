import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../data/models/demo_transaction_models.dart';

class DemoDecisionScreen extends StatelessWidget {
  const DemoDecisionScreen({super.key, required this.result});

  final DemoPrediction result;

  String _percentage(double value) => '${(value * 100).toStringAsFixed(2)}%';

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final padding = AppResponsive.pagePadding(context);
    final riskColor = result.isFraud ? AppColors.red : AppColors.teal;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      padding.left,
                      AppSpacing.md,
                      padding.right,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Back',
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(Icons.chevron_left_rounded),
                            ),
                            Text(
                              'Decision',
                              style: AppTypography.title.copyWith(fontSize: 17),
                            ),
                          ],
                        ),
                        SizedBox(height: scale * 14),
                        AppCard(
                          color: result.isFraud
                              ? AppColors.redTint
                              : AppColors.warm,
                          padding: EdgeInsets.all(scale * 18),
                          borderRadius: AppRadii.lg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                result.isFraud ? 'HIGH RISK' : 'LOW RISK',
                                style: AppTypography.label.copyWith(
                                  color: riskColor,
                                  fontSize: 10,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                result.isFraud
                                    ? 'Potential fraud detected'
                                    : 'No fraud detected',
                                style: AppTypography.sectionTitle.copyWith(
                                  fontSize: 20,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'The decision uses the raw supervised probability and the saved model threshold.',
                                style: AppTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: scale * 12),
                        AppCard(
                          padding: EdgeInsets.all(scale * 16),
                          borderRadius: AppRadii.lg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '\$ ${result.transaction.amount.toStringAsFixed(2)}',
                                style: AppTypography.display.copyWith(
                                  fontSize: 27,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                result.transaction.merchant,
                                style: AppTypography.body,
                              ),
                              Text(
                                '${result.transaction.category} · ${result.transaction.card}',
                                style: AppTypography.caption,
                              ),
                              const SizedBox(height: 14),
                              _MetricRow(
                                label: 'Fraud probability',
                                value: _percentage(result.rawProbability),
                              ),
                              _MetricRow(
                                label: 'Decision threshold',
                                value: _percentage(result.threshold),
                              ),
                              _MetricRow(
                                label: 'Selected model',
                                value: result.selectedSystem.toUpperCase(),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: scale * 12),
                        AppCard(
                          padding: EdgeInsets.all(scale * 16),
                          borderRadius: AppRadii.lg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Model scores',
                                style: AppTypography.sectionTitle.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _MetricRow(
                                label: 'Calibrated supervised',
                                value: _percentage(
                                  result.calibratedSupervisedProbability,
                                ),
                              ),
                              _MetricRow(
                                label: 'Calibrated anomaly',
                                value: _percentage(
                                  result.calibratedAnomalyProbability,
                                ),
                              ),
                              _MetricRow(
                                label: 'Calibrated hybrid',
                                value: _percentage(
                                  result.calibratedHybridProbability,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    padding.left,
                    AppSpacing.xs,
                    padding.right,
                    AppSpacing.md,
                  ),
                  child: SizedBox(
                    height: scale * 46,
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Check another'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTypography.bodySmall)),
          Text(value, style: AppTypography.label),
        ],
      ),
    );
  }
}
