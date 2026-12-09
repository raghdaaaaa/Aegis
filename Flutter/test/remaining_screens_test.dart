import 'dart:async';

import 'package:aegis/features/activity/data/models/activity_models.dart';
import 'package:aegis/features/activity/data/view_model/activity_view_model.dart';
import 'package:aegis/features/activity/presentation/screens/activity_screen.dart';
import 'package:aegis/features/auth/presentation/screens/login_screen.dart';
import 'package:aegis/features/payment_check/data/view_model/check_payment_view_model.dart';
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
    testWidgets('renders checklist and counts cleanly across viewport sizes',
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
              triageCase: TriageTestData.keelingCristCase,
              remainingCasesCount: 1977,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Fraud stopped'), findsOneWidget);
        expect(find.text('Keeling-Crist · ID 274178'), findsOneWidget);
        expect(find.text('\$1,320.92'), findsOneWidget);
        expect(find.text('kept from being lost'), findsOneWidget);
        expect(find.text('Card frozen'), findsOneWidget);
        expect(find.text('Replacement requested'), findsOneWidget);
        expect(find.text('Cardholder told'), findsOneWidget);
        expect(find.text('SMS and email'), findsOneWidget);
        expect(find.text('Saved as a label'), findsOneWidget);
        expect(
          find.text('Used next time the model is retrained'),
          findsOneWidget,
        );
        expect(find.text('Next case · 1,977 left'), findsOneWidget);
      }
    });

    testWidgets('undo on FraudStopped restores case in TriageScreen',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = TriageQueueViewModel(
        cases: [
          TriageTestData.primaryCase,
          TriageTestData.lindBuckridgeCase,
        ],
        displayTotalCount: 1978,
      );
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TriageScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Fraud'));
      await tester.pumpAndSettle();
      expect(find.byType(FraudStoppedScreen), findsOneWidget);
      expect(find.text('Next case · 1,977 left'), findsOneWidget);

      await tester.tap(find.byTooltip('Undo decision'));
      await tester.pumpAndSettle();

      expect(find.byType(TriageScreen), findsOneWidget);
      expect(find.text('Rippin, Kub and Mann'), findsOneWidget);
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
      await tester.pumpWidget(const MaterialApp(home: ActivityScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Activity'), findsOneWidget);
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

      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.text('Alpha Store'), findsOneWidget);
      expect(find.text('City Market'), findsNothing);

      await tester.tap(find.text('Verify'));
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
        await tester.pumpWidget(
          MaterialApp(home: CheckPaymentScreen(key: ValueKey(size))),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Check a payment'), findsOneWidget);
        expect(
          find.text('Get a decision before you approve it manually'),
          findsOneWidget,
        );
        expect(find.text('Select category'), findsOneWidget);
        expect(find.text('Card history will be provided by the API.'), findsOneWidget);
        expect(find.text('Get decision'), findsOneWidget);
      }
    });

    testWidgets('validates required/coordinate fields, picks category, and shows loading/error states',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final completer = Completer<void>();
      final viewModel = CheckPaymentViewModel(
        onSubmit: (_) => completer.future,
      );
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: CheckPaymentScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      // Category picker works.
      await tester.tap(find.byKey(const ValueKey('check-category-selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Grocery'));
      await tester.pumpAndSettle();
      expect(viewModel.category, 'Grocery');

      // Invalid fields trigger inline validation errors.
      await tester.enterText(
        find.byKey(const ValueKey('check-amount-field')),
        '0',
      );
      await tester.enterText(
        find.byKey(const ValueKey('check-merchant-field')),
        '',
      );
      await tester.enterText(
        find.byKey(const ValueKey('check-location-field')),
        'invalid-coords',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('check-submit-button')));
      await tester.tap(find.byKey(const ValueKey('check-submit-button')));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid amount greater than 0'), findsOneWidget);
      expect(find.text('Merchant name is required'), findsOneWidget);
      expect(
        find.text('Enter coordinates as latitude, longitude'),
        findsOneWidget,
      );
      expect(completer.isCompleted, isFalse);

      // Valid submission shows loading state then handles error cleanly.
      await tester.enterText(
        find.byKey(const ValueKey('check-amount-field')),
        '150.00',
      );
      await tester.enterText(
        find.byKey(const ValueKey('check-merchant-field')),
        'Kozey-Boehm',
      );
      await tester.enterText(
        find.byKey(const ValueKey('check-location-field')),
        '41.68, -73.12',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('check-submit-button')));
      await tester.tap(find.byKey(const ValueKey('check-submit-button')));
      await tester.pump();

      expect(viewModel.isSubmitting, isTrue);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.completeError(Exception('Decision API endpoint unavailable'));
      await tester.pumpAndSettle();

      expect(viewModel.isSubmitting, isFalse);
      expect(
        find.byKey(const ValueKey('check-submission-error')),
        findsOneWidget,
      );
    });

    testWidgets('default submit reports that the backend is not connected',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      await tester.pumpWidget(const MaterialApp(home: CheckPaymentScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const ValueKey('check-amount-field')), '125.00');
      await tester.enterText(find.byKey(const ValueKey('check-merchant-field')), 'Test merchant');
      await tester.tap(find.byKey(const ValueKey('check-category-selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Grocery'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('check-card-field')), '1234');
      await tester.enterText(find.byKey(const ValueKey('check-when-field')), 'Today');
      await tester.enterText(find.byKey(const ValueKey('check-location-field')), '30.0, 31.0');

      await tester.ensureVisible(find.byKey(const ValueKey('check-submit-button')));
      await tester.tap(find.byKey(const ValueKey('check-submit-button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('check-submission-error')),
        findsOneWidget,
      );
      expect(
        find.textContaining('Decision lookup is not connected to the API yet'),
        findsOneWidget,
      );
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
