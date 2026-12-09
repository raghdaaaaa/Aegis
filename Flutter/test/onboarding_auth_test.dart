import 'package:aegis/features/auth/presentation/screens/login_screen.dart';
import 'package:aegis/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:aegis/features/startup/presentation/screens/onboarding_screen.dart';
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
        final semantics = tester.ensureSemantics();
        addTearDown(semantics.dispose);

        await tester.pumpWidget(
          const MaterialApp(home: OnboardingScreen()),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.bySemanticsLabel('Page 1 of 2'), findsOneWidget);
        expect(find.textContaining('Protect every', findRichText: true),
            findsOneWidget);
        expect(
          find.text(
            'Aegis scores payments in real time so genuine buyers breeze through checkout.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.bySemanticsLabel('Page 2 of 2'), findsOneWidget);
        expect(find.textContaining('is it fraud?', findRichText: true),
            findsOneWidget);
        expect(find.text('EXAMPLE · \$4,152.73 AT 76% RISK'), findsOneWidget);
      }
    });

    testWidgets('Next on Page 2 navigates to LoginScreen', (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final semantics = tester.ensureSemantics();
      addTearDown(semantics.dispose);

      await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Page 2 of 2'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
    });

    testWidgets('Skip navigates directly to LoginScreen', (tester) async {
      await _setViewport(tester, const Size(360, 799));

      await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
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
              'Sessions lock after 15 minutes idle. Every session is logged.'),
          findsOneWidget,
        );
      }
    });

    testWidgets(
        'SignUpScreen validates fields, toggles password visibility, and previews workspace',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));

      await tester.pumpWidget(const MaterialApp(home: SignUpScreen()));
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

      expect(
        find.byKey(const ValueKey('auth-workspace-notice')),
        findsOneWidget,
      );
      expect(
        find.textContaining('not connected to a backend yet'),
        findsOneWidget,
      );

      final previewButton =
          find.byKey(const ValueKey('auth-preview-workspace-button'));
      await tester.ensureVisible(previewButton);
      await tester.tap(previewButton);
      await tester.pumpAndSettle();

      expect(find.byType(TodayScreen), findsOneWidget);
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
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
