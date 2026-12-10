import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/widgets/app_button.dart';
import 'package:aegis/core/widgets/app_card.dart';
import '../../data/models/triage_models.dart';
import '../widgets/triage_shared_widgets.dart';

class VerificationStatusCard extends StatelessWidget {
  const VerificationStatusCard({
    required this.status,
    required this.remainingText,
    required this.progress,
    required this.previewRestartCount,
    required this.scale,
  });

  final VerificationStatus status;
  final String remainingText;
  final double progress;
  final int previewRestartCount;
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
      VerificationStatus.waiting => 'OTP preview active',
      VerificationStatus.verified => 'Cardholder verified',
      VerificationStatus.expired => 'Verification code expired',
      VerificationStatus.escalated => 'Escalated to review',
    };

    final subtitle = switch (status) {
      VerificationStatus.waiting => previewRestartCount > 0
          ? 'Preview timer restarted locally ($previewRestartCount×) — no SMS sent'
          : 'Local OTP preview only — no SMS is sent',
      VerificationStatus.verified =>
        'Confirmed in local preview — no SMS backend is connected yet',
      VerificationStatus.expired =>
        'Preview timer ended; no cardholder response is available',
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
                painter: CountdownRingPainter(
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

class CountdownRingPainter extends CustomPainter {
  const CountdownRingPainter({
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
  bool shouldRepaint(covariant CountdownRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

class TransactionSummaryCard extends StatelessWidget {
  const TransactionSummaryCard({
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

enum StepVisualState { completed, activeAmber, activeRed, pending }

class VerificationProgressCard extends StatelessWidget {
  const VerificationProgressCard({
    required this.config,
    required this.status,
    required this.previewRestartCount,
    required this.scale,
  });

  final OtpSessionConfig config;
  final VerificationStatus status;
  final int previewRestartCount;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final step3State = switch (status) {
      VerificationStatus.waiting => StepVisualState.activeAmber,
      VerificationStatus.verified => StepVisualState.completed,
      VerificationStatus.expired => StepVisualState.activeRed,
      VerificationStatus.escalated => StepVisualState.pending,
    };

    final step3Title = switch (status) {
      VerificationStatus.waiting => 'Waiting in local preview',
      VerificationStatus.verified => 'Reply confirmed',
      VerificationStatus.expired => 'No reply received',
      VerificationStatus.escalated => 'No reply received',
    };

    final step3Subtitle = switch (status) {
      VerificationStatus.waiting => 'No external verification request is sent',
      VerificationStatus.verified => 'Cardholder approved in local preview',
      VerificationStatus.expired => 'Verification window expired',
      VerificationStatus.escalated => 'Skipped after manual escalation',
    };

    final step4State = switch (status) {
      VerificationStatus.waiting => StepVisualState.pending,
      VerificationStatus.verified => StepVisualState.pending,
      VerificationStatus.expired => StepVisualState.activeAmber,
      VerificationStatus.escalated => StepVisualState.activeRed,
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
        state: StepVisualState.completed,
      ),
      (
        title: previewRestartCount > 0 ? 'OTP preview restarted ($previewRestartCount×)' : 'OTP preview',
        subtitle: config.otpPreviewSubtitle,
        state: StepVisualState.completed,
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
            ProgressStepRow(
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

class ProgressStepRow extends StatelessWidget {
  const ProgressStepRow({
    required this.title,
    required this.subtitle,
    required this.visualState,
  });

  final String title;
  final String subtitle;
  final StepVisualState visualState;

  @override
  Widget build(BuildContext context) {
    final isMuted = visualState == StepVisualState.pending;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: StepIndicator(visualState: visualState),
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

class StepIndicator extends StatelessWidget {
  const StepIndicator({required this.visualState});

  final StepVisualState visualState;

  @override
  Widget build(BuildContext context) {
    return switch (visualState) {
      StepVisualState.completed => Container(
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
      StepVisualState.activeAmber => Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.amber, width: 2.2),
          ),
        ),
      StepVisualState.activeRed => Container(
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
      StepVisualState.pending => Container(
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

class VerificationBottomBar extends StatelessWidget {
  const VerificationBottomBar({
    required this.status,
    required this.scale,
    required this.onRestartPreview,
    required this.onEscalate,
    required this.onCompleteVerified,
    required this.onCompleteEscalated,
  });

  final VerificationStatus status;
  final double scale;
  final VoidCallback onRestartPreview;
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
              label: 'Restart preview',
              onPressed: onRestartPreview,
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
              onPressed: onRestartPreview,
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
              child: const Text('Restart preview'),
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
