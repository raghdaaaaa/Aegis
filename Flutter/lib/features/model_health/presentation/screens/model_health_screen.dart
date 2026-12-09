import 'package:flutter/material.dart';
import '../widgets/model_health_widgets.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../triage/presentation/widgets/triage_shared_widgets.dart';
import '../../data/models/model_health_models.dart';

class ModelHealthScreen extends StatelessWidget {
  const ModelHealthScreen({
    super.key,
    this.summary = ModelHealthSummary.empty,
  });

  final ModelHealthSummary summary;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                pagePadding.left,
                AppSpacing.md,
                pagePadding.right,
                AppSpacing.lg,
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
                          'Model health',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.title.copyWith(
                            fontSize: 16.5,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TriageStatusPill(
                        label: summary.statusLabel,
                        tone: TriageTone.teal,
                        horizontalPadding: 11,
                        verticalPadding: 5,
                        fontSize: 11,
                      ),
                    ],
                  ),
                  SizedBox(height: scale * 16),
                  AppCard(
                    padding: EdgeInsets.all(scale * 16),
                    borderRadius: AppRadii.lg,
                    boxShadow: subtleCardShadow(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TriageSectionLabel('ACTIVE MODEL'),
                        const SizedBox(height: 5),
                        Text(
                          summary.activeModelTitle,
                          style: AppTypography.title.copyWith(
                            fontSize: 16.5,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          summary.trainingWindowLabel,
                          style: AppTypography.caption.copyWith(
                            fontSize: 11,
                            height: 1.35,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: scale * 12),
                  Row(
                    children: [
                      for (var i = 0; i < summary.metrics.length; i++) ...[
                        Expanded(
                          child: MetricCard(
                            metric: summary.metrics[i],
                            scale: scale,
                          ),
                        ),
                        if (i != summary.metrics.length - 1)
                          SizedBox(width: scale * 8),
                      ],
                    ],
                  ),
                  SizedBox(height: scale * 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Test period outcomes',
                          style: AppTypography.title.copyWith(
                            fontSize: 15,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                      Text(
                        summary.thresholdLabel,
                        style: AppTypography.caption.copyWith(
                          fontSize: 10.5,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: scale * 10),
                  OutcomeGrid(outcomes: summary.outcomes, scale: scale),
                  SizedBox(height: scale * 18),
                  Text(
                    'Compared models · 3-fold CV',
                    style: AppTypography.title.copyWith(
                      fontSize: 15,
                      letterSpacing: -0.1,
                    ),
                  ),
                  SizedBox(height: scale * 10),
                  ComparedModelsTable(
                    rows: summary.comparedModels,
                    scale: scale,
                  ),
                  SizedBox(height: scale * 12),
                  AppCard(
                    color: AppColors.warm,
                    borderRadius: AppRadii.md,
                    padding: EdgeInsets.all(scale * 13),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 17,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            summary.calibrationNote,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.navy,
                              fontSize: 11.5,
                              height: 1.35,
                              letterSpacing: 0,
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
      ),
    );
  }
}
