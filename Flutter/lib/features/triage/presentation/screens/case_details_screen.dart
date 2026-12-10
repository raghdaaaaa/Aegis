import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';

import '../../data/models/triage_models.dart';
import '../../data/view_model/case_details_view_model.dart';
import '../widgets/card_history_view.dart';
import '../widgets/case_details_widgets.dart';
import '../widgets/costs_view.dart';
import '../widgets/triage_shared_widgets.dart';
import 'verification_screen.dart';

export '../../data/models/triage_models.dart' show CaseDetailsTab;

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
  late final CaseDetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CaseDetailsViewModel(
      triageCase: widget.triageCase,
      initialTab: widget.initialTab,
    );
    _viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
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
    final viewModel = _viewModel;
    final triageCase = viewModel.triageCase;
    final isHistoryTab = viewModel.isHistoryTab;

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
                          title: viewModel.title,
                          statusLabel: viewModel.statusLabel,
                          onBack: () => Navigator.of(context).maybePop(),
                        ),
                        if (!isHistoryTab) ...[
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
                          const SizedBox(height: 5),
                          Text(
                            triageCase.merchant,
                            style: AppTypography.title.copyWith(
                              fontSize: 15.5,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            triageCase.metaLabel,
                            style: AppTypography.caption.copyWith(
                              fontSize: 11.5,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                        SizedBox(height: scale * 16),
                        SegmentedCaseTabs(
                          selectedTab: viewModel.selectedTab,
                          onChanged: viewModel.selectTab,
                        ),
                        SizedBox(height: scale * 16),
                        switch (viewModel.selectedTab) {
                          CaseDetailsTab.why => WhyTabContent(
                              triageCase: triageCase,
                              scale: scale,
                            ),
                          CaseDetailsTab.costs => CostsView(
                              costs: triageCase.costs,
                            ),
                          CaseDetailsTab.cardHistory => CardHistoryView(
                              history: triageCase.cardHistory,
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
