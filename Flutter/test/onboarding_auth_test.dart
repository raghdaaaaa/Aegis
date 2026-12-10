import 'dart:async';

import 'package:aegis/core/storage/app_preferences.dart';
import 'package:aegis/features/auth/data/models/auth_user.dart';
import 'package:aegis/features/auth/data/services/auth_service.dart';
import 'package:aegis/features/auth/data/view_model/auth_form_view_model.dart';
import 'package:aegis/features/auth/presentation/screens/auth_gate.dart';
import 'package:aegis/features/auth/presentation/screens/login_screen.dart';
import 'package:aegis/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:aegis/features/settings/presentation/screens/settings_screen.dart';
import 'package:aegis/features/startup/presentation/screens/onboarding_screen.dart';
import 'package:aegis/features/startup/presentation/widgets/onboarding_widgets.dart';
import 'package:aegis/features/triage/data/data_sources/triage_queue_data_source.dart';
import 'package:aegis/features/triage/data/models/triage_models.dart';
import 'package:aegis/features/triage/presentation/screens/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OnboardingScreen 2-page flow', () {
    testWidgets(
        'renders Page 1 and advances to Page 2 without overflow across viewports',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);

        await tester.pumpWidget(
          MaterialApp(home: OnboardingScreen(key: ValueKey(size))),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final pageIndicator = find.byType(OnboardingPageIndicator);
        expect(pageIndicator, findsOneWidget);
        expect(
          tester.widget<OnboardingPageIndicator>(pageIndicator).currentPage,
          0,
        );

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('MODEL OUTPUT'), findsOneWidget);
      }
    });

    testWidgets('Next on Page 2 invokes onNext without pushing a route',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      var nextCalls = 0;

      await tester.pumpWidget(
        MaterialApp(home: OnboardingScreen(onNext: () => nextCalls++)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(nextCalls, 1);
      expect(find.byType(LoginScreen), findsNothing);
    });

    testWidgets('Skip invokes onSkip without pushing a route', (tester) async {
      await _setViewport(tester, const Size(360, 799));
      var skipCalls = 0;

      await tester.pumpWidget(
        MaterialApp(home: OnboardingScreen(onSkip: () => skipCalls++)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(skipCalls, 1);
      expect(find.byType(LoginScreen), findsNothing);
    });
  });

  group('SignUpScreen and LoginScreen interactions', () {
    testWidgets('SignUpScreen renders without overflow at 320, 360, and 480',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);

        await tester.pumpWidget(const MaterialApp(home: SignUpScreen()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Sign up'), findsOneWidget);
        expect(find.text('Fraud operations workspace'), findsOneWidget);
        expect(find.text('Full name'), findsOneWidget);
        expect(find.text('Work email'), findsOneWidget);
        expect(find.text('Password'), findsOneWidget);
        expect(find.text('Create account'), findsOneWidget);
        expect(find.text('Continue with company SSO'), findsOneWidget);
        expect(
          find.text(
            'Sign-in is protected by Firebase Authentication. '
            'Every analyst decision is recorded.',
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets(
        'SignUpScreen validates fields, toggles password visibility, and creates an account',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final auth = _FakeAuthService();
      addTearDown(auth.dispose);
      final viewModel = AuthFormViewModel(
        mode: AuthFormMode.signUp,
        authService: auth,
        preferences: _FakePreferences(),
      );
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: SignUpScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      final passwordField =
          find.byKey(const ValueKey('signup-password-field'));
      await tester.enterText(passwordField, 'short');
      expect(tester.widget<TextField>(passwordField).obscureText, isTrue);

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(passwordField).obscureText, isFalse);
      expect(find.text('Hide'), findsOneWidget);

      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your full name.'), findsOneWidget);
      expect(find.text('Enter your work email.'), findsOneWidget);
      expect(find.text('Password must be at least 8 characters.'),
          findsOneWidget);
      expect(find.byKey(const ValueKey('auth-workspace-notice')), findsNothing);

      await tester.enterText(
          find.byKey(const ValueKey('signup-name-field')), 'Nadia Mansour');
      await tester.enterText(find.byKey(const ValueKey('signup-email-field')),
          'nadia@yourbank.com');
      await tester.enterText(passwordField, 'strong-pass-123');

      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      expect(auth.lastSignedUpEmail, 'nadia@yourbank.com');
      // AuthGate owns post-auth navigation; the form itself must not navigate.
      expect(find.byType(SignUpScreen), findsOneWidget);
      expect(find.byType(TodayScreen), findsNothing);
    });

    testWidgets(
        'LoginScreen validates credentials, handles SSO honestly, and switches with SignUpScreen',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const ValueKey('email-field')), 'bad-email');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid work email.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);

      await tester.tap(find.text('Continue with company SSO'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Company SSO is not connected'),
        findsOneWidget,
      );

      final signUpLink = find.byKey(const ValueKey('login-signup-link'));
      await tester.ensureVisible(signUpLink);
      await tester.tap(signUpLink);
      await tester.pumpAndSettle();
      expect(find.byType(SignUpScreen), findsOneWidget);

      final signInLink = find.byKey(const ValueKey('signup-signin-link'));
      await tester.ensureVisible(signInLink);
      await tester.tap(signInLink);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(SignUpScreen), findsNothing);
    });
  });

  group('AuthGate routing', () {
    testWidgets('first launch shows onboarding and Skip persists completion',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final auth = _FakeAuthService();
      final preferences = _FakePreferences(onboardingComplete: false);
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: AuthGate(
            authService: auth,
            preferences: preferences,
            dashboardDataSource: _FakeDashboardDataSource(
              _FakeDashboardDataSource.oneItemSnapshot,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(TodayScreen), findsNothing);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(preferences.onboardingComplete, isTrue);
      expect(preferences.completionWrites, 1);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
    });

    testWidgets('final Next completes onboarding and opens LoginScreen',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final auth = _FakeAuthService();
      final preferences = _FakePreferences(onboardingComplete: false);
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: AuthGate(authService: auth, preferences: preferences),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(preferences.onboardingComplete, isTrue);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('returning signed-out user opens LoginScreen, not onboarding',
        (tester) async {
      final auth = _FakeAuthService();
      final preferences = _FakePreferences(onboardingComplete: true);
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: AuthGate(authService: auth, preferences: preferences),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
      expect(find.byType(TodayScreen), findsNothing);
    });

    testWidgets('returning signed-in user opens a single TodayScreen',
        (tester) async {
      final auth = _FakeAuthService(
        user: const AuthUser(
          uid: 'analyst-1',
          email: 'analyst@aegis.test',
          displayName: 'Aegis Analyst',
        ),
      );
      final preferences = _FakePreferences(onboardingComplete: true);
      final dashboard = _FakeDashboardDataSource(
        _FakeDashboardDataSource.oneItemSnapshot,
      );
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: AuthGate(
            authService: auth,
            preferences: preferences,
            dashboardDataSource: dashboard,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TodayScreen, skipOffstage: false), findsOneWidget);
      expect(find.byType(LoginScreen, skipOffstage: false), findsNothing);
      expect(find.byType(OnboardingScreen, skipOffstage: false), findsNothing);
      expect(dashboard.dashboardCalls, 1);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('\$ 1250'), findsOneWidget);
    });

    testWidgets('signing in replaces LoginScreen with TodayScreen exactly once',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final auth = _FakeAuthService();
      final preferences = _FakePreferences(onboardingComplete: true);
      final dashboard = _FakeDashboardDataSource(
        _FakeDashboardDataSource.oneItemSnapshot,
      );
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: AuthGate(
            authService: auth,
            preferences: preferences,
            dashboardDataSource: dashboard,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('email-field')),
        'analyst@aegis.test',
      );
      await tester.enterText(
        find.byKey(const ValueKey('password-field')),
        'strong-pass-123',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(auth.lastSignedInEmail, 'analyst@aegis.test');
      expect(find.byType(TodayScreen, skipOffstage: false), findsOneWidget);
      expect(find.byType(LoginScreen, skipOffstage: false), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('successful sign-up pops the SignUp route before showing Today',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final auth = _FakeAuthService();
      final preferences = _FakePreferences(onboardingComplete: true);
      final dashboard = _FakeDashboardDataSource(
        _FakeDashboardDataSource.oneItemSnapshot,
      );
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: AuthGate(
            authService: auth,
            preferences: preferences,
            dashboardDataSource: dashboard,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final signUpLink = find.byKey(const ValueKey('login-signup-link'));
      await tester.ensureVisible(signUpLink);
      await tester.tap(signUpLink);
      await tester.pumpAndSettle();
      expect(find.byType(SignUpScreen), findsOneWidget);

      await tester.enterText(
          find.byKey(const ValueKey('signup-name-field')), 'Nadia Mansour');
      await tester.enterText(find.byKey(const ValueKey('signup-email-field')),
          'nadia@yourbank.com');
      await tester.enterText(
          find.byKey(const ValueKey('signup-password-field')),
          'strong-pass-123');
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      expect(find.byType(TodayScreen, skipOffstage: false), findsOneWidget);
      expect(find.byType(SignUpScreen, skipOffstage: false), findsNothing);
      expect(find.byType(LoginScreen, skipOffstage: false), findsNothing);
    });

    testWidgets('sign-out from settings pops nested routes and shows Login',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final auth = _FakeAuthService(
        user: const AuthUser(
          uid: 'analyst-1',
          email: 'analyst@aegis.test',
          displayName: 'Aegis Analyst',
        ),
      );
      final preferences = _FakePreferences(onboardingComplete: true);
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: AuthGate(
            authService: auth,
            preferences: preferences,
            dashboardDataSource: _FakeDashboardDataSource(
              _FakeDashboardDataSource.oneItemSnapshot,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen, skipOffstage: false), findsOneWidget);
      expect(find.byType(SettingsScreen, skipOffstage: false), findsNothing);
      expect(find.byType(TodayScreen, skipOffstage: false), findsNothing);
    });

    testWidgets('not staying signed in signs out a restored session',
        (tester) async {
      final auth = _FakeAuthService(
        user: const AuthUser(uid: 'analyst-1', email: 'analyst@aegis.test'),
      );
      final preferences = _FakePreferences(
        onboardingComplete: true,
        staySignedIn: false,
      );
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: AuthGate(authService: auth, preferences: preferences),
        ),
      );
      await tester.pumpAndSettle();

      expect(auth.currentUser, isNull);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(TodayScreen), findsNothing);
    });
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _FakePreferences extends AppPreferences {
  _FakePreferences({
    this.onboardingComplete = false,
    this.staySignedIn = true,
  });

  bool onboardingComplete;
  bool staySignedIn;
  int completionWrites = 0;

  @override
  Future<bool> isOnboardingComplete() async => onboardingComplete;

  @override
  Future<bool> setOnboardingComplete(bool value) async {
    completionWrites += 1;
    onboardingComplete = value;
    return true;
  }

  @override
  Future<bool> shouldStaySignedIn() async => staySignedIn;

  @override
  Future<void> setStaySignedIn(bool value) async {
    staySignedIn = value;
  }
}

