import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_button.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../data/models/triage_models.dart';
import '../../data/view_model/verification_view_model.dart';
import '../widgets/triage_queue_widgets.dart';
import '../widgets/triage_shared_widgets.dart';
import '../widgets/verification_widgets.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({
    super.key,
    this.triageCase,
    this.viewModel,
  });

  /// The case under verification; ignored when [viewModel] is supplied.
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
    final injected = widget.viewModel;
    _ownsViewModel = injected == null;
    _viewModel = injected ??
        VerificationViewModel(
          triageCase: widget.triageCase ??
              (throw StateError('Provide either triageCase or viewModel')),
        );
    _viewModel.addListener(_onViewModelChanged);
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

  void _restartPreview() {
    _viewModel.restartPreview();
  }

  void _escalateNow() {
    _viewModel.escalateNow();
  }

  void _finish(TriageDecision decision) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop(decision);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = _viewModel;
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);
    final status = viewModel.status;
    final tone = switch (status) {
      VerificationStatus.waiting => TriageTone.amber,
      VerificationStatus.verified => TriageTone.teal,
      VerificationStatus.expired => TriageTone.amber,
      VerificationStatus.escalated => TriageTone.red,
    };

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
                  TriageTopBar(
                    caseLabel: viewModel.triageCase.caseTitleLabel,
                    progress: 1,
                    canUndo: false,
                    onClose: () => Navigator.of(context).maybePop(),
                    onUndo: null,
                  ),
                  SizedBox(height: scale * 24),
                  Center(
                    child: TriageStatusPill(
                      label: viewModel.badgeLabel,
                      tone: tone,
                    ),
                  ),
                  SizedBox(height: scale * 26),
                  Center(
                    child: OtpCountdownRing(
                      remainingLabel: viewModel.remainingLabel,
                      progress: viewModel.progressFraction,
                      tone: tone,
                      showMinutesSuffix: true,
                    ),
                  ),
                  SizedBox(height: scale * 24),
                  Text(
                    viewModel.headline,
                    textAlign: TextAlign.center,
                    style: AppTypography.sectionTitle.copyWith(fontSize: 21),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    viewModel.subtitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(height: 1.4),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  // The OTP provider is not connected; the note keeps the
                  // countdown from being read as a real SMS round trip.
                  Text(
                    viewModel.previewNote,
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      letterSpacing: 0,
                    ),
                  ),
                  SizedBox(height: scale * 22),
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    borderRadius: AppRadii.lg,
                    boxShadow: subtleCardShadow(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TriageStatusPill(
                          label: viewModel.codeSentLabel,
                          tone: TriageTone.amber,
                          icon: Icons.sms_outlined,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          viewModel.triageCase.amountLabel,
                          style: AppTypography.display.copyWith(
                            fontSize: 26,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          viewModel.triageCase.merchant,
                          style: AppTypography.title.copyWith(fontSize: 14.5),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          viewModel.triageCase.metaLabel,
                          style: AppTypography.caption.copyWith(
                            fontSize: 11.5,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: scale * 18),
                  const TriageSectionLabel('PROGRESS'),
                  SizedBox(height: scale * 10),
                  VerificationProgressCard(steps: viewModel.steps),
                  SizedBox(height: scale * 18),
                  const TriageSectionLabel('WHY OTP IS CHEAPER'),
                  SizedBox(height: scale * 10),
                  AppCard(
                    color: AppColors.amberTint,
                    borderRadius: AppRadii.md,
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      viewModel.costLineLabel,
                      style: AppTypography.caption.copyWith(
                        fontSize: 12,
                        height: 1.45,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  SizedBox(height: scale * 24),
                  if (status == VerificationStatus.waiting ||
                      status == VerificationStatus.expired) ...[
                    AppSecondaryButton(
                      label: 'Resend code',
                      onPressed: _restartPreview,
                    ),
                    const SizedBox(height: 10),
                    AppPrimaryButton(
                      label: 'Escalate now',
                      onPressed: _escalateNow,
                    ),
                  ] else if (status == VerificationStatus.verified) ...[
                    AppPrimaryButton(
                      label: 'Confirm fraud',
                      onPressed: () => _finish(TriageDecision.fraud),
                    ),
                    const SizedBox(height: 10),
                    AppSecondaryButton(
                      label: 'Back to case',
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ] else ...[
                    AppPrimaryButton(
                      label: 'Escalate to review',
                      onPressed: _escalateNow,
                    ),
                    const SizedBox(height: 10),
                    AppSecondaryButton(
                      label: 'Back to case',
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                  if (status == VerificationStatus.escalated) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: TextButton(
                        onPressed: () => _finish(TriageDecision.escalated),
                        child: Text(
                          'Record review decision and return',
                          style: AppTypography.label.copyWith(
                            color: AppColors.navy,
                            letterSpacing: 0,
                          ),
                        ),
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
}
