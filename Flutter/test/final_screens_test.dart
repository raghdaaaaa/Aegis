import 'dart:async';

import 'package:aegis/features/auth/data/services/auth_service.dart';
import 'package:aegis/features/model_health/data/data_sources/backend_status_data_source.dart';
import 'package:aegis/features/model_health/data/models/backend_status.dart';
import 'package:aegis/features/model_health/presentation/screens/model_health_screen.dart';
import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:aegis/features/payment_check/data/models/demo_transaction_models.dart';
import 'package:aegis/features/payment_check/data/view_model/demo_transaction_view_model.dart';
import 'package:aegis/features/payment_check/presentation/screens/check_payment_screen.dart';
import 'package:aegis/features/payment_check/presentation/screens/decision_screen.dart';
import 'package:aegis/features/savings/data/models/savings_models.dart';
import 'package:aegis/features/savings/data/view_model/savings_view_model.dart';
import 'package:aegis/features/savings/presentation/screens/savings_screen.dart';
import 'package:aegis/features/settings/data/view_model/settings_view_model.dart';
import 'package:aegis/features/settings/presentation/screens/settings_screen.dart';
import 'package:aegis/features/startup/presentation/screens/onboarding_screen.dart';
import 'package:aegis/features/triage/data/data_sources/triage_queue_data_source.dart';
import 'package:aegis/features/triage/data/models/triage_models.dart';
import 'package:aegis/features/triage/presentation/screens/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DecisionScreen', () {
    testWidgets('renders the empty decision state without overflow',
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
        expect(find.text('No decision available'), findsOneWidget);
        expect(
          find.text('Decision details will appear here after the API responds.'),
          findsOneWidget,
        );
        expect(find.text('Check another'), findsOneWidget);
      }
    });

    testWidgets('CheckPaymentScreen shows the empty API state without a selection',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = DemoTransactionViewModel(
        dataSource: _EmptyDemoTransactionDataSource(),
      );
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: CheckPaymentScreen(transactionsViewModel: viewModel),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Check a payment'), findsOneWidget);
      expect(find.text('Select transaction'), findsOneWidget);
      expect(find.text('No demo transactions are available.'), findsOneWidget);
      expect(find.text('Get decision'), findsOneWidget);
      final decisionButton = tester.widget<FilledButton>(
        find.ancestor(
          of: find.text('Get decision'),
          matching: find.byType(FilledButton),
        ),
      );
      expect(decisionButton.onPressed, isNull);
      expect(tester.takeException(), isNull);
    });
  });

group('SavingsScreen', () {
    testWidgets('renders the empty savings state without overflow',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        final viewModel = SavingsViewModel();
        addTearDown(viewModel.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: SavingsScreen(
              key: ValueKey(size),
              viewModel: viewModel,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Savings'), findsWidgets);
        expect(find.text('No savings data yet'), findsOneWidget);
      }
    });

    testWidgets('period selector remains interactive without API data',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = SavingsViewModel();
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: SavingsScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      expect(find.text('No savings data yet'), findsOneWidget);

      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(viewModel.selectedPeriod, SavingsPeriod.week);
      expect(find.text('No savings data yet'), findsOneWidget);

      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(viewModel.selectedPeriod, SavingsPeriod.month);
      expect(find.text('No savings data yet'), findsOneWidget);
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
          MaterialApp(
            home: ModelHealthScreen(
              key: ValueKey(size),
              dataSource: _FakeBackendStatusDataSource(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Model health'), findsOneWidget);
        expect(find.text('Needs attention'), findsOneWidget);
        expect(find.text('Model details unavailable'), findsNothing);
        expect(find.text('Online'), findsOneWidget);
        expect(find.text('Not available'), findsNWidgets(2));
        expect(find.text('Not ready'), findsOneWidget);
        expect(find.textContaining('fraudTest.csv'), findsOneWidget);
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
        expect(find.text('Decision costs · local only'), findsOneWidget);
        expect(find.text('OTP cost'), findsOneWidget);
        expect(find.text('OTP stops'), findsOneWidget);
        expect(find.text('Review cost'), findsOneWidget);
        expect(find.textContaining('Verify when expected loss is above', findRichText: true), findsOneWidget);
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
      final authService = _FakeAuthService();
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: SettingsScreen(
            viewModel: viewModel,
            authService: authService,
            backendStatusDataSource: _FakeBackendStatusDataSource(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('settings-otp-cost-field')),
        '2.00',
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Verify when expected loss is above', findRichText: true), findsOneWidget);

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
          'Sign out of your Aegis account?',
        ),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();
      expect(authService.signOutCalled, isTrue);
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

      final dashboardSource = _FakeTriageQueueDataSource();
      final savingsViewModel = SavingsViewModel();
      addTearDown(dashboardSource.dispose);
      addTearDown(savingsViewModel.dispose);
      unawaited(
        navigatorKey.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => TodayScreen(
              dashboardDataSource: dashboardSource,
              backendStatusDataSource: _FakeBackendStatusDataSource(),
              savingsScreenBuilder: (_) => SavingsScreen(viewModel: savingsViewModel),
            ),
          ),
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

class _FakeBackendStatusDataSource extends BackendStatusDataSource {
  @override
  Future<BackendStatus> getStatus() async {
    return const BackendStatus(
      apiStatus: 'online',
      modelStatus: 'not_available',
      datasetStatus: 'not_available',
      predictionReady: false,
      missingFiles: [
        'fraudTest.csv',
        'fraudTrain.csv',
        'best_model.pkl',
        'best_threshold.pkl',
        'isolation_forest.pkl',
        'decision_layer.pkl',
      ],
    );
  }
}


class _FakeTriageQueueDataSource extends TriageQueueDataSource {
  @override
  Future<TodayDashboardSnapshot> getDashboard() async {
    return const TodayDashboardSnapshot(
      queueCount: 0,
      confirmedFraudValue: 0,
      reviewedCount: 0,
      otpSentCount: 0,
      attentionEntries: [],
    );
  }
}


class _EmptyDemoTransactionDataSource extends DemoTransactionDataSource {
  @override
  Future<List<DemoTransaction>> getTransactions({
    int limit = 50,
    int offset = 0,
  }) async => [];
}

class _FakeAuthService extends AuthService {
  bool signOutCalled = false;

  @override
  Future<void> signOut() async {
    signOutCalled = true;
  }
}
