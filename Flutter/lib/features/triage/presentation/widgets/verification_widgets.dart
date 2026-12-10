import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../data/models/triage_models.dart';
import 'triage_shared_widgets.dart';

class OtpCountdownRing extends StatelessWidget {
  const OtpCountdownRing({
    super.key,
    required this.remainingLabel,
    required this.progress,
    required this.tone,
    this.showMinutesSuffix = false,
  });

  /// Pre-formatted countdown, e.g. '4:12'.
  final String remainingLabel;

  /// 0..1 fraction of the window left.
  final double progress;
  final TriageTone tone;

  /// Renders '4:12 left' under the ring (Verification) or plain '4:12'.
  final bool showMinutesSuffix;

  @override
  Widget build(BuildContext context) {
    final ringColor = switch (tone) {
      TriageTone.amber => AppColors.amber,
      TriageTone.teal => AppColors.teal,
      TriageTone.red => AppColors.red,
      TriageTone.neutral => AppColors.navy,
    };

    return SizedBox(
      width: 150,
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 150,
            height: 150,
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: 10,
              strokeCap: StrokeCap.round,
              backgroundColor: AppColors.warm,
              valueColor: AlwaysStoppedAnimation<Color>(ringColor),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                remainingLabel,
                style: AppTypography.display.copyWith(fontSize: 34),
              ),
              if (showMinutesSuffix)
                Text(
                  'left',
                  style: AppTypography.caption.copyWith(
                    fontSize: 11,
                    letterSpacing: 0,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class VerificationProgressCard extends StatelessWidget {
  const VerificationProgressCard({
    super.key,
    required this.steps,
  });

  /// Built by the view model; the card only renders them.
  final List<VerificationProgressStep> steps;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < steps.length; i++)
            VerificationProgressRow(
              step: steps[i],
              isLast: i == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class VerificationProgressRow extends StatelessWidget {
  const VerificationProgressRow({
    super.key,
    required this.step,
    required this.isLast,
  });

  final VerificationProgressStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final iconColor = switch (step.state) {
      VerificationStepState.completed => AppColors.teal,
      VerificationStepState.activeAmber => AppColors.amber,
      VerificationStepState.activeRed => AppColors.red,
      VerificationStepState.pending => AppColors.muted,
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: iconColor, width: 1.6),
                ),
                child: Icon(
                  switch (step.state) {
                    VerificationStepState.completed => Icons.check_rounded,
                    VerificationStepState.activeAmber =>
                      Icons.hourglass_top_rounded,
                    VerificationStepState.activeRed => Icons.error_outline,
                    VerificationStepState.pending => Icons.circle_outlined,
                  },
                  size: 14,
                  color: iconColor,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1.6,
                    color: step.state == VerificationStepState.completed
                        ? AppColors.teal
                        : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: AppTypography.label.copyWith(
                      color: AppColors.navy,
                      fontSize: 13.5,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    step.subtitle,
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      height: 1.4,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
