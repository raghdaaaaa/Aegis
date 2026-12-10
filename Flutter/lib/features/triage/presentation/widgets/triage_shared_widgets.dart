import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';

import '../../data/models/triage_models.dart';

enum TriageTone { neutral, teal, amber, red }

TriageTone toneForSignal(TriageSignalLevel level) {
  return switch (level) {
    TriageSignalLevel.neutral => TriageTone.neutral,
    TriageSignalLevel.positive => TriageTone.teal,
    TriageSignalLevel.warning => TriageTone.amber,
    TriageSignalLevel.critical => TriageTone.red,
  };
}

String formatRiskScore(double riskScore) => riskScore % 1 == 0
    ? riskScore.toInt().toString()
    : riskScore.toStringAsFixed(1);

String formatRiskBadge(TriageCase triageCase) =>
    '${formatRiskScore(triageCase.riskScore)} in 100 risk';

({Color foreground, Color background}) colorsForTone(TriageTone tone) {
  return switch (tone) {
    TriageTone.red => (foreground: AppColors.red, background: AppColors.redTint),
    TriageTone.amber => (
        foreground: AppColors.amber,
        background: AppColors.amberTint,
      ),
    TriageTone.teal => (
        foreground: AppColors.teal,
        background: AppColors.tealTint,
      ),
    TriageTone.neutral => (
        foreground: AppColors.muted,
        background: AppColors.warm,
      ),
  };
}

List<BoxShadow> subtleCardShadow() => [
      BoxShadow(
        color: AppColors.navy.withAlpha(14),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ];

String formatGroupedInt(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

class TriageIconButton extends StatelessWidget {
  const TriageIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final enabled = onPressed != null;

    return Tooltip(
      message: tooltip,
      child: SizedBox.square(
        dimension: scale * 38.415,
        child: Material(
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(scale * 10.97),
            side: BorderSide(
              color: enabled ? AppColors.border : AppColors.border.withAlpha(140),
            ),
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(scale * 10.97),
            child: Icon(
              icon,
              size: scale * 17,
              color: enabled ? AppColors.navy : AppColors.muted.withAlpha(110),
            ),
          ),
        ),
      ),
    );
  }
}

class TriageStatusPill extends StatelessWidget {
  const TriageStatusPill({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
    this.horizontalPadding = 10,
    this.verticalPadding = 5,
    this.fontSize = 10.5,
  });

  final String label;
  final TriageTone tone;
  final IconData? icon;
  final double horizontalPadding;
  final double verticalPadding;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = colorsForTone(tone);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: colors.foreground),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(
                color: colors.foreground,
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TriageSectionLabel extends StatelessWidget {
  const TriageSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.label.copyWith(
        color: AppColors.muted,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    );
  }
}

class TriageActionCostBars extends StatelessWidget {
  const TriageActionCostBars({
    super.key,
    required this.costs,
  });

  final List<ActionCostOption> costs;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < costs.length; i++) ...[
          _ActionCostBarRow(option: costs[i]),
          if (i != costs.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ActionCostBarRow extends StatelessWidget {
  const _ActionCostBarRow({required this.option});

  final ActionCostOption option;

  @override
  Widget build(BuildContext context) {
    final foreground = option.isRecommended ? AppColors.teal : AppColors.navy;

    return Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(
            option.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label.copyWith(
              color: foreground,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SizedBox(
            height: 12,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: ColoredBox(
                color: AppColors.warm,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: option.fraction.clamp(0.08, 1.0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: option.isRecommended
                            ? AppColors.teal
                            : AppColors.muted.withAlpha(80),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 72,
          child: Text(
            option.amountLabel,
            maxLines: 1,
            textAlign: TextAlign.right,
            style: AppTypography.label.copyWith(
              color: foreground,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ],
    );
  }
}

class TriageDecisionBar extends StatelessWidget {
  const TriageDecisionBar({
    super.key,
    required this.onLegit,
    required this.onOtp,
    required this.onFraud,
    this.otpLabel,
    this.helperCaption,
  });

  final VoidCallback? onLegit;
  final VoidCallback? onOtp;
  final VoidCallback? onFraud;
  final String? otpLabel;
  final String? helperCaption;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: scale * 46,
                child: OutlinedButton.icon(
                  onPressed: onLegit,
                  icon: Icon(
                    Icons.check_rounded,
                    size: scale * 16,
                    color: AppColors.teal,
                  ),
                  label: const Text('Legit'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.teal,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    textStyle: AppTypography.button.copyWith(
                      fontSize: 13.5,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: scale * 8),
            if (otpLabel == null)
              SizedBox(
                width: scale * 46,
                height: scale * 46,
                child: Tooltip(
                  message: 'Start OTP preview',
                  child: OutlinedButton(
                    onPressed: onOtp,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.navy,
                      side: const BorderSide(color: AppColors.border),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                    ),
                    child: Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: scale * 17,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: SizedBox(
                  height: scale * 46,
                  child: OutlinedButton(
                    onPressed: onOtp,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.navy,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      textStyle: AppTypography.button.copyWith(
                        fontSize: 13,
                        letterSpacing: 0,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(otpLabel!),
                    ),
                  ),
                ),
              ),
            SizedBox(width: scale * 8),
            Expanded(
              child: SizedBox(
                height: scale * 46,
                child: FilledButton.icon(
                  onPressed: onFraud,
                  icon: Icon(
                    Icons.close_rounded,
                    size: scale * 16,
                    color: AppColors.white,
                  ),
                  label: const Text('Fraud'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.red,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    textStyle: AppTypography.button.copyWith(
                      fontSize: 13.5,
                      color: AppColors.white,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (helperCaption != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            helperCaption!,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              fontSize: 10.5,
              letterSpacing: 0,
            ),
          ),
        ],
      ],
    );
  }
}
