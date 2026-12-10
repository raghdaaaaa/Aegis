import 'dart:async';

import 'package:flutter/material.dart';

import 'package:aegis/core/errors/app_exceptions.dart';
import 'package:aegis/core/storage/app_preferences.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/widgets/app_brand_mark.dart';
import 'package:aegis/core/widgets/app_button.dart';

import '../../../startup/presentation/screens/onboarding_screen.dart';
import '../../../startup/presentation/screens/splash_screen.dart';
import '../../../triage/data/data_sources/triage_queue_data_source.dart';
import '../../../triage/presentation/screens/today_screen.dart';
import '../../data/models/auth_user.dart';
import '../../data/services/auth_service.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    this.authService,
    this.preferences,
    this.dashboardDataSource,
  });

  final AuthService? authService;
  final AppPreferences? preferences;
  final TriageQueueDataSource? dashboardDataSource;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthService _authService;
  late final AppPreferences _preferences;

  StreamSubscription<AuthUser?>? _authSubscription;
  AuthUser? _user;
  bool _isBootstrapping = true;
  bool _onboardingComplete = false;
  bool _isCompletingOnboarding = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _preferences = widget.preferences ?? AppPreferences();
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    try {
      final onboardingComplete =
          await _preferences.isOnboardingComplete();
      final staySignedIn = await _preferences.shouldStaySignedIn();

      if (!staySignedIn && _authService.currentUser != null) {
        await _authService.signOut();
      }

      if (!mounted) return;
      setState(() {
        _onboardingComplete = onboardingComplete;
        _isBootstrapping = false;
        _errorMessage = null;
      });
      _subscribeToAuth();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBootstrapping = false;
        _errorMessage = _messageFor(error);
      });
    }
  }

  String _messageFor(Object error) {
    if (error is AuthServiceException) return error.message;
    return userMessageFor(error);
  }

  void _subscribeToAuth() {
    _authSubscription?.cancel();
    _authSubscription = _authService.authStateChanges.listen(
      (user) {
        if (!mounted) return;
        final previousUid = _user?.uid;
        setState(() {
          _user = user;
          _errorMessage = null;
        });
        if (previousUid != user?.uid) {
          _resetRoutesToGate();
        }
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          _errorMessage = _messageFor(error);
        });
      },
    );
  }

  void _resetRoutesToGate() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final navigator = Navigator.maybeOf(context);
      if (navigator != null && navigator.canPop()) {
        navigator.popUntil((route) => route.isFirst);
      }
    });
  }

  void _handleOnboardingFinished() {
    unawaited(_completeOnboarding());
  }

  Future<void> _completeOnboarding() async {
    if (_isCompletingOnboarding) return;
    _isCompletingOnboarding = true;
    try {
      final saved = await _preferences.setOnboardingComplete(true);
      if (!mounted) return;
      setState(() {
        _onboardingComplete = saved;
        _isCompletingOnboarding = false;
        _errorMessage = saved
            ? null
            : 'Onboarding could not be saved. Please try again.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isCompletingOnboarding = false;
        _errorMessage = _messageFor(error);
      });
    }
  }

  void _retry() {
    _authSubscription?.cancel();
    setState(() {
      _isBootstrapping = true;
      _user = null;
      _errorMessage = null;
    });
    unawaited(_bootstrap());
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isBootstrapping) {
      return const SplashScreen();
    }

    if (_errorMessage != null) {
      return _AuthGateErrorScreen(
        message: _errorMessage!,
        onRetry: _retry,
      );
    }

    if (_user != null) {
      return TodayScreen(
        authService: _authService,
        dashboardDataSource: widget.dashboardDataSource,
      );
    }

    if (!_onboardingComplete) {
      return OnboardingScreen(
        onSkip: _handleOnboardingFinished,
        onNext: _handleOnboardingFinished,
      );
    }

    return LoginScreen(
      authService: _authService,
      preferences: _preferences,
    );
  }
}

class _AuthGateErrorScreen extends StatelessWidget {
  const _AuthGateErrorScreen({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppBrandMark(size: 56),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Aegis could not start',
                    textAlign: TextAlign.center,
                    style: AppTypography.sectionTitle.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.navy,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppPrimaryButton(
                    label: 'Try again',
                    onPressed: onRetry,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
