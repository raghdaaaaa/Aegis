import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/widgets/app_card.dart';
import '../../data/models/triage_models.dart';
import 'triage_shared_widgets.dart';

class FraudHeroCard extends StatelessWidget {
  const FraudHeroCard({
    required this.triageCase,
    required this.scale,
  });

  final TriageCase triageCase;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: scale * 20,
        vertical: scale * 28,
      ),
      decoration: BoxDecoration(
        color: AppColors.red,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        boxShadow: subtleCardShadow(),
      ),
      child: Column(
        children: [
          Container(
            width: scale * 46,
            height: scale * 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(42),
              borderRadius: BorderRadius.circular(scale * 13),
            ),
            child: Icon(
              Icons.shield_outlined,
              size: scale * 23,
              color: AppColors.white,
            ),
          ),
          SizedBox(height: scale * 16),
          Text(
            'Fraud decision saved',
            textAlign: TextAlign.center,
            style: AppTypography.sectionTitle.copyWith(
              color: AppColors.white,
              fontSize: 24,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${triageCase.merchant} · ID ${triageCase.id}',
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              color: Colors.white.withAlpha(220),
              fontSize: 12,
              letterSpacing: 0,
            ),
          ),
          SizedBox(height: scale * 16),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              triageCase.amountLabel,
              style: AppTypography.display.copyWith(
                color: AppColors.white,
                fontSize: 34,
                height: 1.05,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Analyst decision recorded',
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              color: Colors.white.withAlpha(210),
              fontSize: 11.5,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class FraudDecisionInfoCard extends StatelessWidget {
  const FraudDecisionInfoCard({required this.scale, super.key});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.all(scale * 16),
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'External actions are not connected',
            style: AppTypography.label.copyWith(
              color: AppColors.navy,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'The analyst decision is saved. Card freezing and customer notifications are not performed by this app.',
            style: AppTypography.caption.copyWith(
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
