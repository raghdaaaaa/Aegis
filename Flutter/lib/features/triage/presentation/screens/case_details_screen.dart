import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';

import '../../data/models/triage_models.dart';
import '../widgets/card_history_view.dart';
import '../widgets/case_details_widgets.dart';
import '../widgets/costs_view.dart';
import '../widgets/triage_shared_widgets.dart';
import 'verification_screen.dart';

export '../widgets/case_details_widgets.dart' show CaseDetailsTab;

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
                          CaseDetailsTab.why => WhyTabContent(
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
                      otpLabel: 'OTP preview',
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
