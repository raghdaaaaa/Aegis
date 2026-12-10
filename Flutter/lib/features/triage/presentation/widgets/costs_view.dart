import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../data/models/triage_models.dart';
import 'triage_shared_widgets.dart';

/// Costs tab: the CostPolicy comparison for this case plus the recommended
/// action. Every number comes from [CostBreakdown].
class CostsView extends StatelessWidget {
  const CostsView({
    super.key,
    required this.costs,
  });

  final CostBreakdown costs;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(16),
          borderRadius: AppRadii.lg,
          boxShadow: subtleCardShadow(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TriageSectionLabel('COST OF EACH ACTION'),
              const SizedBox(height: 12),
              Text(
                'Expected loss ${costs.expectedLossLabel}',
                style: AppTypography.label.copyWith(
                  color: AppColors.navy,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 14),
              CostActionRows(rows: costs.rows),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        AppCard(
          color: AppColors.warm,
          borderRadius: AppRadii.md,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recommended: ${costs.recommendedLabel}',
                style: AppTypography.label.copyWith(
                  color: AppColors.navy,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                costs.otpLineLabel,
                style: AppTypography.caption.copyWith(
                  fontSize: 11,
                  height: 1.4,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
