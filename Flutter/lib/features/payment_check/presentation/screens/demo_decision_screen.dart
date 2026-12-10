import 'dart:async';

import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../triage/data/models/cost_policy.dart';
import '../../../triage/presentation/widgets/costs_view.dart';
import '../../../triage/presentation/widgets/triage_shared_widgets.dart';
import '../../data/data_sources/demo_transaction_data_source.dart';
import '../../data/models/demo_transaction_models.dart';
import '../../data/view_model/demo_transaction_view_model.dart';

class DemoDecisionScreen extends StatefulWidget {
  const DemoDecisionScreen({
    super.key,
    required this.result,
    this.dataSource,
    this.viewModel,
  });

  final DemoPrediction result;
  final DemoTransactionDataSource? dataSource;
  final DemoTransactionViewModel? viewModel;

  @override
  State<DemoDecisionScreen> createState() => _DemoDecisionScreenState();
}

class _DemoDecisionScreenState extends State<DemoDecisionScreen> {
  late final DemoTransactionViewModel _viewModel;
  late final bool _ownsViewModel;

  DemoPrediction get result => widget.result;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel =
        widget.viewModel ?? DemoTransactionViewModel(dataSource: widget.dataSource);
    _viewModel.addListener(_onViewModelChanged);
    _viewModel.showPrediction(result);
    unawaited(_viewModel.loadDecisionFor(result.transaction.id));
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    if (_ownsViewModel) _viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _record(String decision) async {
    final saved = await _viewModel.recordDecisionFor(
      result.transaction.id,
      decision,
    );
    if (!mounted || !saved) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Analyst decision saved')),
    );
  }

  TriageTone _toneFor(String decision) => switch (decision) {
        'fraud' => TriageTone.red,
        'legit' => TriageTone.teal,
        'otp_sent' || 'escalated' => TriageTone.amber,
        _ => TriageTone.neutral,
      };

  Color get _recommendationTint => switch (_viewModel.costs?.recommendedAction) {
        CostAction.review => AppColors.redTint,
        CostAction.verify => AppColors.amberTint,
        CostAction.allow => AppColors.tealTint,
        null => AppColors.warm,
      };

  Color get _recommendationColor =>
      switch (_viewModel.costs?.recommendedAction) {
        CostAction.review => AppColors.red,
        CostAction.verify => AppColors.amber,
        CostAction.allow => AppColors.teal,
        null => AppColors.navy,
      };

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final padding = AppResponsive.pagePadding(context);
    final viewModel = _viewModel;
    final costs = viewModel.costs;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      padding.left,
                      AppSpacing.md,
                      padding.right,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Back',
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(Icons.chevron_left_rounded),
                            ),
                            Text(
                              'Decision',
                              style: AppTypography.title.copyWith(fontSize: 17),
                            ),
                          ],
                        ),
                        SizedBox(height: scale * 14),
                        AppCard(
                          color: _recommendationTint,
                          padding: EdgeInsets.all(scale * 18),
                          borderRadius: AppRadii.lg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'RECOMMENDED',
                                style: AppTypography.label.copyWith(
                                  color: _recommendationColor,
                                  fontSize: 10,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                costs?.recommendedLabel ?? 'Decision unavailable',
                                style: AppTypography.sectionTitle.copyWith(
                                  fontSize: 24,
                                  color: _recommendationColor,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                viewModel.riskHeadline ?? '',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.navy,
                                ),
                              ),
                              if (viewModel.recommendationCostLine != null) ...[
                                const SizedBox(height: 9),
                                Text(
                                  viewModel.recommendationCostLine!,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.navy,
                                  ),
                                ),
                              ],
                              if (viewModel.riskFrequencyLabel != null) ...[
                                const SizedBox(height: 12),
                                TriageStatusPill(
                                  label: viewModel.riskFrequencyLabel!,
                                  tone: _viewModel.riskIsHigh
                                      ? TriageTone.red
                                      : TriageTone.teal,
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: scale * 12),
                        AppCard(
                          padding: EdgeInsets.all(scale * 16),
                          borderRadius: AppRadii.lg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                viewModel.amountLabel ?? '',
                                style: AppTypography.display.copyWith(
                                  fontSize: 27,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                viewModel.merchantLabel ?? '',
                                style: AppTypography.body,
                              ),
                              Text(
                                viewModel.transactionCaptionLabel ?? '',
                                style: AppTypography.caption,
                              ),
                              const SizedBox(height: 14),
                              for (final row in viewModel.decisionMetricRows)
                                _MetricRow(label: row.label, value: row.value),
                            ],
                          ),
                        ),
                        SizedBox(height: scale * 12),
                        AppCard(
                          padding: EdgeInsets.all(scale * 16),
                          borderRadius: AppRadii.lg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Model scores',
                                style: AppTypography.sectionTitle.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 10),
                              for (final row in viewModel.decisionScoreRows)
                                _MetricRow(
                                  label: row.label,
                                  value: row.value,
                                  valueColor: row.isHighRisk
                                      ? AppColors.red
                                      : AppColors.teal,
                                ),
                            ],
                          ),
                        ),
                        if (viewModel.mainReasonLabel != null) ...[
                          SizedBox(height: scale * 12),
                          AppCard(
                            padding: EdgeInsets.all(scale * 15),
                            child: Text(
                              viewModel.mainReasonLabel!,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                        ],
                        if (costs != null) ...[
                          SizedBox(height: scale * 12),
                          CostsView(costs: costs),
                        ],
                        SizedBox(height: scale * 12),
                        AppCard(
                          padding: EdgeInsets.all(scale * 16),
                          borderRadius: AppRadii.lg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const TriageSectionLabel('ANALYST DECISION'),
                              if (viewModel.savedDecision != null) ...[
                                const SizedBox(height: 7),
                                TriageStatusPill(
                                  label:
                                      'Recorded · ${viewModel.savedDecision!.label}',
                                  tone: _toneFor(
                                      viewModel.savedDecision!.decision),
                                  icon: Icons.check_circle_outline_rounded,
                                ),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                'Record your decision',
                                style: AppTypography.sectionTitle.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'The model prediction above is not an analyst decision. Your choice is saved to the backend decision history.',
                                style: AppTypography.bodySmall,
                              ),
                              if (viewModel.decisionSaveError != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Could not save this decision: ${viewModel.decisionSaveError}',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.red,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
                              TriageDecisionBar(
                                onLegit: viewModel.isSavingDecision
                                    ? null
                                    : () => _record('legit'),
                                onOtp: viewModel.isSavingDecision
                                    ? null
                                    : () => _record('otp_sent'),
                                onFraud: viewModel.isSavingDecision
                                    ? null
                                    : () => _record('fraud'),
                                otpLabel: 'OTP preview',
                                helperCaption: viewModel.isSavingDecision
                                    ? 'Saving decision…'
                                    : 'Decisions are stored by the backend',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    padding.left,
                    AppSpacing.xs,
                    padding.right,
                    AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          child: const Text('Check another'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: viewModel.isSavingDecision
                              ? null
                              : () => _record('escalated'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.navy,
                          ),
                          child: const Text('Add to queue'),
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

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTypography.bodySmall)),
          Text(
            value,
            style: AppTypography.label.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}
