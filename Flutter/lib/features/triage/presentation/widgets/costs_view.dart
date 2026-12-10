import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../data/models/triage_models.dart';
import 'triage_shared_widgets.dart';

class CostsView extends StatelessWidget {
  const CostsView({
    super.key,
    required this.triageCase,
  });

  final TriageCase triageCase;

  @override
  Widget build(BuildContext context) {
    if (triageCase.actionCosts.isEmpty) {
      return const AppCard(
        padding: EdgeInsets.all(16),
        child: Text('Cost estimates are not provided by the prediction API.'),
      );
    }
    final scale = AppResponsive.scale(context, 1);
    final recommended = triageCase.recommendedAction;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: EdgeInsets.all(scale * 16),
          borderRadius: AppRadii.lg,
          boxShadow: subtleCardShadow(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TriageSectionLabel('EXPECTED COST BY ACTION'),
              SizedBox(height: scale * 12),
              TriageActionCostBars(costs: triageCase.actionCosts),
              SizedBox(height: scale * 14),
              const Divider(height: 1, color: AppColors.border),
              SizedBox(height: scale * 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Lowest expected cost',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  TriageStatusPill(
                    label: '${recommended.label} · ${recommended.amountLabel}',
                    tone: TriageTone.teal,
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: scale * 12),
        AppCard(
          padding: EdgeInsets.symmetric(
            horizontal: scale * 16,
            vertical: scale * 6,
          ),
          borderRadius: AppRadii.lg,
          boxShadow: subtleCardShadow(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < triageCase.actionCosts.length; i++) ...[
                Padding(
                  padding: EdgeInsets.symmetric(vertical: scale * 10),
                  child: _CostDetailRow(option: triageCase.actionCosts[i]),
                ),
                if (i != triageCase.actionCosts.length - 1)
                  const Divider(height: 1, color: AppColors.border),
              ],
            ],
          ),
        ),

      ],
    );
  }
}

class _CostDetailRow extends StatelessWidget {
  const _CostDetailRow({required this.option});

  final ActionCostOption option;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              option.label,
              style: AppTypography.label.copyWith(
                color: option.isRecommended ? AppColors.teal : AppColors.navy,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
            if (option.isRecommended) ...[
              const SizedBox(width: 8),
              const TriageStatusPill(
                label: 'Cheapest',
                tone: TriageTone.teal,
                horizontalPadding: 8,
                verticalPadding: 2,
                fontSize: 9.5,
              ),
            ],
            const Spacer(),
            Text(
              option.amountLabel,
              style: AppTypography.label.copyWith(
                color: option.isRecommended ? AppColors.teal : AppColors.navy,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          option.description,
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            height: 1.35,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}
