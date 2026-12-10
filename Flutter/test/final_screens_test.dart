import 'dart:async';

import 'package:aegis/features/auth/presentation/screens/login_screen.dart';
import 'package:aegis/features/model_health/data/data_sources/backend_status_data_source.dart';
import 'package:aegis/features/model_health/data/models/backend_status.dart';
import 'package:aegis/features/model_health/presentation/screens/model_health_screen.dart';
import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:aegis/features/payment_check/data/models/demo_transaction_models.dart';
import 'package:aegis/features/payment_check/data/view_model/demo_transaction_view_model.dart';
import 'package:aegis/features/payment_check/presentation/screens/check_payment_screen.dart';
import 'package:aegis/features/savings/data/data_sources/savings_data_source.dart';
import 'package:aegis/features/savings/data/models/savings_models.dart';
import 'package:aegis/features/savings/data/view_model/savings_view_model.dart';
import 'package:aegis/features/savings/presentation/screens/savings_screen.dart';
import 'package:aegis/features/settings/presentation/screens/settings_screen.dart';
import 'package:aegis/features/startup/presentation/screens/onboarding_screen.dart';
import 'package:aegis/features/triage/data/data_sources/triage_queue_data_source.dart';
import 'package:aegis/features/triage/data/models/triage_models.dart';
import 'package:aegis/features/triage/data/view_model/today_view_model.dart';
import 'package:aegis/features/triage/presentation/screens/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CheckPaymentScreen', () {
    testWidgets('shows the benchmark dataset empty state without network access',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = DemoTransactionViewModel(
        dataSource: _EmptyDemoTransactionDataSource(),
      );
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: CheckPaymentScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Check a payment'), findsOneWidget);
      expect(find.text('Select transaction'), findsOneWidget);
      expect(find.text('No benchmark transactions are available.'), findsOneWidget);
      expect(find.text('Get decision'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SavingsScreen', () {
    testWidgets('renders the savings state without overflow',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        final viewModel = SavingsViewModel(dataSource: _FakeSavingsDataSource());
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
        expect(find.text('6 months'), findsOneWidget);
        expect(find.text('Test period · from model evaluation'), findsNothing);
      }
    });

    testWidgets('period selector remains interactive with local analytics data',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = SavingsViewModel(dataSource: _FakeSavingsDataSource());
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: SavingsScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      expect(find.text('6 months'), findsOneWidget);
      expect(find.text('Test period · from model evaluation'), findsNothing);

      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(viewModel.selectedPeriod, SavingsPeriod.week);
      expect(viewModel.currentSnapshot?.periodLabel, 'Last 7 days');

      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(viewModel.selectedPeriod, SavingsPeriod.month);
      expect(viewModel.currentSnapshot?.periodLabel, 'Last 30 days');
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
        expect(find.text('Unavailable'), findsOneWidget);
        expect(find.text('Model details unavailable'), findsOneWidget);
      }
    });
  });

  group('SettingsScreen', () {
    testWidgets('renders profile, API status, and sign out without overflow',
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
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('Cases over \$1,000 at risk'), findsOneWidget);
        expect(find.text('Expired OTPs'), findsOneWidget);
        expect(find.text('Daily summary'), findsOneWidget);
        expect(find.text('Sign out'), findsOneWidget);
      }
    });

    testWidgets('opens Model Health and signs out without placeholder settings',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('settings-model-health-link')));
      await tester.pumpAndSettle();
      expect(find.byType(ModelHealthScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      await tester.ensureVisible(find.text('Sign out'));
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(find.text('Sign out of your Aegis account?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      await tester.ensureVisible(find.text('Sign out'));
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('profile card opens Model Health as in the Figma flow',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Fraud Analyst'));
      await tester.pumpAndSettle();

      expect(find.byType(ModelHealthScreen), findsOneWidget);
    });
  });

  group('Navigation across Savings, Settings, Model Health, and Today', () {
    testWidgets(
        'navigates Today -> Settings -> Model Health -> Back and Today -> Savings -> Today with OnboardingScreen underneath',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final navigatorKey = GlobalKey<NavigatorState>();
      final dashboardDataSource = _FakeTriageQueueDataSource();
      addTearDown(dashboardDataSource.dispose);

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          home: OnboardingScreen(onSkip: () {}, onNext: () {}),
        ),
      );
      await tester.pumpAndSettle();

      unawaited(
        navigatorKey.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => TodayScreen(
              viewModel: TodayViewModel(dataSource: dashboardDataSource),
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

class _FakeSavingsDataSource extends SavingsDataSource {
  @override
  Future<SavingsPeriodSnapshot> getSnapshot(SavingsPeriod period) async {
    return SavingsPeriodSnapshot(
      period: period,
      periodLabel: switch (period) {
        SavingsPeriod.week => 'Last 7 days',
        SavingsPeriod.month => 'Last 30 days',
        SavingsPeriod.halfYear => 'Last 6 months',
      },
      savedPer100kLabel: '\$ 0.00',
      totalSavingsLabel: '\$ 0.00',
      comparisonLine: '0 analyst decisions · 0 confirmed fraud cases',
      aegisCostLabel: 'review outcomes',
      comparisons: const [],
      costBreakdown: const [],
    );
  }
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
      recall: 0,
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
  }) async {
    return [];
  }
}
