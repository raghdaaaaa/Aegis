import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../triage/presentation/widgets/triage_shared_widgets.dart';
import '../../data/data_sources/model_health_sample_data_source.dart';
import '../../data/models/model_health_models.dart';

class ModelHealthScreen extends StatelessWidget {
  const ModelHealthScreen({
    super.key,
    this.summary = ModelHealthSampleDataSource.summary,
  });

  final ModelHealthSummary summary;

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
                      TriageStatusPill(
                        label: summary.statusLabel,
                        tone: TriageTone.teal,
                        horizontalPadding: 11,
                        verticalPadding: 5,
                        fontSize: 11,
                      ),
                    ],
                  ),
                  SizedBox(height: scale * 16),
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
                          summary.activeModelTitle,
                          style: AppTypography.title.copyWith(
                            fontSize: 16.5,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          summary.trainingWindowLabel,
                          style: AppTypography.caption.copyWith(
                            fontSize: 11,
                            height: 1.35,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: scale * 12),
                  Row(
                    children: [
                      for (var i = 0; i < summary.metrics.length; i++) ...[
                        Expanded(
                          child: _MetricCard(
                            metric: summary.metrics[i],
                            scale: scale,
                          ),
                        ),
                        if (i != summary.metrics.length - 1)
                          SizedBox(width: scale * 8),
                      ],
                    ],
                  ),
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
                        summary.thresholdLabel,
                        style: AppTypography.caption.copyWith(
                          fontSize: 10.5,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: scale * 10),
                  _OutcomeGrid(outcomes: summary.outcomes, scale: scale),
                  SizedBox(height: scale * 18),
                  Text(
                    'Compared models · 3-fold CV',
                    style: AppTypography.title.copyWith(
                      fontSize: 15,
                      letterSpacing: -0.1,
                    ),
                  ),
                  SizedBox(height: scale * 10),
                  _ComparedModelsTable(
                    rows: summary.comparedModels,
                    scale: scale,
                  ),
                  SizedBox(height: scale * 12),
                  AppCard(
                    color: AppColors.warm,
                    borderRadius: AppRadii.md,
                    padding: EdgeInsets.all(scale * 13),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 17,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            summary.calibrationNote,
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.metric,
    required this.scale,
  });

  final ModelHealthMetric metric;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: scale * 10,
        vertical: scale * 12,
      ),
      borderRadius: AppRadii.md,
      boxShadow: subtleCardShadow(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              metric.valueLabel,
              maxLines: 1,
              style: AppTypography.title.copyWith(
                fontSize: 16.5,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            metric.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              fontSize: 10,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _OutcomeGrid extends StatelessWidget {
  const _OutcomeGrid({
    required this.outcomes,
    required this.scale,
  });

  final List<ModelOutcomeStat> outcomes;
  final double scale;

  @override
  Widget build(BuildContext context) {
    if (outcomes.length < 4) return const SizedBox.shrink();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _OutcomeTile(stat: outcomes[0], scale: scale),
            ),
            SizedBox(width: scale * 8),
            Expanded(
              child: _OutcomeTile(stat: outcomes[1], scale: scale),
            ),
          ],
        ),
        SizedBox(height: scale * 8),
        Row(
          children: [
            Expanded(
              child: _OutcomeTile(stat: outcomes[2], scale: scale),
            ),
            SizedBox(width: scale * 8),
            Expanded(
              child: _OutcomeTile(stat: outcomes[3], scale: scale),
            ),
          ],
        ),
      ],
    );
  }
}

class _OutcomeTile extends StatelessWidget {
  const _OutcomeTile({
    required this.stat,
    required this.scale,
  });

  final ModelOutcomeStat stat;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final background = colorsForTone(toneForSignal(stat.level)).background;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: scale * 12,
        vertical: scale * 14,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              stat.countLabel,
              maxLines: 1,
              style: AppTypography.title.copyWith(
                fontSize: 17,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            stat.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              fontSize: 10,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparedModelsTable extends StatelessWidget {
  const _ComparedModelsTable({
    required this.rows,
    required this.scale,
  });

  final List<ComparedModelRow> rows;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: scale * 14,
        vertical: scale * 10,
      ),
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: scale * 6),
            child: Row(
              children: const [
                Expanded(
                  flex: 5,
                  child: TriageSectionLabel('MODEL'),
                ),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TriageSectionLabel('PREC'),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TriageSectionLabel('RECALL'),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TriageSectionLabel('F1'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          for (var i = 0; i < rows.length; i++) ...[
            _ModelTableRow(row: rows[i], scale: scale),
            if (i != rows.length - 1)
              const Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}

class _ModelTableRow extends StatelessWidget {
  const _ModelTableRow({
    required this.row,
    required this.scale,
  });

  final ComparedModelRow row;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final nameColor = row.isActive ? AppColors.teal : AppColors.navy;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: scale * 10),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(
              row.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(
                color: nameColor,
                fontSize: 11.5,
                fontWeight: row.isActive ? FontWeight.w700 : FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: _MetricCell(value: row.precision),
          ),
          Expanded(
            flex: 2,
            child: _MetricCell(value: row.recall),
          ),
          Expanded(
            flex: 2,
            child: _MetricCell(value: row.f1, bold: row.isActive),
          ),
        ],
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.value,
    this.bold = false,
  });

  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Text(
        value,
        maxLines: 1,
        textAlign: TextAlign.right,
        style: AppTypography.caption.copyWith(
          color: AppColors.navy,
          fontSize: 11.5,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}
