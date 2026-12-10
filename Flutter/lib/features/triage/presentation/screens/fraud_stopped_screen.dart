import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_button.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../data/models/triage_models.dart';
import '../widgets/triage_shared_widgets.dart';

enum FraudStoppedAction { undo, nextCase }

class FraudStoppedScreen extends StatelessWidget {
  const FraudStoppedScreen({
    super.key,
    required this.triageCase,
    required this.nextCaseLabel,
    this.onUndo,
  });

  final TriageCase triageCase;

  /// Pre-built by the queue view model, e.g. 'Next case · 12 left'.
  final String nextCaseLabel;
  final VoidCallback? onUndo;

  static const _followUps = [
    (Icons.block_rounded, 'Block this card for online use'),
    (Icons.credit_card_off_rounded, 'Notify the cardholder by SMS'),
    (Icons.receipt_long_rounded, 'Open a recovery case for the amount'),
  ];

  @override
  Widget build(BuildContext context) {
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
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: BackButton(),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.redTint,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified_user_rounded,
                        size: 44,
                        color: AppColors.red,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Fraud stopped',
                    textAlign: TextAlign.center,
                    style: AppTypography.sectionTitle.copyWith(fontSize: 26),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    triageCase.merchantIdLabel,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(height: 1.4),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    triageCase.amountLabel,
                    textAlign: TextAlign.center,
                    style: AppTypography.display.copyWith(
                      fontSize: 34,
                      height: 1.08,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'kept from being lost',
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < _followUps.length; i++)
                          FraudFollowUpRow(
                            icon: _followUps[i].$1,
                            title: _followUps[i].$2,
                            isLast: i == _followUps.length - 1,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Follow-up steps are proposals; not in the notebook',
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      if (onUndo != null)
                        TriageIconButton(
                          icon: Icons.undo_rounded,
                          tooltip: 'Undo decision',
                          onPressed: onUndo,
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppPrimaryButton(
                          label: nextCaseLabel,
                          onPressed: () =>
                              Navigator.of(context).pop(FraudStoppedAction.nextCase),
                        ),
                      ),
                    ],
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

class FraudFollowUpRow extends StatelessWidget {
  const FraudFollowUpRow({
    super.key,
    required this.icon,
    required this.title,
    required this.isLast,
  });

  final IconData icon;
  final String title;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.tealTint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: AppColors.teal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: AppTypography.label.copyWith(
                color: AppColors.navy,
                fontSize: 13.5,
                letterSpacing: 0,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.check_circle_rounded, size: 17, color: AppColors.teal),
        ],
      ),
    );
  }
}
