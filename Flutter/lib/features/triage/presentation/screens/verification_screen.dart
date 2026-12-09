import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_button.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../data/models/triage_models.dart';
import '../../data/view_model/verification_view_model.dart';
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
                        _VerificationStatusCard(
                          status: status,
                          remainingText: _formatDuration(_viewModel.remaining),
                          progress: _viewModel.progressFraction,
                          resendCount: _viewModel.resendCount,
                          scale: scale,
                        ),
                        SizedBox(height: scale * 12),
                        _TransactionSummaryCard(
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
                        _VerificationProgressCard(
                          config: _viewModel.config,
                          status: status,
                          resendCount: _viewModel.resendCount,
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
                  child: _VerificationBottomBar(
                    status: status,
                    scale: scale,
                    onResend: _viewModel.resendCode,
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

class _VerificationStatusCard extends StatelessWidget {
  const _VerificationStatusCard({
    required this.status,
    required this.remainingText,
    required this.progress,
    required this.resendCount,
    required this.scale,
  });

  final VerificationStatus status;
  final String remainingText;
  final double progress;
  final int resendCount;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final ringColor = switch (status) {
      VerificationStatus.waiting => AppColors.amber,
      VerificationStatus.verified => AppColors.teal,
      VerificationStatus.expired => AppColors.red,
      VerificationStatus.escalated => AppColors.red,
    };

    final ringProgress = switch (status) {
      VerificationStatus.waiting => progress,
      VerificationStatus.verified => 1.0,
      VerificationStatus.expired => 0.0,
      VerificationStatus.escalated => 1.0,
    };

    final headline = switch (status) {
      VerificationStatus.waiting => 'Waiting for the cardholder',
      VerificationStatus.verified => 'Cardholder verified',
      VerificationStatus.expired => 'Verification code expired',
      VerificationStatus.escalated => 'Escalated to review',
    };

    final subtitle = switch (status) {
      VerificationStatus.waiting => resendCount > 0
          ? 'Code timer reset locally ($resendCount×) — no SMS backend connected'
          : 'One-time code sent by SMS to the number on file',
      VerificationStatus.verified =>
        'Confirmed in local preview — no SMS backend is connected yet',
      VerificationStatus.expired =>
        'No reply arrived before the verification window ended',
      VerificationStatus.escalated =>
        'Moved to manual review in local preview mode',
    };

    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: scale * 18,
        vertical: scale * 22,
      ),
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            SizedBox.square(
              dimension: scale * 106,
              child: CustomPaint(
                painter: _CountdownRingPainter(
                  progress: ringProgress,
                  activeColor: ringColor,
                  trackColor: AppColors.warm,
                ),
                child: Center(
                  child: switch (status) {
                    VerificationStatus.waiting => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            remainingText,
                            style: AppTypography.title.copyWith(
                              fontSize: 21,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'left',
                            style: AppTypography.caption.copyWith(
                              fontSize: 10.5,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                    VerificationStatus.verified => Icon(
                        Icons.check_rounded,
                        size: scale * 34,
                        color: AppColors.teal,
                      ),
                    VerificationStatus.expired => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '0:00',
                            style: AppTypography.title.copyWith(
                              fontSize: 20,
                              color: AppColors.red,
                            ),
                          ),
                          Text(
                            'expired',
                            style: AppTypography.caption.copyWith(
                              fontSize: 10,
                              color: AppColors.red,
                            ),
                          ),
                        ],
                      ),
                    VerificationStatus.escalated => Icon(
                        Icons.priority_high_rounded,
                        size: scale * 32,
                        color: AppColors.red,
                      ),
                  },
                ),
              ),
            ),
            SizedBox(height: scale * 16),
            Text(
              headline,
              textAlign: TextAlign.center,
              style: AppTypography.title.copyWith(
                fontSize: 16,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                fontSize: 11.5,
                height: 1.35,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountdownRingPainter extends CustomPainter {
  const _CountdownRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 8.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CountdownRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

class _TransactionSummaryCard extends StatelessWidget {
  const _TransactionSummaryCard({
    required this.triageCase,
    required this.scale,
  });

  final TriageCase triageCase;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: scale * 16,
        vertical: scale * 14,
      ),
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  triageCase.merchant,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(
                    color: AppColors.navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${triageCase.category} · ${triageCase.shortDateTimeLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    fontSize: 11,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            triageCase.amountLabel,
            style: AppTypography.display.copyWith(
              fontSize: 18,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

enum _StepVisualState { completed, activeAmber, activeRed, pending }

class _VerificationProgressCard extends StatelessWidget {
  const _VerificationProgressCard({
    required this.config,
    required this.status,
    required this.resendCount,
    required this.scale,
  });

  final OtpSessionConfig config;
  final VerificationStatus status;
  final int resendCount;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final step3State = switch (status) {
      VerificationStatus.waiting => _StepVisualState.activeAmber,
      VerificationStatus.verified => _StepVisualState.completed,
      VerificationStatus.expired => _StepVisualState.activeRed,
      VerificationStatus.escalated => _StepVisualState.pending,
    };

    final step3Title = switch (status) {
      VerificationStatus.waiting => 'Waiting for reply',
      VerificationStatus.verified => 'Reply confirmed',
      VerificationStatus.expired => 'No reply received',
      VerificationStatus.escalated => 'No reply received',
    };

    final step3Subtitle = switch (status) {
      VerificationStatus.waiting => 'Approve if the code is entered',
      VerificationStatus.verified => 'Cardholder approved in local preview',
      VerificationStatus.expired => 'Verification window expired',
      VerificationStatus.escalated => 'Skipped after manual escalation',
    };

    final step4State = switch (status) {
      VerificationStatus.waiting => _StepVisualState.pending,
      VerificationStatus.verified => _StepVisualState.pending,
      VerificationStatus.expired => _StepVisualState.activeAmber,
      VerificationStatus.escalated => _StepVisualState.activeRed,
    };

    const step4Title = 'Escalate to review';

    final step4Subtitle = switch (status) {
      VerificationStatus.waiting => 'If the code expires or is wrong',
      VerificationStatus.verified => 'Not needed after confirmation',
      VerificationStatus.expired => 'Ready for analyst review',
      VerificationStatus.escalated => 'Queued for analyst review locally',
    };

    final steps = [
      (
        title: config.flaggedTitle,
        subtitle: config.flaggedSubtitle,
        state: _StepVisualState.completed,
      ),
      (
        title: resendCount > 0 ? 'Code resent ($resendCount×)' : 'Code sent',
        subtitle: config.codeSentSubtitle,
        state: _StepVisualState.completed,
      ),
      (
        title: step3Title,
        subtitle: step3Subtitle,
        state: step3State,
      ),
      (
        title: step4Title,
        subtitle: step4Subtitle,
        state: step4State,
      ),
    ];

    return AppCard(
      padding: EdgeInsets.all(scale * 16),
      borderRadius: AppRadii.lg,
      boxShadow: subtleCardShadow(),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            _ProgressStepRow(
              title: steps[i].title,
              subtitle: steps[i].subtitle,
              visualState: steps[i].state,
            ),
            if (i != steps.length - 1) SizedBox(height: scale * 14),
          ],
        ],
      ),
    );
  }
}

class _ProgressStepRow extends StatelessWidget {
  const _ProgressStepRow({
    required this.title,
    required this.subtitle,
    required this.visualState,
  });

  final String title;
  final String subtitle;
  final _StepVisualState visualState;

  @override
  Widget build(BuildContext context) {
    final isMuted = visualState == _StepVisualState.pending;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: _StepIndicator(visualState: visualState),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.label.copyWith(
                  color: isMuted ? AppColors.muted : AppColors.navy,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTypography.caption.copyWith(
                  fontSize: 10.5,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.visualState});

  final _StepVisualState visualState;

  @override
  Widget build(BuildContext context) {
    return switch (visualState) {
      _StepVisualState.completed => Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: AppColors.tealTint,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 13,
            color: AppColors.teal,
          ),
        ),
      _StepVisualState.activeAmber => Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.amber, width: 2.2),
          ),
        ),
      _StepVisualState.activeRed => Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: AppColors.redTint,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.priority_high_rounded,
            size: 12,
            color: AppColors.red,
          ),
        ),
      _StepVisualState.pending => Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: AppColors.warm,
            shape: BoxShape.circle,
          ),
        ),
    };
  }
}

