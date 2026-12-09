import 'dart:async';

import 'package:aegis/features/auth/presentation/screens/login_screen.dart';
import 'package:aegis/features/model_health/presentation/screens/model_health_screen.dart';
import 'package:aegis/features/payment_check/presentation/screens/check_payment_screen.dart';
import 'package:aegis/features/payment_check/presentation/screens/decision_screen.dart';
import 'package:aegis/features/savings/data/models/savings_models.dart';
import 'package:aegis/features/savings/data/view_model/savings_view_model.dart';
import 'package:aegis/features/savings/presentation/screens/savings_screen.dart';
import 'package:aegis/features/settings/data/view_model/settings_view_model.dart';
import 'package:aegis/features/settings/presentation/screens/settings_screen.dart';
import 'package:aegis/features/startup/presentation/screens/onboarding_screen.dart';
import 'package:aegis/features/triage/presentation/screens/today_screen.dart';
import 'package:aegis/features/triage/presentation/screens/triage_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DecisionScreen', () {
    testWidgets('renders recommendation, costs, and models without overflow',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        await tester.pumpWidget(
          MaterialApp(home: DecisionScreen(key: ValueKey(size))),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Decision'), findsOneWidget);
        expect(find.text('RECOMMENDED'), findsOneWidget);
        expect(find.text('Send to review'), findsOneWidget);
        expect(find.text('\$5,920.50'), findsOneWidget);
        expect(find.text('Kozey-Boehm · Shopping online'), findsOneWidget);
        expect(find.text('40 in 100'), findsOneWidget);
        expect(find.text('Allow'), findsOneWidget);
        expect(find.text('Verify'), findsOneWidget);
        expect(find.text('Review'), findsOneWidget);
        expect(find.text('0.40'), findsOneWidget);
        expect(find.text('Known-pattern model'), findsOneWidget);
        expect(find.text('0.95'), findsOneWidget);
        expect(find.text('Unusual-for-card model'), findsOneWidget);
        expect(find.text('Check another'), findsOneWidget);
        expect(find.text('Add to queue'), findsOneWidget);
      }
    });

    testWidgets(
        'opens from CheckPayment preview, checks another, and adds to triage queue',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      await tester.pumpWidget(const MaterialApp(home: CheckPaymentScreen()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('check-submit-button')),
      );
      await tester.tap(find.byKey(const ValueKey('check-submit-button')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('check-preview-decision-button')),
      );
      await tester.tap(
        find.byKey(const ValueKey('check-preview-decision-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DecisionScreen), findsOneWidget);

      await tester.tap(find.text('Check another'));
      await tester.pumpAndSettle();
      expect(find.byType(CheckPaymentScreen), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('check-preview-decision-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to queue'));
      await tester.pumpAndSettle();

      expect(find.byType(TriageScreen), findsOneWidget);
      expect(find.text('Kozey-Boehm'), findsOneWidget);
    });
  });

  group('SavingsScreen', () {
    testWidgets('renders metrics, comparisons, and breakdown without overflow',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        await tester.pumpWidget(
          MaterialApp(home: SavingsScreen(key: ValueKey(size))),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Savings'), findsWidgets);
        expect(find.text('SAVED PER 100K PAYMENTS'), findsOneWidget);
        expect(find.text('\$199,704'), findsOneWidget);
        expect(find.text('No model'), findsOneWidget);
        expect(find.text('Fixed threshold'), findsOneWidget);
        expect(find.text('Aegis (cost-aware)'), findsOneWidget);
        expect(find.text('Aegis + Isolation Forest'), findsOneWidget);
        expect(find.text('Where the \$4,234 goes'), findsOneWidget);
      }
    });

    testWidgets('period selector updates displayed savings sample data',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = SavingsViewModel();
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: SavingsScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      expect(find.text('\$199,704'), findsOneWidget);

      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(find.text('\$196,420'), findsOneWidget);
      expect(find.text('Where the \$4,460 goes'), findsOneWidget);

      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(find.text('\$198,310'), findsOneWidget);
      expect(find.text('Where the \$4,340 goes'), findsOneWidget);
    });
  });

  group('ModelHealthScreen', () {
    testWidgets('renders metrics, outcomes, and comparison table without overflow',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        await tester.pumpWidget(
          MaterialApp(home: ModelHealthScreen(key: ValueKey(size))),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Model health'), findsOneWidget);
        expect(find.text('Healthy'), findsOneWidget);
        expect(find.text('XGBoost · xgb_best'), findsOneWidget);
        expect(find.text('0.969'), findsOneWidget);
        expect(find.text('0.842'), findsOneWidget);
        expect(find.text('0.963'), findsWidgets);
        expect(find.text('553,516'), findsOneWidget);
        expect(find.text('1,806'), findsOneWidget);
        expect(find.text('Logistic regression'), findsOneWidget);
        expect(find.text('Random forest'), findsOneWidget);
        expect(find.text('XGBoost'), findsOneWidget);
        expect(
          find.textContaining('Brier 0.00051 vs 0.00385 no-skill'),
          findsOneWidget,
        );
      }
    });
  });

  group('SettingsScreen', () {
    testWidgets('renders profile, costs, switches, and sign out without overflow',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        await tester.pumpWidget(
          MaterialApp(home: SettingsScreen(key: ValueKey(size))),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('Fraud Analyst'), findsOneWidget);
        expect(find.text('Decision costs'), findsOneWidget);
        expect(find.text('OTP cost'), findsOneWidget);
        expect(find.text('OTP stops'), findsOneWidget);
        expect(find.text('Review cost'), findsOneWidget);
        expect(find.textContaining('\$1.18', findRichText: true), findsOneWidget);
        expect(find.textContaining('\$46.67', findRichText: true), findsOneWidget);
        expect(find.text('Cases over \$1,000 at risk'), findsOneWidget);
        expect(find.text('Expired OTPs'), findsOneWidget);
        expect(find.text('Daily summary'), findsOneWidget);
        expect(find.text('Sign out'), findsOneWidget);
      }
    });

    testWidgets(
        'updates thresholds, notification toggles, opens Model Health, and signs out',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = SettingsViewModel();
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('settings-otp-cost-field')),
        '2.00',
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('\$2.35', findRichText: true), findsOneWidget);

      expect(viewModel.notifyDailySummary, isFalse);
      await tester.ensureVisible(
        find.byKey(const ValueKey('settings-daily-summary-switch')),
      );
      await tester.tap(
        find.byKey(const ValueKey('settings-daily-summary-switch')),
      );
      await tester.pumpAndSettle();
      expect(viewModel.notifyDailySummary, isTrue);

      await tester.ensureVisible(
        find.byKey(const ValueKey('settings-model-health-link')),
      );
      await tester.tap(
        find.byKey(const ValueKey('settings-model-health-link')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ModelHealthScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      await tester.ensureVisible(find.text('Sign out'));
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'End this local preview session and return to the sign-in screen?',
        ),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });

  group('Navigation across Savings, Settings, Model Health, and Today', () {
    testWidgets(
        'navigates Today -> Settings -> Model Health -> Back and Today -> Savings -> Today with OnboardingScreen underneath',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final navigatorKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          home: OnboardingScreen(onSkip: () {}, onNext: () {}),
        ),
      );
      await tester.pumpAndSettle();

      unawaited(
        navigatorKey.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const TodayScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final initialTodayState = tester.state(find.byType(TodayScreen));

      // Profile button -> Settings -> Model Health -> Back -> Back
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('settings-model-health-link')),
      );
      await tester.tap(
        find.byKey(const ValueKey('settings-model-health-link')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ModelHealthScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      await tester.ensureVisible(find.byTooltip('Back'));
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);

      // Savings tab -> Today tab preserves existing TodayScreen above OnboardingScreen
      await tester.tap(find.text('Savings'));
      await tester.pumpAndSettle();
      expect(find.byType(SavingsScreen), findsOneWidget);

      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(
        identical(tester.state(find.byType(TodayScreen)), initialTodayState),
        isTrue,
      );
      expect(navigatorKey.currentState!.canPop(), isTrue);
    });
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
