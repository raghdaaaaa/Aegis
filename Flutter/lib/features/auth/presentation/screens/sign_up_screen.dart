import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:aegis/core/storage/app_preferences.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_button.dart';

import '../../data/services/auth_service.dart';
import '../../data/view_model/auth_form_view_model.dart';
import '../widgets/auth_shared_widgets.dart';
import 'login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    this.viewModel,
    this.authService,
    this.preferences,
    this.openedFromLogin = false,
  });

  final AuthFormViewModel? viewModel;
  final AuthService? authService;
  final AppPreferences? preferences;
  final bool openedFromLogin;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  late final AuthFormViewModel _viewModel;
  late final bool _ownsViewModel;

  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ??
        AuthFormViewModel(
          mode: AuthFormMode.signUp,
          authService: widget.authService,
          preferences: widget.preferences,
        );
    _fullNameController = TextEditingController(text: _viewModel.fullName);
    _emailController = TextEditingController(text: _viewModel.email);
    _passwordController = TextEditingController(text: _viewModel.password);
    _viewModel.addListener(_onViewModelChanged);
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
    );
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _submitCreateAccount() async {
    FocusScope.of(context).unfocus();
    await _viewModel.submitCredentials();
  }

  void _requestCompanySso() {
    FocusScope.of(context).unfocus();
    _viewModel.requestCompanySso();
  }

  void _openSignIn() {
    if (widget.openedFromLogin && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
          openedFromSignUp: true,
          authService: widget.authService,
          preferences: widget.preferences,
        ),
      ),
    );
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
                            AuthBrandLogo(size: scale * 50.488),
                            SizedBox(height: scale * 18),
                            Text('Sign up', style: AppTypography.display),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Fraud operations workspace',
                              style: AppTypography.bodySmall,
                            ),
                            SizedBox(height: scale * 22),
                            AuthTextField(
                              fieldKey: const ValueKey('signup-name-field'),
                              label: 'Full name',
                              hint: 'Nadia Mansour',
                              icon: Icons.person_outline,
                              controller: _fullNameController,
                              onChanged: _viewModel.setFullName,
                              errorText: _viewModel.fullNameError,
                              keyboardType: TextInputType.name,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                            ),
                            SizedBox(height: scale * 12),
                            AuthTextField(
                              fieldKey: const ValueKey('signup-email-field'),
                              label: 'Work email',
                              hint: 'analyst@yourbank.com',
                              icon: Icons.mail_outline,
                              controller: _emailController,
                              onChanged: _viewModel.setEmail,
                              errorText: _viewModel.emailError,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                            ),
                            SizedBox(height: scale * 12),
                            AuthTextField(
                              fieldKey: const ValueKey('signup-password-field'),
                              label: 'Password',
                              hint: '••••••••••',
                              icon: Icons.lock_outline,
                              controller: _passwordController,
                              onChanged: _viewModel.setPassword,
                              errorText: _viewModel.passwordError,
                              obscureText: !_viewModel.passwordVisible,
                              textInputAction: TextInputAction.done,
                              suffix: AuthPasswordToggleButton(
                                visible: _viewModel.passwordVisible,
                                onPressed: _viewModel.togglePasswordVisibility,
                              ),
                            ),
                            SizedBox(height: scale * 16),
                            StaySignedInRow(
                              value: _viewModel.staySignedIn,
                              onChanged: _viewModel.setStaySignedIn,
                            ),
                            SizedBox(height: scale * 22),
                            AppPrimaryButton(
                              label: _viewModel.isLoading ? 'Creating account...' : 'Create account',
                              onPressed: _viewModel.isLoading ? null : _submitCreateAccount,
                            ),
                            SizedBox(height: scale * 11),
                            AppSecondaryButton(
                              label: 'Continue with company SSO',
                              onPressed: _requestCompanySso,
                            ),
                            SizedBox(height: scale * 16),
                            AuthSwitchPrompt(
                              actionKey: const ValueKey('signup-signin-link'),
                              prompt: 'Already have an account?',
                              actionLabel: 'Sign in',
                              onTap: _openSignIn,
                            ),
                            if (_viewModel.noticeMessage != null) ...[
                              SizedBox(height: scale * 12),
                              AuthWorkspaceNoticeCard(
                                message: _viewModel.noticeMessage!,
                              ),
                            ],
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
                      child: const SessionSecurityNote(
                        message:
                            'Sign-in is protected by Firebase Authentication. Every analyst decision is recorded.',
                      ),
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