class _FakeAuthService extends AuthService {
  _FakeAuthService({AuthUser? user}) : _user = user;

  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();
  AuthUser? _user;
  String? lastSignedUpEmail;
  String? lastSignedInEmail;

  @override
  bool get isAvailable => true;

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> get authStateChanges async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
    bool staySignedIn = true,
  }) async {
    lastSignedInEmail = email.trim();
    _user = AuthUser(uid: 'analyst-1', email: email.trim());
    _controller.add(_user);
  }

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
    bool staySignedIn = true,
  }) async {
    lastSignedUpEmail = email.trim();
    _user = AuthUser(
      uid: 'analyst-1',
      email: email.trim(),
      displayName: fullName.trim(),
    );
    _controller.add(_user);
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    return _user == null ? null : 'fake-id-token';
  }

  Future<void> dispose() => _controller.close();
}

class _FakeDashboardDataSource extends TriageQueueDataSource {
  _FakeDashboardDataSource(this.snapshot);

  static const oneItemSnapshot = TodayDashboardSnapshot(
    queueCount: 7,
    confirmedFraudValue: 1250,
    reviewedCount: 4,
    otpSentCount: 2,
    attentionEntries: [],
  );

  TodayDashboardSnapshot snapshot;
  int dashboardCalls = 0;

  @override
  Future<TodayDashboardSnapshot> getDashboard() async {
    dashboardCalls += 1;
    return snapshot;
  }

  @override
  Future<void> recordDecision(
    String transactionId,
    TriageDecision decision,
  ) async {}
}
