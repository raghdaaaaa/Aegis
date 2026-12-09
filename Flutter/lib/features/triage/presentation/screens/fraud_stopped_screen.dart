import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';

import '../../data/models/triage_models.dart';
import '../widgets/triage_shared_widgets.dart';
import '../widgets/fraud_stopped_widgets.dart';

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
                        FraudHeroCard(triageCase: triageCase, scale: scale),
                        SizedBox(height: scale * 14),
                        FollowUpChecklistCard(scale: scale),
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
