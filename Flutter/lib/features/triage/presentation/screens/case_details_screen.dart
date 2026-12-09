import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../data/models/triage_models.dart';
import '../widgets/card_history_view.dart';
import '../widgets/case_details_widgets.dart';
import '../widgets/costs_view.dart';
import '../widgets/triage_shared_widgets.dart';
import 'verification_screen.dart';

enum CaseDetailsTab { why, costs, cardHistory }

class CaseDetailsScreen extends StatefulWidget {
  const CaseDetailsScreen({
    super.key,
    required this.triageCase,
    this.initialTab = CaseDetailsTab.why,
  });

  final TriageCase triageCase;
  final CaseDetailsTab initialTab;

  @override
  State<CaseDetailsScreen> createState() => _CaseDetailsScreenState();
}

class _CaseDetailsScreenState extends State<CaseDetailsScreen> {
  late CaseDetailsTab _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  void _handleDecision(TriageDecision decision) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(decision);
    }
  }

  Future<void> _openVerification() async {
    final result = await Navigator.of(context).push<TriageDecision>(
      MaterialPageRoute<TriageDecision>(
        builder: (_) => VerificationScreen(triageCase: widget.triageCase),
      ),
    );
    if (!mounted || result == null) return;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);
    final isHistoryTab = _selectedTab == CaseDetailsTab.cardHistory;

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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CaseDetailsTopBar(
                          title: isHistoryTab
                              ? 'Card ••${widget.triageCase.cardLast4}'
                              : 'Case ${widget.triageCase.id}',
                          statusLabel: isHistoryTab
                              ? null
                              : widget.triageCase.statusLabel,
                          onBack: () => Navigator.of(context).maybePop(),
                        ),
                        if (!isHistoryTab) ...[
                          SizedBox(height: scale * 16),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              widget.triageCase.amountLabel,
                              style: AppTypography.display.copyWith(
                                fontSize: 32,
                                height: 1.08,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            widget.triageCase.merchant,
                            style: AppTypography.title.copyWith(
                              fontSize: 15.5,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${widget.triageCase.category} · ${widget.triageCase.dateTimeLabel} · card ••${widget.triageCase.cardLast4}',
                            style: AppTypography.caption.copyWith(
                              fontSize: 11.5,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                        SizedBox(height: scale * 16),
                        SegmentedCaseTabs(
                          selectedTab: _selectedTab,
                          onChanged: (tab) =>
                              setState(() => _selectedTab = tab),
                        ),
                        SizedBox(height: scale * 16),
                        switch (_selectedTab) {
                          CaseDetailsTab.why => _WhyTabContent(
                              triageCase: widget.triageCase,
                              scale: scale,
                            ),
                          CaseDetailsTab.costs =>
                            CostsView(triageCase: widget.triageCase),
                          CaseDetailsTab.cardHistory => CardHistoryView(
                              history: widget.triageCase.cardHistory,
                            ),
                        },
                      ],
                    ),
                  ),
                ),
                if (!isHistoryTab)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      pagePadding.left,
                      AppSpacing.xs,
                      pagePadding.right,
                      AppSpacing.md,
                    ),
                    child: TriageDecisionBar(
                      onLegit: () => _handleDecision(TriageDecision.legit),
                      otpLabel: 'Send OTP',
                      onOtp: _openVerification,
                      onFraud: () => _handleDecision(TriageDecision.fraud),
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

class _WhyTabContent extends StatelessWidget {
  const _WhyTabContent({
    required this.triageCase,
    required this.scale,
  });

  final TriageCase triageCase;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: EdgeInsets.all(scale * 16),
          borderRadius: AppRadii.lg,
          boxShadow: subtleCardShadow(),
          child: Column(
            children: [
              for (var i = 0; i < triageCase.whyMetrics.length; i++) ...[
                _WhyMetricRow(metric: triageCase.whyMetrics[i]),
                if (i != triageCase.whyMetrics.length - 1)
                  SizedBox(height: scale * 16),
              ],
            ],
          ),
        ),
        SizedBox(height: scale * 12),
        AppCard(
          color: AppColors.warm,
          borderRadius: AppRadii.md,
          padding: EdgeInsets.all(scale * 14),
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
                child: Text.rich(
                  TextSpan(
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.navy,
                      fontSize: 12,
                      height: 1.4,
                      letterSpacing: 0,
                    ),
                    children: [
                      const TextSpan(
                        text: 'Unusual for this card ',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                        text:
                            '(anomaly model ${triageCase.anomalyScore.toStringAsFixed(2)}).\nKnown fraud pattern score is ${triageCase.fraudPatternScore.toStringAsFixed(2)}.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WhyMetricRow extends StatelessWidget {
  const _WhyMetricRow({required this.metric});

  final WhyMetric metric;

  @override
  Widget build(BuildContext context) {
    final markerColor = colorsForTone(toneForSignal(metric.level)).foreground;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                metric.title,
                style: AppTypography.label.copyWith(
                  color: AppColors.navy,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              metric.valueLabel,
              style: AppTypography.label.copyWith(
                color: AppColors.navy,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _RangeMarkerTrack(
          normalStart: metric.normalStart,
          normalEnd: metric.normalEnd,
          markerPosition: metric.markerPosition,
          markerColor: markerColor,
        ),
        const SizedBox(height: 6),
        Text(
          metric.usualLabel,
          style: AppTypography.caption.copyWith(
            fontSize: 10.5,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

class _RangeMarkerTrack extends StatelessWidget {
  const _RangeMarkerTrack({
    required this.normalStart,
    required this.normalEnd,
    required this.markerPosition,
    required this.markerColor,
  });

  final double normalStart;
  final double normalEnd;
  final double markerPosition;
  final Color markerColor;

  @override
  Widget build(BuildContext context) {
    const dotSize = 10.0;
    const trackHeight = 4.5;

    return SizedBox(
      height: 12,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final clampedStart = normalStart.clamp(0.0, 1.0);
          final clampedEnd = normalEnd.clamp(clampedStart, 1.0);
          final rangeLeft = clampedStart * width;
          final rangeWidth = (clampedEnd - clampedStart) * width;
          final dotLeft = (markerPosition.clamp(0.0, 1.0) * width - dotSize / 2)
              .clamp(0.0, (width - dotSize).clamp(0.0, width));

          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                width: width,
                height: trackHeight,
                decoration: BoxDecoration(
                  color: AppColors.warm,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Positioned(
                left: rangeLeft,
                width: rangeWidth,
                child: Container(
                  height: trackHeight,
                  decoration: BoxDecoration(
                    color: AppColors.teal.withAlpha(80),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Positioned(
                left: dotLeft,
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: markerColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 1.5),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
