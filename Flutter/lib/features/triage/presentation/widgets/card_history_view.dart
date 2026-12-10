import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../data/models/triage_models.dart';
import 'triage_shared_widgets.dart';

class CardHistoryView extends StatelessWidget {
  const CardHistoryView({
    super.key,
    required this.history,
  });

  final CardHistorySummary history;

  @override
  Widget build(BuildContext context) {
    if (history.bars.isEmpty) {
      return const AppCard(
        padding: EdgeInsets.all(16),
        child: Text('Card history is not included in the prediction response.'),
      );
    }
    final scale = AppResponsive.scale(context, 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LastPaymentsChartCard(history: history, scale: scale),
        SizedBox(height: scale * 12),
        Row(
          children: [
            Expanded(
              child: _HistoryStatCard(
                value: history.paymentsIn24h,
                label: 'Payments in 24h',
                scale: scale,
              ),
            ),
            SizedBox(width: scale * 8),
            Expanded(
              child: _HistoryStatCard(
                value: history.timeSinceLast,
                label: 'Since last one',
                scale: scale,
              ),
            ),
            SizedBox(width: scale * 8),
            Expanded(
              child: _HistoryStatCard(
                value: history.usualDistance,
                label: 'Usual distance',
                scale: scale,
              ),
            ),
          ],
        ),
        SizedBox(height: scale * 18),
        Text(
          'Recent payments',
          style: AppTypography.title.copyWith(
            fontSize: 15.5,
            letterSpacing: -0.1,
          ),
        ),
        SizedBox(height: scale * 10),
        _RecentPaymentsCard(payments: history.recentPayments, scale: scale),
      ],
    );
  }
}

class _LastPaymentsChartCard extends StatelessWidget {
  const _LastPaymentsChartCard({
    required this.history,
    required this.scale,
  });

  final CardHistorySummary history;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final firstLabel =
        history.axisLabels.isNotEmpty ? history.axisLabels[0] : '';
    final middleLabel =
        history.axisLabels.length > 1 ? history.axisLabels[1] : '';
    final lastLabel =
        history.axisLabels.length > 2 ? history.axisLabels[2] : '';

    return AppCard(
      padding: EdgeInsets.all(scale * 16),
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LAST ${history.bars.length} PAYMENTS',
                      style: AppTypography.label.copyWith(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      history.averageLabel,
                      style: AppTypography.title.copyWith(
                        fontSize: 17,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TriageStatusPill(
                label: history.latestBadgeLabel,
                tone: TriageTone.red,
                horizontalPadding: 10,
                verticalPadding: 5,
                fontSize: 10.5,
              ),
            ],
          ),
          SizedBox(height: scale * 16),
          SizedBox(
            height: scale * 88,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final bar in history.bars)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.2),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: bar.fraction.clamp(0.10, 1.0),
                          widthFactor: 1.0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: bar.isLatest
                                  ? AppColors.red
                                  : const Color(0xFFD5D0C5),
                              borderRadius: BorderRadius.circular(3.5),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  firstLabel,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    letterSpacing: 0,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  middleLabel,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    letterSpacing: 0,
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  lastLabel,
                  textAlign: TextAlign.right,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryStatCard extends StatelessWidget {
  const _HistoryStatCard({
    required this.value,
    required this.label,
    required this.scale,
  });

  final String value;
  final String label;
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
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: AppTypography.title.copyWith(
                fontSize: 16,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              fontSize: 9.5,
              height: 1.2,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentPaymentsCard extends StatelessWidget {
  const _RecentPaymentsCard({
    required this.payments,
    required this.scale,
  });

  final List<RecentPayment> payments;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: scale * 16,
        vertical: scale * 4,
      ),
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: Column(
        children: [
          for (var i = 0; i < payments.length; i++) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: scale * 11),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          payments[i].merchant,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.label.copyWith(
                            color: AppColors.navy,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          payments[i].dateTimeCategory,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            fontSize: 10.5,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    payments[i].amountLabel,
                    style: AppTypography.label.copyWith(
                      color: payments[i].isHighlighted
                          ? AppColors.red
                          : AppColors.navy,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
            if (i != payments.length - 1)
              const Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}
