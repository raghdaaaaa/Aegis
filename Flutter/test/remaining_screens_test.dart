import 'dart:async';

import 'package:aegis/features/activity/data/models/activity_models.dart';
import 'package:aegis/features/activity/data/view_model/activity_view_model.dart';
import 'package:aegis/features/activity/presentation/screens/activity_screen.dart';
import 'package:aegis/features/auth/presentation/screens/login_screen.dart';
import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:aegis/features/payment_check/data/models/demo_transaction_models.dart';
import 'package:aegis/features/payment_check/data/view_model/demo_transaction_view_model.dart';
import 'package:aegis/features/payment_check/presentation/screens/check_payment_screen.dart';
import 'package:aegis/features/startup/presentation/screens/onboarding_screen.dart';
import 'fixtures/triage_test_data.dart';
import 'package:aegis/features/triage/data/view_model/triage_queue_view_model.dart';
import 'package:aegis/features/triage/presentation/screens/fraud_stopped_screen.dart';
import 'package:aegis/features/triage/presentation/screens/today_screen.dart';
import 'package:aegis/features/triage/presentation/screens/triage_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FraudStoppedScreen', () {
    testWidgets('shows the saved decision and unavailable external actions across viewports',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        await tester.pumpWidget(
          MaterialApp(
            home: FraudStoppedScreen(
              key: ValueKey(size),
              triageCase: TriageTestData.primaryCase,
              remainingCasesCount: 2,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Fraud decision saved'), findsOneWidget);
        expect(find.text('Example Store · ID tx-001'), findsOneWidget);
        expect(find.text('\$ 120.50'), findsOneWidget);
        expect(find.textContaining('The analyst decision is saved.'), findsOneWidget);
        expect(find.text('Analyst decision recorded'), findsOneWidget);
        expect(find.text('External actions are not connected'), findsOneWidget);
        expect(find.text('Card freezing and customer notifications are not performed by this app.'), findsOneWidget);
        expect(find.text('Cardholder told'), findsNothing);
        expect(find.text('SMS and email'), findsNothing);
        expect(find.text('Saved as a label'), findsNothing);
        expect(find.text('Follow-up steps are proposals; local preview only'), findsNothing);
        expect(find.text('Next case · 2 left'), findsOneWidget);
      }
    });

    testWidgets('undo on FraudStopped restores case in TriageScreen',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = TriageQueueViewModel(
        cases: [
          TriageTestData.primaryCase,
          TriageTestData.secondCase,
        ],
        displayTotalCount: 2,
      );
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TriageScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Fraud'));
      await tester.pumpAndSettle();
      expect(find.byType(FraudStoppedScreen), findsOneWidget);
      expect(find.text('Next case · 1 left'), findsOneWidget);

      await tester.tap(find.byTooltip('Undo decision'));
      await tester.pumpAndSettle();

      expect(find.byType(TriageScreen), findsOneWidget);
      expect(find.text('Example Store'), findsOneWidget);
      expect(viewModel.reviewedCount, 0);
    });
  });

  group('ActivityScreen and ActivityFilterSheet', () {
    final items = [
      const ActivityTransactionItem(
        id: 'TX-101', dateGroup: 'TODAY', initials: 'AB',
        merchant: 'Alpha Store', category: 'Grocery', timeLabel: '10:30',
        amountLabel: '\$42.00', action: ActivityActionFilter.review,
        decisionLabel: 'Review', status: ActivityStatus.critical,
      ),
      const ActivityTransactionItem(
        id: 'TX-102', dateGroup: 'TODAY', initials: 'CD',
        merchant: 'City Market', category: 'Retail', timeLabel: '09:15',
        amountLabel: '\$18.00', action: ActivityActionFilter.verify,
        decisionLabel: 'Verify', status: ActivityStatus.warning,
      ),
      const ActivityTransactionItem(
        id: 'TX-103', dateGroup: 'YESTERDAY', initials: 'EF',
        merchant: 'Green Shop', category: 'Grocery', timeLabel: '18:00',
        amountLabel: '\$25.00', action: ActivityActionFilter.allowed,
        decisionLabel: 'Allowed', status: ActivityStatus.positive,
      ),
    ];

    ActivityViewModel createViewModel() => ActivityViewModel(items: items);

    testWidgets('shows an empty state before the API provides transactions', (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = ActivityViewModel();
      addTearDown(viewModel.dispose);
      await tester.pumpWidget(MaterialApp(home: ActivityScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();
      expect(find.text('Activity'), findsNWidgets(2));
      expect(find.text('No transactions yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders reusable transaction rows across viewports', (tester) async {
      for (final size in const [Size(320, 480), Size(360, 799), Size(480, 900)]) {
        await _setViewport(tester, size);
        await tester.pumpWidget(MaterialApp(home: ActivityScreen(viewModel: createViewModel())));
        await tester.pumpAndSettle();
        expect(find.text('Alpha Store'), findsOneWidget);
        expect(find.text('City Market'), findsOneWidget);
        expect(find.text('Green Shop'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('search filters by merchant, category, and transaction ID', (tester) async {
      final viewModel = createViewModel();
      addTearDown(viewModel.dispose);
      await tester.pumpWidget(MaterialApp(home: ActivityScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();
      final searchField = find.byKey(const ValueKey('activity-search-field'));

      await tester.enterText(searchField, 'Alpha');
      await tester.pumpAndSettle();
      expect(find.text('Alpha Store'), findsOneWidget);
      expect(find.text('City Market'), findsNothing);

      await tester.enterText(searchField, 'Grocery');
      await tester.pumpAndSettle();
      expect(find.text('Alpha Store'), findsOneWidget);
      expect(find.text('Green Shop'), findsOneWidget);

      await tester.enterText(searchField, 'TX-102');
      await tester.pumpAndSettle();
      expect(find.text('City Market'), findsOneWidget);
      expect(find.text('Alpha Store'), findsNothing);
    });

    testWidgets('tabs filter transactions by action', (tester) async {
      final viewModel = createViewModel();
      addTearDown(viewModel.dispose);
      await tester.pumpWidget(MaterialApp(home: ActivityScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Review').first);
      await tester.pumpAndSettle();
      expect(find.text('Alpha Store'), findsOneWidget);
      expect(find.text('City Market'), findsNothing);

      await tester.tap(find.text('Verify').first);
      await tester.pumpAndSettle();
      expect(find.text('City Market'), findsOneWidget);
      expect(find.text('Alpha Store'), findsNothing);
    });

    testWidgets('filter sheet supports multi-select and reset', (tester) async {
      final viewModel = createViewModel();
      addTearDown(viewModel.dispose);
      await tester.pumpWidget(MaterialApp(home: ActivityScreen(viewModel: viewModel)));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Filter activity'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Review')));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text('Verify')));
      await tester.pumpAndSettle();
      expect(viewModel.selectedFilters.length, 2);

      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(viewModel.selectedFilters, isEmpty);
    });
  });

  group('CheckPaymentScreen', () {
    testWidgets('renders initial reference values cleanly across viewports',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        final viewModel = DemoTransactionViewModel(
          dataSource: _EmptyDemoTransactionDataSource(),
        );
        addTearDown(viewModel.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: CheckPaymentScreen(
              key: ValueKey(size),
              viewModel: viewModel,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Check a payment'), findsOneWidget);
        expect(find.textContaining('Choose a transaction from the test dataset'), findsOneWidget);
        expect(find.textContaining('Earlier card transactions are retrieved from fraudTrain.csv.'), findsOneWidget);
        expect(find.text('Select transaction'), findsOneWidget);
        expect(find.text('Get decision'), findsOneWidget);
      }
    });

    testWidgets('shows the API empty state and disables decision without a selection',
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

      expect(find.text('Select transaction'), findsOneWidget);
      expect(find.text('No benchmark transactions are available.'), findsOneWidget);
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

  group('Navigation integration from TodayScreen', () {
    testWidgets('navigates Today -> Activity -> Check a payment -> Today',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      await tester.pumpWidget(const MaterialApp(home: TodayScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Activity'));
      await tester.pumpAndSettle();
      expect(find.byType(ActivityScreen), findsOneWidget);

      await tester.ensureVisible(find.text('Check a payment manually'));
      await tester.tap(find.text('Check a payment manually'));
      await tester.pumpAndSettle();
      expect(find.byType(CheckPaymentScreen), findsOneWidget);

      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);
    });

    testWidgets(
        'returns to existing TodayScreen when OnboardingScreen and LoginScreen are underneath',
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
          MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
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

      await tester.tap(find.text('Activity'));
      await tester.pumpAndSettle();
      expect(find.byType(ActivityScreen), findsOneWidget);

      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(
        find.byType(TodayScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        identical(tester.state(find.byType(TodayScreen)), initialTodayState),
        isTrue,
      );
      expect(navigatorKey.currentState!.canPop(), isTrue);

      await tester.tap(find.text('Activity'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Check a payment manually'));
      await tester.tap(find.text('Check a payment manually'));
      await tester.pumpAndSettle();
      expect(find.byType(CheckPaymentScreen), findsOneWidget);

      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(
        find.byType(TodayScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        identical(tester.state(find.byType(TodayScreen)), initialTodayState),
        isTrue,
      );
      expect(navigatorKey.currentState!.canPop(), isTrue);
    });

    testWidgets(
        'opens TodayScreen cleanly when ActivityScreen has no TodayScreen underneath',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      await tester.pumpWidget(const MaterialApp(home: ActivityScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.byType(ActivityScreen, skipOffstage: false), findsNothing);
    });
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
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
