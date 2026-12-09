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
import '../widgets/triage_shared_widgets.dart';
import 'case_details_screen.dart';
import 'fraud_stopped_screen.dart';
import 'verification_screen.dart';

class TriageScreen extends StatefulWidget {
  const TriageScreen({
    super.key,
    this.viewModel,
  });

  final TriageQueueViewModel? viewModel;

  @override
  State<TriageScreen> createState() => _TriageScreenState();
}

class _TriageScreenState extends State<TriageScreen> {
  late final TriageQueueViewModel _viewModel;
  late final bool _ownsViewModel;
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? TriageQueueViewModel();
    _viewModel.addListener(_onQueueChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onQueueChanged);
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _onQueueChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _recordDecision(TriageDecision decision) async {
    final activeCase = _viewModel.currentCase;
    if (activeCase == null) return;
    setState(() => _dragOffset = 0);
    _viewModel.applyDecision(decision);

    if (decision == TriageDecision.fraud) {
      await _showFraudStopped(activeCase);
    }
  }

  Future<void> _showFraudStopped(TriageCase triageCase) async {
    final remaining =
        (_viewModel.displayTotalCount - _viewModel.reviewedCount)
            .clamp(0, _viewModel.displayTotalCount);
    final action = await Navigator.of(context).push<FraudStoppedAction>(
      MaterialPageRoute<FraudStoppedAction>(
        builder: (_) => FraudStoppedScreen(
          triageCase: triageCase,
          remainingCasesCount: remaining,
        ),
      ),
    );
    if (!mounted) return;
    if (action == FraudStoppedAction.undo) {
      _handleUndo();
    }
  }

  void _handleUndo() {
    if (!_viewModel.canUndo) return;
    setState(() => _dragOffset = 0);
    _viewModel.undoLast();
  }

  Future<void> _openFullCase(TriageCase triageCase) async {
    final decision = await Navigator.of(context).push<TriageDecision>(
      MaterialPageRoute<TriageDecision>(
        builder: (_) => CaseDetailsScreen(triageCase: triageCase),
      ),
    );
    if (!mounted || decision == null) return;
    final applied = _viewModel.applyDecisionIfActive(triageCase.id, decision);
    if (applied && decision == TriageDecision.fraud) {
      await _showFraudStopped(triageCase);
    }
  }

  Future<void> _openVerification(TriageCase triageCase) async {
    final result = await Navigator.of(context).push<TriageDecision>(
      MaterialPageRoute<TriageDecision>(
        builder: (_) => VerificationScreen(triageCase: triageCase),
      ),
    );
    if (!mounted || result == null) return;
    _viewModel.applyDecisionIfActive(triageCase.id, result);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset = (_dragOffset + details.delta.dx).clamp(-160.0, 160.0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    const commitThreshold = 85.0;
    if (_dragOffset >= commitThreshold) {
      _recordDecision(TriageDecision.legit);
    } else if (_dragOffset <= -commitThreshold) {
      _recordDecision(TriageDecision.fraud);
    } else {
      setState(() => _dragOffset = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);
    final activeCase = _viewModel.currentCase;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                pagePadding.left,
                AppSpacing.md,
                pagePadding.right,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TriageTopBar(
                    caseNumber: _viewModel.currentDisplayNumber,
                    totalCases: _viewModel.displayTotalCount,
                    progress: _viewModel.progressFraction,
                    canUndo: _viewModel.canUndo,
                    onClose: () => Navigator.of(context).maybePop(),
                    onUndo: _viewModel.canUndo ? _handleUndo : null,
                  ),
                  SizedBox(height: scale * 16),
                  Expanded(
                    child: activeCase == null
                        ? _CompletedQueueCard(
                            viewModel: _viewModel,
                            onReset: _viewModel.reset,
                            onUndo: _viewModel.canUndo ? _handleUndo : null,
                          )
                        : _buildStackedCaseDeck(activeCase, scale),
                  ),
                  if (activeCase != null) ...[
                    SizedBox(height: scale * 14),
                    TriageDecisionBar(
                      onLegit: () => _recordDecision(TriageDecision.legit),
                      onOtp: () => _openVerification(activeCase),
                      onFraud: () => _recordDecision(TriageDecision.fraud),
                      helperCaption:
                          'Swipe right for legit · left for fraud · message sends an OTP',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStackedCaseDeck(TriageCase activeCase, double scale) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 8),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: -8,
                    height: 36,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppRadii.xl),
                        border: Border.all(color: AppColors.border),
                      ),
                    ),
                  ),
                  GestureDetector(
                    key: const ValueKey('triage-swipe-card'),
                    onHorizontalDragUpdate: _onDragUpdate,
                    onHorizontalDragEnd: _onDragEnd,
                    child: AnimatedContainer(
                      duration: _dragOffset == 0
                          ? const Duration(milliseconds: 180)
                          : Duration.zero,
                      curve: Curves.easeOut,
                      transform: Matrix4.translationValues(_dragOffset, 0, 0)
                        ..rotateZ(_dragOffset * 0.0005),
                      transformAlignment: Alignment.center,
                      child: _TriageCaseCard(
                        triageCase: activeCase,
                        scale: scale,
                        dragOffset: _dragOffset,
                        onOpenFullCase: () => _openFullCase(activeCase),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TriageTopBar extends StatelessWidget {
  const _TriageTopBar({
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

class _TriageCaseCard extends StatelessWidget {
  const _TriageCaseCard({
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
              SizedBox(height: scale * 18),
              const TriageSectionLabel('COST OF EACH ACTION'),
              SizedBox(height: scale * 10),
              TriageActionCostBars(costs: triageCase.actionCosts),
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

class _CompletedQueueCard extends StatelessWidget {
  const _CompletedQueueCard({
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
              const TriageStatusPill(
                label: 'Local preview complete',
                tone: TriageTone.teal,
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Sample queue reviewed',
                style: AppTypography.sectionTitle.copyWith(fontSize: 22),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'All ${viewModel.cases.length} temporary sample cases have been triaged locally. Decisions are not sent to a backend yet.',
                style: AppTypography.bodySmall.copyWith(height: 1.4),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.warm,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _QueueSummaryStat(
                      count: legitCount,
                      label: 'Legit',
                      color: AppColors.teal,
                    ),
                    _QueueSummaryStat(
                      count: fraudCount,
                      label: 'Fraud',
                      color: AppColors.red,
                    ),
                    _QueueSummaryStat(
                      count: otpCount,
                      label: 'OTP / Review',
                      color: AppColors.amber,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: 'Review sample cases again',
                onPressed: onReset,
              ),
              if (onUndo != null) ...[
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

class _QueueSummaryStat extends StatelessWidget {
  const _QueueSummaryStat({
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
