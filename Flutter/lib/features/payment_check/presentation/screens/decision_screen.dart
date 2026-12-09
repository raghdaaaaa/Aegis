import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../triage/data/data_sources/triage_sample_data_source.dart';
import '../../../triage/data/view_model/triage_queue_view_model.dart';
import '../../../triage/presentation/screens/triage_screen.dart';
import '../../../triage/presentation/widgets/triage_shared_widgets.dart';
import '../../data/data_sources/check_payment_sample_data_source.dart';
import '../../data/models/check_payment_models.dart';

class DecisionScreen extends StatelessWidget {
  const DecisionScreen({
    super.key,
    this.draft,
    this.decisionPreview,
  });

  final CheckPaymentDraft? draft;
  final PaymentDecisionPreview? decisionPreview;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);
    final decision = decisionPreview ??
        CheckPaymentSampleDataSource.buildSampleDecision(draft);
    final triageCase = decision.triageCase;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      pagePadding.left,
                      AppSpacing.md,
                      pagePadding.right,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            TriageIconButton(
                              icon: Icons.chevron_left_rounded,
                              tooltip: 'Back',
                              onPressed: () => Navigator.of(context).maybePop(),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Decision',
                                style: AppTypography.title.copyWith(
                                  fontSize: 16.5,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: scale * 14),
                        _RecommendationCard(decision: decision, scale: scale),
                        SizedBox(height: scale * 12),
                        AppCard(
                          padding: EdgeInsets.all(scale * 16),
                          borderRadius: AppRadii.lg,
                          boxShadow: subtleCardShadow(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            triageCase.amountLabel,
                                            style: AppTypography.display
                                                .copyWith(
                                              fontSize: 28,
                                              height: 1.08,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${triageCase.merchant} · ${triageCase.category}',
                                          style: AppTypography.caption.copyWith(
                                            fontSize: 11.5,
                                            letterSpacing: 0,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TriageStatusPill(
                                    label: decision.riskPillLabel,
                                    tone: TriageTone.red,
                                    horizontalPadding: 10,
                                    verticalPadding: 5,
                                    fontSize: 10.5,
                                  ),
                                ],
                              ),
                              SizedBox(height: scale * 14),
                              const TriageSectionLabel('COST OF EACH ACTION'),
                              SizedBox(height: scale * 10),
                              TriageActionCostBars(
                                costs: triageCase.actionCosts,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: scale * 12),
                        Row(
                          children: [
                            Expanded(
                              child: _ModelScoreCard(
                                score: decision.knownPatternScore,
                                label: 'Known-pattern model',
                                valueColor: AppColors.navy,
                                scale: scale,
                              ),
                            ),
                            SizedBox(width: scale * 10),
                            Expanded(
                              child: _ModelScoreCard(
                                score: decision.unusualCardScore,
                                label: 'Unusual-for-card model',
                                valueColor: AppColors.red,
                                scale: scale,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: scale * 12),
                        AppCard(
                          color: AppColors.warm,
                          borderRadius: AppRadii.md,
                          padding: EdgeInsets.all(scale * 13),
                          child: Text.rich(
                            TextSpan(
                              style: AppTypography.caption.copyWith(
                                color: AppColors.navy,
                                fontSize: 11.5,
                                height: 1.4,
                                letterSpacing: 0,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Main reason: ',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(text: decision.mainReason),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    pagePadding.left,
                    AppSpacing.xs,
                    pagePadding.right,
                    AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: scale * 46,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.white,
                              foregroundColor: AppColors.navy,
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                              textStyle: AppTypography.button.copyWith(
                                fontSize: 13.5,
                                letterSpacing: 0,
                              ),
                            ),
                            child: const Text('Check another'),
                          ),
                        ),
                      ),
                      SizedBox(width: scale * 10),
                      Expanded(
                        child: SizedBox(
                          height: scale * 46,
                          child: FilledButton(
                            onPressed: () {
                              final queueViewModel = TriageQueueViewModel(
                                cases: [
                                  triageCase,
                                  ...TriageSampleDataSource.queue,
                                ],
                              );
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      TriageScreen(viewModel: queueViewModel),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.navy,
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                              textStyle: AppTypography.button.copyWith(
                                fontSize: 13.5,
                                color: AppColors.white,
                                letterSpacing: 0,
                              ),
                            ),
                            child: const Text('Add to queue'),
                          ),
                        ),
                      ),
                    ],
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

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.decision,
    required this.scale,
  });

  final PaymentDecisionPreview decision;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(scale * 16),
      decoration: BoxDecoration(
        color: AppColors.redTint,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: scale * 42,
                height: scale * 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.red,
                  borderRadius: BorderRadius.circular(scale * 12),
                ),
                child: Icon(
                  Icons.visibility_outlined,
                  size: scale * 21,
                  color: AppColors.white,
                ),
              ),
              SizedBox(width: scale * 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RECOMMENDED',
                      style: AppTypography.label.copyWith(
                        color: AppColors.red,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      decision.recommendedTitle,
                      style: AppTypography.sectionTitle.copyWith(
                        fontSize: 20,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: scale * 10),
          Text.rich(
            TextSpan(
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.navy,
                fontSize: 12,
                height: 1.35,
                letterSpacing: 0,
              ),
              children: [
                const TextSpan(text: 'Costs '),
                TextSpan(
                  text: decision.reviewCostHighlight,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: ' instead of an expected '),
                TextSpan(
                  text: decision.expectedLossHighlight,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: ' loss if allowed.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModelScoreCard extends StatelessWidget {
  const _ModelScoreCard({
    required this.score,
    required this.label,
    required this.valueColor,
    required this.scale,
  });

  final String score;
  final String label;
  final Color valueColor;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: scale * 14,
        vertical: scale * 12,
      ),
      borderRadius: AppRadii.md,
      boxShadow: subtleCardShadow(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            score,
            style: AppTypography.title.copyWith(
              color: valueColor,
              fontSize: 18,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              fontSize: 10.5,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}
