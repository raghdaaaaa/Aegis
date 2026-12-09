import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../data/models/triage_models.dart';
import '../widgets/triage_shared_widgets.dart';

enum FraudStoppedAction { undo, nextCase }

class FraudStoppedScreen extends StatelessWidget {
  const FraudStoppedScreen({
    super.key,
    required this.triageCase,
    required this.remainingCasesCount,
  });

  final TriageCase triageCase;
  final int remainingCasesCount;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);

    const checklistItems = [
      (
        icon: Icons.credit_card_outlined,
        title: 'Card frozen',
        subtitle: 'Replacement requested',
      ),
      (
        icon: Icons.send_outlined,
        title: 'Cardholder told',
        subtitle: 'SMS and email',
      ),
      (
        icon: Icons.storage_outlined,
        title: 'Saved as a label',
        subtitle: 'Used next time the model is retrained',
      ),
    ];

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
                        _FraudHeroCard(triageCase: triageCase, scale: scale),
                        SizedBox(height: scale * 14),
                        AppCard(
                          padding: EdgeInsets.symmetric(
                            horizontal: scale * 16,
                            vertical: scale * 4,
                          ),
                          borderRadius: AppRadii.lg,
                          boxShadow: subtleCardShadow(),
                          child: Column(
                            children: [
                              for (var i = 0; i < checklistItems.length; i++) ...[
                                _FollowUpChecklistRow(
                                  icon: checklistItems[i].icon,
                                  title: checklistItems[i].title,
                                  subtitle: checklistItems[i].subtitle,
                                  scale: scale,
                                ),
                                if (i != checklistItems.length - 1)
                                  const Divider(
                                    height: 1,
                                    color: AppColors.border,
                                  ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: scale * 12),
                        Text(
                          'Follow-up steps are proposals; local preview only',
                          textAlign: TextAlign.center,
                          style: AppTypography.caption.copyWith(
                            fontSize: 10.5,
                            letterSpacing: 0,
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
                      SizedBox(
                        width: scale * 48,
                        height: scale * 48,
                        child: Tooltip(
                          message: 'Undo decision',
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context)
                                .maybePop(FraudStoppedAction.undo),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.white,
                              foregroundColor: AppColors.navy,
                              side: const BorderSide(color: AppColors.border),
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                            ),
                            child: Icon(
                              Icons.undo_rounded,
                              size: scale * 18,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: scale * 10),
                      Expanded(
                        child: SizedBox(
                          height: scale * 48,
                          child: FilledButton(
                            onPressed: () => Navigator.of(context)
                                .maybePop(FraudStoppedAction.nextCase),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.navy,
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                              textStyle: AppTypography.button.copyWith(
                                fontSize: 14,
                                color: AppColors.white,
                                letterSpacing: 0,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Next case · ${formatGroupedInt(remainingCasesCount)} left',
                              ),
                            ),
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

class _FraudHeroCard extends StatelessWidget {
  const _FraudHeroCard({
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
            'Fraud stopped',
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
            'kept from being lost',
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

class _FollowUpChecklistRow extends StatelessWidget {
  const _FollowUpChecklistRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.scale,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: scale * 11),
      child: Row(
        children: [
          Container(
            width: scale * 36,
            height: scale * 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.tealTint,
              borderRadius: BorderRadius.circular(scale * 10),
            ),
            child: Icon(icon, size: scale * 17, color: AppColors.teal),
          ),
          SizedBox(width: scale * 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.label.copyWith(
                    color: AppColors.navy,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10.5,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.check_rounded,
            size: scale * 16,
            color: AppColors.teal,
          ),
        ],
      ),
    );
  }
}
