import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../triage/presentation/widgets/triage_shared_widgets.dart';
import '../../data/data_sources/backend_status_data_source.dart';
import '../../data/models/model_health_models.dart';
import '../../data/view_model/model_health_view_model.dart';
import '../widgets/model_health_widgets.dart';

class ModelHealthScreen extends StatefulWidget {
  const ModelHealthScreen({
    super.key,
    this.summary = ModelHealthSummary.empty,
    this.dataSource,
    this.viewModel,
  });

  final ModelHealthSummary summary;
  final BackendStatusDataSource? dataSource;
  final ModelHealthViewModel? viewModel;

  @override
  State<ModelHealthScreen> createState() => _ModelHealthScreenState();
}

class _ModelHealthScreenState extends State<ModelHealthScreen> {
  late final ModelHealthViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ??
        ModelHealthViewModel(dataSource: widget.dataSource);
    _viewModel.addListener(_onChanged);
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onChanged);
    if (_ownsViewModel) _viewModel.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final padding = AppResponsive.pagePadding(context);
    final summary = _viewModel.summary;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                padding.left,
                AppSpacing.md,
                padding.right,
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
                          style: AppTypography.title.copyWith(fontSize: 16.5),
                        ),
                      ),
                      TriageStatusPill(
                        label: _viewModel.isHealthy ? 'Healthy' : 'Unavailable',
                        tone: _viewModel.isHealthy
                            ? TriageTone.teal
                            : TriageTone.red,
                      ),
                    ],
                  ),
                  SizedBox(height: scale * 14),
                  if (_viewModel.state == ModelHealthState.loading)
                    const AppCard(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    )
                  else if (_viewModel.state == ModelHealthState.error)
                    AppCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Could not load model status',
                              style: AppTypography.title),
                          const SizedBox(height: 6),
                          Text(_viewModel.errorMessage ?? 'Please try again.',
                              style: AppTypography.bodySmall),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: _viewModel.retry,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Retry'),
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    AppCard(
                      padding: EdgeInsets.all(scale * 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const TriageSectionLabel('ACTIVE MODEL'),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  summary.activeModelTitle,
                                  style: AppTypography.sectionTitle.copyWith(fontSize: 19),
                                ),
                              ),
                              Text(
                                summary.thresholdLabel,
                                style: AppTypography.label.copyWith(color: AppColors.muted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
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

                        ],
                      ),
                    ),
                    SizedBox(height: scale * 18),
                    Text(
                      'Test period outcomes',
                      style: AppTypography.title.copyWith(fontSize: 15),
                    ),
                    SizedBox(height: scale * 10),
                    OutcomeGrid(outcomes: summary.outcomes, scale: scale),
                    SizedBox(height: scale * 18),
                    Text(
                      'Compared models · 3-fold CV',
                      style: AppTypography.title.copyWith(fontSize: 15),
                    ),
                    SizedBox(height: scale * 10),
                    ComparedModelsTable(
                      rows: summary.comparedModels,
                      scale: scale,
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
}
