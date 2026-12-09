import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_brand_mark.dart';
import 'package:aegis/core/widgets/app_card.dart';

class AuthBrandLogo extends StatelessWidget {
  const AuthBrandLogo({
    super.key,
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        -1,
        0,
        0,
        0,
        275,
        0,
        -1,
        0,
        0,
        288,
        0,
        0,
        -1,
        0,
        316,
        0,
        0,
        0,
        1,
        0,
      ]),
      child: AppBrandMark(size: size),
    );
  }
}

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    this.fieldKey,
    required this.label,
    required this.hint,
    required this.icon,
    this.controller,
    this.onChanged,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.suffix,
  });

  final Key? fieldKey;
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final inputTheme = Theme.of(context).inputDecorationTheme;
    final hasError = errorText != null && errorText!.isNotEmpty;
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.62),
      borderSide: const BorderSide(color: AppColors.red, width: 1.1),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.label),
        SizedBox(height: scale * 7.5),
        SizedBox(
          height: scale * 46.098,
          child: TextField(
            key: fieldKey,
            controller: controller,
            onChanged: onChanged,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            textInputAction: textInputAction,
            style: AppTypography.body.copyWith(
              fontSize: 12.622,
              letterSpacing: 0,
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: AppTypography.body.copyWith(
                color: AppColors.muted,
                fontSize: 12.622,
                letterSpacing: 0,
              ),
              filled: true,
              fillColor: AppColors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: scale * 12.622,
                vertical: scale * 13.171,
              ),
              prefixIcon: Icon(icon, size: scale * 16),
              prefixIconColor: hasError ? AppColors.red : AppColors.muted,
              prefixIconConstraints: BoxConstraints(
                minWidth: scale * 40,
                minHeight: scale * 46.098,
              ),
              suffixIcon: suffix,
              suffixIconConstraints: BoxConstraints(
                minWidth: suffix == null ? 0 : scale * 44,
                minHeight: scale * 40,
              ),
              border: hasError ? errorBorder : inputTheme.border,
              enabledBorder: hasError ? errorBorder : inputTheme.enabledBorder,
              focusedBorder: hasError ? errorBorder : inputTheme.focusedBorder,
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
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

class AuthPasswordToggleButton extends StatelessWidget {
  const AuthPasswordToggleButton({
    super.key,
    required this.visible,
    required this.onPressed,
  });

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.teal,
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        textStyle: AppTypography.label.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text(visible ? 'Hide' : 'Show'),
    );
  }
}

class StaySignedInRow extends StatelessWidget {
  const StaySignedInRow({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);

    return Row(
      children: [
        _StaySignedInSwitch(
          value: value,
          onChanged: onChanged,
        ),
        SizedBox(width: scale * 17.56),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(!value),
            child: Text(
              'Stay signed in on this device',
              style: AppTypography.caption,
            ),
          ),
        ),
      ],
    );
  }
}

class _StaySignedInSwitch extends StatelessWidget {
  const _StaySignedInSwitch({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Stay signed in on this device',
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: SizedBox(
          width: 35.122,
          height: 24,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 35.122,
              height: 18,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: value ? AppColors.teal : AppColors.border,
                borderRadius: BorderRadius.circular(99),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 150),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthSwitchPrompt extends StatelessWidget {
  const AuthSwitchPrompt({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onTap,
    this.actionKey,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onTap;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '$prompt ',
            style: AppTypography.caption.copyWith(
              color: AppColors.muted,
              fontSize: 12,
              letterSpacing: 0,
            ),
          ),
          InkWell(
            key: actionKey,
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              child: Text(
                actionLabel,
                style: AppTypography.label.copyWith(
                  color: AppColors.teal,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthWorkspaceNoticeCard extends StatelessWidget {
  const AuthWorkspaceNoticeCard({
    super.key,
    required this.message,
    this.onPreviewWorkspace,
  });

  final String message;
  final VoidCallback? onPreviewWorkspace;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);

    return AppCard(
      key: const ValueKey('auth-workspace-notice'),
      color: AppColors.amberTint,
      borderColor: AppColors.amber.withAlpha(80),
      borderRadius: AppRadii.md,
      padding: EdgeInsets.symmetric(
        horizontal: scale * 14,
        vertical: scale * 11,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: AppColors.amber,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.navy,
                    fontSize: 11.5,
                    height: 1.35,
                    letterSpacing: 0,
                  ),
                ),
                if (onPreviewWorkspace != null) ...[
                  const SizedBox(height: 6),
                  TextButton(
                    key: const ValueKey('auth-preview-workspace-button'),
                    onPressed: onPreviewWorkspace,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.teal,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 28),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: AppTypography.button.copyWith(
                        fontSize: 12,
                        letterSpacing: 0,
                      ),
                    ),
                    child: const Text('Preview workspace >'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SessionSecurityNote extends StatelessWidget {
  const SessionSecurityNote({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 59.268),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12.622, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.warm,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline, color: AppColors.muted, size: 14),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTypography.caption.copyWith(
                fontSize: 10,
                height: 1.3,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
