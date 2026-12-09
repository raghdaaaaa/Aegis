import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../data/models/check_payment_models.dart';

class DecisionScreen extends StatelessWidget {
  const DecisionScreen({super.key, this.decision});

  final PaymentDecisionPreview? decision;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final padding = AppResponsive.pagePadding(context);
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
                      padding.left, AppSpacing.md, padding.right, AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [
                          IconButton(
                            tooltip: 'Back',
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                          Text('Decision', style: AppTypography.title.copyWith(fontSize: 17)),
                        ]),
                        SizedBox(height: scale * 16),
                        if (decision == null)
                          const _NoDecisionState()
                        else
                          _DecisionDetails(decision: decision!, scale: scale),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(padding.left, AppSpacing.xs, padding.right, AppSpacing.md),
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

class _NoDecisionState extends StatelessWidget {
  const _NoDecisionState();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      borderRadius: AppRadii.lg,
      child: Column(children: [
        const Icon(Icons.hourglass_empty_rounded, size: 30, color: AppColors.muted),
        const SizedBox(height: 12),
        Text('No decision available', style: AppTypography.sectionTitle.copyWith(fontSize: 18)),
        const SizedBox(height: 6),
        Text(
          'Decision details will appear here after the API responds.',
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall,
        ),
      ]),
    );
  }
}

class _DecisionDetails extends StatelessWidget {
  const _DecisionDetails({required this.decision, required this.scale});

  final PaymentDecisionPreview decision;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          color: AppColors.redTint,
          padding: EdgeInsets.all(scale * 16),
          borderRadius: AppRadii.lg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('RECOMMENDED', style: AppTypography.label.copyWith(color: AppColors.red, fontSize: 10)),
              const SizedBox(height: 4),
              Text(decision.recommendedTitle, style: AppTypography.sectionTitle.copyWith(fontSize: 20)),
              const SizedBox(height: 10),
              Text(
                'Costs ${decision.reviewCostHighlight} instead of an expected '
                '${decision.expectedLossHighlight} loss if allowed.',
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
              Text(decision.transactionAmount, style: AppTypography.display.copyWith(fontSize: 28)),
              const SizedBox(height: 4),
              Text('${decision.merchant} · ${decision.category}', style: AppTypography.caption),
              SizedBox(height: scale * 16),
              Text('COST OF EACH ACTION', style: AppTypography.label),
              const SizedBox(height: 10),
              for (final cost in decision.actionCosts) ...[
                Row(children: [
                  Expanded(child: Text(cost.label, style: AppTypography.bodySmall)),
                  Text(cost.amountLabel, style: AppTypography.label),
                ]),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: cost.fraction.clamp(0.0, 1.0).toDouble(),
                    minHeight: 6,
                    backgroundColor: AppColors.warm,
                    color: cost.isRecommended ? AppColors.teal : AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(cost.description, style: AppTypography.caption),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
        SizedBox(height: scale * 12),
        Row(children: [
          Expanded(child: _ScoreCard(score: decision.knownPatternScore, label: 'Known-pattern model', color: AppColors.navy)),
          SizedBox(width: scale * 10),
          Expanded(child: _ScoreCard(score: decision.unusualCardScore, label: 'Unusual-for-card model', color: AppColors.red)),
        ]),
        SizedBox(height: scale * 12),
        AppCard(
          color: AppColors.warm,
          padding: EdgeInsets.all(scale * 13),
          borderRadius: AppRadii.md,
          child: Text('Main reason: ${decision.mainReason}', style: AppTypography.bodySmall),
        ),
      ],
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.score, required this.label, required this.color});

  final String score;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: AppRadii.md,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(score, style: AppTypography.title.copyWith(color: color, fontSize: 18)),
          const SizedBox(height: 3),
          Text(label, style: AppTypography.caption),
        ],
      ),
    );
  }
}
