import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_button.dart';
import 'package:aegis/core/widgets/app_card.dart';
import '../../../payment_check/presentation/screens/check_payment_screen.dart';
import '../../data/models/triage_models.dart';
import '../../data/view_model/triage_queue_view_model.dart';
import 'triage_shared_widgets.dart';

class TriageTopBar extends StatelessWidget {
  const TriageTopBar({
    required this.caseNumber,
    required this.totalCases,
    required this.progress,
    required this.canUndo,
    required this.onClose,
    required this.onUndo,
  });

  final int caseNumber;
  final int totalCases;
  final double progress;
  final bool canUndo;
  final VoidCallback onClose;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);

    return Row(
      children: [
        TriageIconButton(
          icon: Icons.close_rounded,
          tooltip: 'Close triage',
          onPressed: onClose,
        ),
        SizedBox(width: scale * 14),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Case $caseNumber of ${formatGroupedInt(totalCases)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label.copyWith(
                  color: AppColors.navy,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: scale * 132,
                height: 3.5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: ColoredBox(
                    color: AppColors.warm,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: progress.clamp(0.05, 1.0),
                        child: const ColoredBox(
                          color: AppColors.navy,
                          child: SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: scale * 14),
        TriageIconButton(
          icon: Icons.undo_rounded,
          tooltip: 'Undo last decision',
          onPressed: canUndo ? onUndo : null,
        ),
      ],
    );
  }
}

class TriageCaseCard extends StatelessWidget {
  const TriageCaseCard({
    required this.triageCase,
    required this.scale,
    required this.dragOffset,
    required this.onOpenFullCase,
  });

  final TriageCase triageCase;
  final double scale;
  final double dragOffset;
  final VoidCallback onOpenFullCase;

  @override
  Widget build(BuildContext context) {
    final showSwipeStamp = dragOffset.abs() > 26;
    final swipeRight = dragOffset > 0;

    return AppCard(
      padding: EdgeInsets.fromLTRB(
        scale * 18,
        scale * 18,
        scale * 18,
        scale * 20,
      ),
      borderRadius: AppRadii.xl,
      boxShadow: subtleCardShadow(),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: TriageStatusPill(
                      label: formatRiskBadge(triageCase),
                      tone: TriageTone.red,
                      icon: Icons.cancel_outlined,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'ID ${triageCase.id}',
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
              SizedBox(height: scale * 16),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  triageCase.amountLabel,
                  style: AppTypography.display.copyWith(
                    fontSize: 32,
                    height: 1.08,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                triageCase.merchant,
                style: AppTypography.title.copyWith(
                  fontSize: 16,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${triageCase.category} · ${triageCase.dateTimeLabel}',
                style: AppTypography.caption.copyWith(
                  fontSize: 11.5,
                  letterSpacing: 0,
                ),
              ),
              if (triageCase.actionCosts.isNotEmpty) ...[
                SizedBox(height: scale * 18),
                const TriageSectionLabel('COST OF EACH ACTION'),
                SizedBox(height: scale * 10),
                TriageActionCostBars(costs: triageCase.actionCosts),
              ],
              SizedBox(height: scale * 18),
              const TriageSectionLabel('WHY IT WAS FLAGGED'),
              SizedBox(height: scale * 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final reason in triageCase.flagReasons)
                    TriageStatusPill(
                      label: reason.label,
                      tone: toneForSignal(reason.level),
                      horizontalPadding: 11,
                      verticalPadding: 6,
                      fontSize: 11,
                    ),
                ],
              ),
              SizedBox(height: scale * 18),
              InkWell(
                onTap: onOpenFullCase,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Open full case',
                        style: AppTypography.label.copyWith(
                          color: AppColors.teal,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: AppColors.teal,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (showSwipeStamp)
            Positioned(
              top: 2,
              right: 0,
              child: TriageStatusPill(
                label: swipeRight ? 'Legit' : 'Fraud',
                tone: swipeRight ? TriageTone.teal : TriageTone.red,
                icon: swipeRight ? Icons.check_rounded : Icons.close_rounded,
              ),
            ),
        ],
      ),
    );
  }
}

class CompletedQueueCard extends StatelessWidget {
  const CompletedQueueCard({
    required this.viewModel,
    required this.onReset,
    required this.onUndo,
  });

  final TriageQueueViewModel viewModel;
  final VoidCallback onReset;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final legitCount = viewModel.countByDecision(TriageDecision.legit);
    final fraudCount = viewModel.countByDecision(TriageDecision.fraud);
    final otpCount = viewModel.countByDecision(TriageDecision.otpSent) +
        viewModel.countByDecision(TriageDecision.escalated);

    return Center(
      child: SingleChildScrollView(
        child: AppCard(
          borderRadius: AppRadii.xl,
          boxShadow: subtleCardShadow(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TriageStatusPill(
                label: viewModel.cases.isEmpty ? 'Waiting for API data' : 'Local preview complete',
                tone: TriageTone.teal,
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                viewModel.cases.isEmpty ? 'No cases available' : 'Queue reviewed',
                style: AppTypography.sectionTitle.copyWith(fontSize: 22),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                viewModel.cases.isEmpty
                    ? 'No transactions in the current API batch were flagged by the model.'
                    : 'All ${viewModel.cases.length} API-sourced cases have been reviewed. Decisions remain in this app session because the backend has no decision-storage endpoint.',
                style: AppTypography.bodySmall.copyWith(height: 1.4),
              ),
              const SizedBox(height: AppSpacing.md),
              if (viewModel.cases.isNotEmpty) Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.warm,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    QueueSummaryStat(
                      count: legitCount,
                      label: 'Legit',
                      color: AppColors.teal,
                    ),
                    QueueSummaryStat(
                      count: fraudCount,
                      label: 'Fraud',
                      color: AppColors.red,
                    ),
                    QueueSummaryStat(
                      count: otpCount,
                      label: 'OTP / Review',
                      color: AppColors.amber,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (viewModel.cases.isNotEmpty)
                AppPrimaryButton(
                  label: 'Review these cases again',
                  onPressed: onReset,
                ),
              if (viewModel.cases.isNotEmpty && onUndo != null) ...[
                const SizedBox(height: AppSpacing.xs),
                AppSecondaryButton(
                  label: 'Undo last decision',
                  onPressed: onUndo,
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CheckPaymentScreen(),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.teal,
                    textStyle: AppTypography.label.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                    ),
                  ),
                  child: const Text('Check a payment manually'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QueueSummaryStat extends StatelessWidget {
  const QueueSummaryStat({
    required this.count,
    required this.label,
    required this.color,
  });

  final int count;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$count',
          style: AppTypography.title.copyWith(color: color),
        ),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.caption.copyWith(fontSize: 11)),
      ],
    );
  }
}
