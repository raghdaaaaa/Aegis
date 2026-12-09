import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';
import '../../data/models/model_health_models.dart';
import '../../../triage/presentation/widgets/triage_shared_widgets.dart';

class MetricCard extends StatelessWidget {
  const MetricCard({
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

class OutcomeGrid extends StatelessWidget {
  const OutcomeGrid({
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
              child: OutcomeTile(stat: outcomes[0], scale: scale),
            ),
            SizedBox(width: scale * 8),
            Expanded(
              child: OutcomeTile(stat: outcomes[1], scale: scale),
            ),
          ],
        ),
        SizedBox(height: scale * 8),
        Row(
          children: [
            Expanded(
              child: OutcomeTile(stat: outcomes[2], scale: scale),
            ),
            SizedBox(width: scale * 8),
            Expanded(
              child: OutcomeTile(stat: outcomes[3], scale: scale),
            ),
          ],
        ),
      ],
    );
  }
}

class OutcomeTile extends StatelessWidget {
  const OutcomeTile({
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

class ComparedModelsTable extends StatelessWidget {
  const ComparedModelsTable({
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
            ModelTableRow(row: rows[i], scale: scale),
            if (i != rows.length - 1)
              const Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}

class ModelTableRow extends StatelessWidget {
  const ModelTableRow({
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
            child: MetricCell(value: row.precision),
          ),
          Expanded(
            flex: 2,
            child: MetricCell(value: row.recall),
          ),
          Expanded(
            flex: 2,
            child: MetricCell(value: row.f1, bold: row.isActive),
          ),
        ],
      ),
    );
  }
}

class MetricCell extends StatelessWidget {
  const MetricCell({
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
