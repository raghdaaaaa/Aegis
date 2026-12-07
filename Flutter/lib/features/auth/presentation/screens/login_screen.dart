import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_brand_mark.dart';
import 'package:aegis/core/widgets/app_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _passwordController = TextEditingController();
  bool _passwordVisible = false;
  bool _staySignedIn = true;

  @override
  void initState() {
    super.initState();
    unawaited(
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
  }

  @override
  void dispose() {
    _passwordController.dispose();
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final horizontalPadding = AppResponsive.scale(context, 17.561);
    final topPadding = (AppResponsive.scale(context, 37.317) -
            MediaQuery.paddingOf(context).top)
        .clamp(0.0, double.infinity)
        .toDouble();

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final pageWidth = constraints.maxWidth < AppResponsive.designWidth
                ? constraints.maxWidth
                : AppResponsive.designWidth;

            return Center(
              child: SizedBox(
                width: pageWidth,
                height: constraints.maxHeight,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          topPadding,
                          horizontalPadding,
                          AppSpacing.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ColorFiltered(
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
                              child: AppBrandMark(size: scale * 50.488),
                            ),
                            SizedBox(height: scale * 20.414),
                            Text('Sign in', style: AppTypography.display),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Fraud operations workspace',
                              style: AppTypography.bodySmall,
                            ),
                            SizedBox(height: scale * 28.5),
                            _LoginTextField(
                              fieldKey: const ValueKey('email-field'),
                              label: 'Work email',
                              hint: 'analyst@yourbank.com',
                              icon: Icons.mail_outline,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                            ),
                            SizedBox(height: scale * 14.66),
                            _LoginTextField(
                              fieldKey: const ValueKey('password-field'),
                              label: 'Password',
                              hint: '••••••••',
                              icon: Icons.lock_outline,
                              controller: _passwordController,
                              obscureText: !_passwordVisible,
                              textInputAction: TextInputAction.done,
                              suffix: TextButton(
                                onPressed: () {
                                  setState(() {
                                    _passwordVisible = !_passwordVisible;
                                  });
                                },
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.teal,
                                  minimumSize: Size.zero,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  textStyle: AppTypography.label.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                child: Text(_passwordVisible ? 'Hide' : 'Show'),
                              ),
                            ),
                            SizedBox(height: scale * 18.55),
                            Row(
                              children: [
                                _StaySignedInSwitch(
                                  value: _staySignedIn,
                                  onChanged: (value) => setState(
                                    () => _staySignedIn = value,
                                  ),
                                ),
                                SizedBox(width: scale * 17.56),
                                Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => setState(
                                      () => _staySignedIn = !_staySignedIn,
                                    ),
                                    child: Text(
                                      'Stay signed in on this device',
                                      style: AppTypography.caption,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: scale * 28.8),
                            AppPrimaryButton(
                              label: 'Sign in',
                              onPressed: () {},
                            ),
                            SizedBox(height: scale * 11.52),
                            AppSecondaryButton(
                              label: 'Continue with company SSO',
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        AppSpacing.xs,
                        horizontalPadding,
                        AppSpacing.md,
                      ),
                      child: const _SessionSecurityNote(),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LoginTextField extends StatelessWidget {
  const _LoginTextField({
    this.fieldKey,
    required this.label,
    required this.hint,
    required this.icon,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.suffix,
  });

  final Key? fieldKey;
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final inputTheme = Theme.of(context).inputDecorationTheme;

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
            obscureText: obscureText,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            style: AppTypography.body.copyWith(
              fontSize: 12.622,
              letterSpacing: 0,
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: AppTypography.body.copyWith(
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
              prefixIconColor: AppColors.muted,
              prefixIconConstraints: BoxConstraints(
                minWidth: scale * 40,
                minHeight: scale * 46.098,
              ),
              suffixIcon: suffix,
              suffixIconConstraints: BoxConstraints(
                minWidth: suffix == null ? 0 : scale * 44,
                minHeight: scale * 40,
              ),
              border: inputTheme.border,
              enabledBorder: inputTheme.enabledBorder,
              focusedBorder: inputTheme.focusedBorder,
            ),
          ),
        ),
      ],
    );
  }
}

class _StaySignedInSwitch extends StatelessWidget {
  const _StaySignedInSwitch({required this.value, required this.onChanged});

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

class _SessionSecurityNote extends StatelessWidget {
  const _SessionSecurityNote();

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
              'Sessions lock after 10 minutes idle. Every decision is logged.',
              style: AppTypography.caption.copyWith(
                fontSize: 10,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
