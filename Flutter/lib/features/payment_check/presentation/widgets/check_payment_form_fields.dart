import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/widgets/app_card.dart';
import '../../../triage/presentation/widgets/triage_shared_widgets.dart';

class AmountInputCard extends StatelessWidget {
  const AmountInputCard({
    required this.controller,
    required this.errorText,
    required this.onChanged,
    required this.scale,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          padding: EdgeInsets.fromLTRB(
            scale * 16,
            scale * 14,
            scale * 16,
            scale * 10,
          ),
          borderRadius: AppRadii.lg,
          borderColor: errorText != null ? AppColors.red : AppColors.border,
          boxShadow: subtleCardShadow(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TriageSectionLabel('AMOUNT'),
              const SizedBox(height: 4),
              TextField(
                key: const ValueKey('check-amount-field'),
                controller: controller,
                onChanged: onChanged,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: AppTypography.display.copyWith(
                  fontSize: 30,
                  height: 1.1,
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 5),
          Text(
            errorText!,
            style: AppTypography.caption.copyWith(
              color: AppColors.red,
              fontSize: 11,
              letterSpacing: 0,
            ),
          ),
        ],
      ],
    );
  }
}

class LabeledField extends StatelessWidget {
  const LabeledField({
    required this.label,
    required this.child,
    this.errorText,
  });

  final String label;
  final Widget child;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.label.copyWith(
            color: AppColors.muted,
            fontSize: 11.5,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 6),
        child,
        if (errorText != null) ...[
          const SizedBox(height: 5),
          Text(
            errorText!,
            style: AppTypography.caption.copyWith(
              color: AppColors.red,
              fontSize: 11,
              letterSpacing: 0,
            ),
          ),
        ],
      ],
    );
  }
}