class _VerificationBottomBar extends StatelessWidget {
  const _VerificationBottomBar({
    required this.status,
    required this.scale,
    required this.onResend,
    required this.onEscalate,
    required this.onCompleteVerified,
    required this.onCompleteEscalated,
  });

  final VerificationStatus status;
  final double scale;
  final VoidCallback onResend;
  final VoidCallback onEscalate;
  final VoidCallback onCompleteVerified;
  final VoidCallback onCompleteEscalated;

  @override
  Widget build(BuildContext context) {
    if (status == VerificationStatus.verified) {
      return AppPrimaryButton(
        label: 'Done',
        onPressed: onCompleteVerified,
      );
    }

    if (status == VerificationStatus.escalated) {
      return Row(
        children: [
          Expanded(
            child: AppSecondaryButton(
              label: 'Resend code',
              onPressed: onResend,
            ),
          ),
          SizedBox(width: scale * 10),
          Expanded(
            child: AppPrimaryButton(
              label: 'Back to case',
              onPressed: onCompleteEscalated,
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: scale * 46,
            child: OutlinedButton(
              onPressed: onResend,
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.navy,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                textStyle: AppTypography.button.copyWith(
                  fontSize: 13.5,
                  letterSpacing: 0,
                ),
              ),
              child: const Text('Resend code'),
            ),
          ),
        ),
        SizedBox(width: scale * 10),
        Expanded(
          child: SizedBox(
            height: scale * 46,
            child: FilledButton(
              onPressed: onEscalate,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                textStyle: AppTypography.button.copyWith(
                  fontSize: 13.5,
                  color: AppColors.white,
                  letterSpacing: 0,
                ),
              ),
              child: const Text('Escalate now'),
            ),
          ),
        ),
      ],
    );
  }
}
