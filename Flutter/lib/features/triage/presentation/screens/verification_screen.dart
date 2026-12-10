import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';

import '../../data/models/triage_models.dart';
import '../../data/view_model/verification_view_model.dart';
import '../widgets/verification_widgets.dart';
import '../widgets/triage_shared_widgets.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({
    super.key,
    this.triageCase,
    this.viewModel,
  });

  final TriageCase? triageCase;
  final VerificationViewModel? viewModel;

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  late final VerificationViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ??
        VerificationViewModel(triageCase: widget.triageCase!);
    _viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _finishWithResult(TriageDecision decision) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(decision);
    }
  }

  String _formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 3599);
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);
    final status = _viewModel.status;

    final badgeInfo = switch (status) {
      VerificationStatus.waiting => (label: 'Verify', tone: TriageTone.amber),
      VerificationStatus.verified => (label: 'Verified', tone: TriageTone.teal),
      VerificationStatus.expired => (label: 'Expired', tone: TriageTone.amber),
      VerificationStatus.escalated => (label: 'Review', tone: TriageTone.red),
    };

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
                                'Verification',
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
                              label: badgeInfo.label,
                              tone: badgeInfo.tone,
                              horizontalPadding: 11,
                              verticalPadding: 5,
                              fontSize: 11,
                            ),
                          ],
                        ),
                        SizedBox(height: scale * 16),
                        VerificationStatusCard(
                          status: status,
                          remainingText: _formatDuration(_viewModel.remaining),
                          progress: _viewModel.progressFraction,
                          previewRestartCount: _viewModel.previewRestartCount,
                          scale: scale,
                        ),
                        SizedBox(height: scale * 12),
                        TransactionSummaryCard(
                          triageCase: _viewModel.triageCase,
                          scale: scale,
                        ),
                        SizedBox(height: scale * 18),
                        Text(
                          'Progress',
                          style: AppTypography.title.copyWith(
                            fontSize: 15.5,
                            letterSpacing: -0.1,
                          ),
                        ),
                        SizedBox(height: scale * 10),
                        VerificationProgressCard(
                          config: _viewModel.config,
                          status: status,
                          previewRestartCount: _viewModel.previewRestartCount,
                          scale: scale,
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    pagePadding.left,
                    AppSpacing.xs,
                    pagePadding.right,
                    AppSpacing.md,
                  ),
                  child: VerificationBottomBar(
                    status: status,
                    scale: scale,
                    onRestartPreview: _viewModel.restartPreview,
                    onEscalate: _viewModel.escalateNow,
                    onCompleteVerified: () =>
                        _finishWithResult(TriageDecision.legit),
                    onCompleteEscalated: () =>
                        _finishWithResult(TriageDecision.escalated),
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
