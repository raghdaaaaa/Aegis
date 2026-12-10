import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../triage/presentation/widgets/triage_shared_widgets.dart';
import '../../data/data_sources/backend_status_data_source.dart';
import '../../data/models/backend_status.dart';
import '../../data/models/model_health_models.dart';
import '../widgets/model_health_widgets.dart';

class ModelHealthScreen extends StatefulWidget {
  const ModelHealthScreen({
    super.key,
    this.summary = ModelHealthSummary.empty,
    this.dataSource,
  });

  final ModelHealthSummary summary;
  final BackendStatusDataSource? dataSource;

  @override
  State<ModelHealthScreen> createState() => _ModelHealthScreenState();
}

class _ModelHealthScreenState extends State<ModelHealthScreen> {
  late final BackendStatusDataSource _dataSource;
  late final bool _ownsDataSource;
  late final Future<BackendStatus> _statusFuture;

  @override
  void initState() {
    super.initState();
    _ownsDataSource = widget.dataSource == null;
    _dataSource = widget.dataSource ?? BackendStatusDataSource();
    _statusFuture = _dataSource.getStatus();
  }

  @override
  void dispose() {
    if (_ownsDataSource) {
      _dataSource.dispose();
    }
    super.dispose();
  }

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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.title.copyWith(
                            fontSize: 16.5,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FutureBuilder<BackendStatus>(
                        future: _statusFuture,
                        builder: (context, snapshot) {
                          final waiting = snapshot.connectionState == ConnectionState.waiting;
                          final unavailable = snapshot.hasError || !snapshot.hasData;
                          final ready = !waiting && !unavailable && snapshot.data!.predictionReady;
                          return TriageStatusPill(
                            label: waiting
                                ? 'Checking'
                                : unavailable
                                    ? 'Unavailable'
                                    : ready
                                        ? 'Ready'
                                        : 'Needs attention',
                            tone: waiting
                                ? TriageTone.neutral
                                : unavailable
                                    ? TriageTone.red
                                    : ready
                                        ? TriageTone.teal
                                        : TriageTone.amber,
                            horizontalPadding: 11,
                            verticalPadding: 5,
                            fontSize: 11,
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: scale * 12),
                  FutureBuilder<BackendStatus>(
                    future: _statusFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const _BackendStatusCard(
                          title: 'Connecting to backend',
                          apiLabel: 'Checking',
                          modelLabel: 'Checking',
                          datasetLabel: 'Checking',
                          predictionLabel: 'Checking',
                          isLoading: true,
                        );
                      }

                      if (snapshot.hasError || !snapshot.hasData) {
                        return const _BackendStatusCard(
                          title: 'Backend connection unavailable',
                          apiLabel: 'Unavailable',
                          modelLabel: 'Unknown',
                          datasetLabel: 'Unknown',
                          predictionLabel: 'Unavailable',
                        );
                      }

                      final status = snapshot.data!;
                      return _BackendStatusCard(
                        title: 'Backend status',
                        apiLabel: status.apiStatus == 'online'
                            ? 'Online'
                            : _statusLabel(status.apiStatus),
                        modelLabel: _statusLabel(status.modelStatus),
                        datasetLabel: _statusLabel(status.datasetStatus),
                        predictionLabel:
                            status.predictionReady ? 'Ready' : 'Not ready',
                        missingFiles: status.missingFiles,
                      );
                    },
                  ),
                  if (widget.summary.activeModelTitle != 'Model details unavailable') ...[
                    SizedBox(height: scale * 12),
                    AppCard(
                      padding: EdgeInsets.all(scale * 16),
                      borderRadius: AppRadii.lg,
                      boxShadow: subtleCardShadow(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const TriageSectionLabel('ACTIVE MODEL'),
                          const SizedBox(height: 5),
                          Text(
                            widget.summary.activeModelTitle,
                            style: AppTypography.title.copyWith(
                              fontSize: 16.5,
                              letterSpacing: -0.2,
                            ),
                          ),
                          if (widget.summary.trainingWindowLabel.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              widget.summary.trainingWindowLabel,
                              style: AppTypography.caption.copyWith(
                                fontSize: 11,
                                height: 1.35,
                                letterSpacing: 0,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (widget.summary.metrics.isNotEmpty) ...[
                    SizedBox(height: scale * 12),
                    Row(
                      children: [
                        for (var i = 0; i < widget.summary.metrics.length; i++) ...[
                          Expanded(
                            child: MetricCard(
                              metric: widget.summary.metrics[i],
                              scale: scale,
                            ),
                          ),
                          if (i != widget.summary.metrics.length - 1)
                            SizedBox(width: scale * 8),
                        ],
                      ],
                    ),
                  ],
                  if (widget.summary.outcomes.isNotEmpty) ...[
                    SizedBox(height: scale * 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Test period outcomes',
                            style: AppTypography.title.copyWith(
                              fontSize: 15,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ),
                        Text(
                          widget.summary.thresholdLabel,
                          style: AppTypography.caption.copyWith(
                            fontSize: 10.5,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: scale * 10),
                    OutcomeGrid(
                      outcomes: widget.summary.outcomes,
                      scale: scale,
                    ),
                  ],
                  if (widget.summary.comparedModels.isNotEmpty) ...[
                    SizedBox(height: scale * 18),
                    Text(
                      'Compared models',
                      style: AppTypography.title.copyWith(
                        fontSize: 15,
                        letterSpacing: -0.1,
                      ),
                    ),
                    SizedBox(height: scale * 10),
                    ComparedModelsTable(
                      rows: widget.summary.comparedModels,
                      scale: scale,
                    ),
                  ],
                  if (widget.summary.calibrationNote.isNotEmpty) ...[
                    SizedBox(height: scale * 12),
                    AppCard(
                      color: AppColors.warm,
                      borderRadius: AppRadii.md,
                      padding: EdgeInsets.all(scale * 13),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 17,
                            color: AppColors.teal,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              widget.summary.calibrationNote,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.navy,
                                fontSize: 11.5,
                                height: 1.35,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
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

  String _statusLabel(String value) {
    if (value == 'online' || value == 'ready') return 'Ready';
    if (value == 'not_available') return 'Not available';
    return value.replaceAll('_', ' ');
  }
}

class _BackendStatusCard extends StatelessWidget {
  const _BackendStatusCard({
    required this.title,
    required this.apiLabel,
    required this.modelLabel,
    required this.datasetLabel,
    required this.predictionLabel,
    this.missingFiles = const [],
    this.isLoading = false,
  });

  final String title;
  final String apiLabel;
  final String modelLabel;
  final String datasetLabel;
  final String predictionLabel;
  final List<String> missingFiles;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.title.copyWith(
                    fontSize: 14,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _StatusLine(label: 'API', value: apiLabel),
          const SizedBox(height: 7),
          _StatusLine(label: 'Model files', value: modelLabel),
          const SizedBox(height: 7),
          _StatusLine(label: 'Dataset', value: datasetLabel),
          const SizedBox(height: 7),
          _StatusLine(label: 'Fraud prediction', value: predictionLabel),
          if (missingFiles.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Missing files: ${missingFiles.join(', ')}',
              style: AppTypography.caption.copyWith(
                color: AppColors.muted,
                fontSize: 10.5,
                height: 1.35,
                letterSpacing: 0,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isReady = value == 'Ready' || value == 'Online';
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.muted,
              fontSize: 11,
              letterSpacing: 0,
            ),
          ),
        ),
        Text(
          value,
          style: AppTypography.label.copyWith(
            color: isReady ? AppColors.teal : AppColors.navy,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}
