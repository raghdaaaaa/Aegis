import 'dart:async';

import 'package:aegis/features/activity/data/view_model/activity_view_model.dart';
import 'package:aegis/features/activity/presentation/screens/activity_screen.dart';
import 'package:aegis/features/auth/presentation/screens/login_screen.dart';
import 'package:aegis/features/payment_check/data/view_model/check_payment_view_model.dart';
import 'package:aegis/features/payment_check/presentation/screens/check_payment_screen.dart';
import 'package:aegis/features/startup/presentation/screens/onboarding_screen.dart';
import 'package:aegis/features/triage/data/data_sources/triage_sample_data_source.dart';
import 'package:aegis/features/triage/data/view_model/triage_queue_view_model.dart';
import 'package:aegis/features/triage/presentation/screens/case_details_screen.dart';
import 'package:aegis/features/triage/presentation/screens/fraud_stopped_screen.dart';
import 'package:aegis/features/triage/presentation/screens/today_screen.dart';
import 'package:aegis/features/triage/presentation/screens/triage_screen.dart';
import 'package:aegis/features/triage/presentation/screens/verification_screen.dart';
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
              triageCase: TriageSampleDataSource.keelingCristCase,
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
      final viewModel = TriageQueueViewModel();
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
    testWidgets('renders grouped sample transactions without overflow',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        await tester.pumpWidget(
          MaterialApp(
            home: ActivityScreen(key: ValueKey(size)),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Activity'), findsWidgets);
        expect(find.text('28 DEC 2020'), findsOneWidget);
        expect(find.text('27 DEC 2020'), findsOneWidget);
        expect(find.text('Rippin, Kub and Mann'), findsOneWidget);
        expect(find.text('Lind-Buckridge'), findsOneWidget);
        expect(find.text('Keeling-Crist'), findsOneWidget);
        expect(find.text('Heller, Gutmann and...'), findsOneWidget);
        expect(find.text('Kutch, Hermiston a...'), findsOneWidget);
        expect(find.text('Kozey-Boehm'), findsOneWidget);
      }
    });

    testWidgets('search filters by merchant, category, and ID', (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = ActivityViewModel();
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: ActivityScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      final searchField = find.byKey(const ValueKey('activity-search-field'));

      await tester.enterText(searchField, 'Kozey');
      await tester.pumpAndSettle();
      expect(find.text('Kozey-Boehm'), findsOneWidget);
      expect(find.text('Rippin, Kub and Mann'), findsNothing);

      await tester.enterText(searchField, 'Grocery');
      await tester.pumpAndSettle();
      expect(find.text('Heller, Gutmann and...'), findsOneWidget);
      expect(find.text('Kozey-Boehm'), findsNothing);

      await tester.enterText(searchField, '274178');
      await tester.pumpAndSettle();
      expect(find.text('Keeling-Crist'), findsOneWidget);

      await tester.enterText(searchField, 'not-found-xyz');
      await tester.pumpAndSettle();
      expect(find.text('No matching transactions'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(find.text('Rippin, Kub and Mann'), findsOneWidget);
    });

    testWidgets('tabs filter Review, Verify, Allowed, and All', (tester) async {
      await _setViewport(tester, const Size(360, 799));
      await tester.pumpWidget(const MaterialApp(home: ActivityScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.text('Rippin, Kub and Mann'), findsOneWidget);
      expect(find.text('Kozey-Boehm'), findsOneWidget);
      expect(find.text('Keeling-Crist'), findsNothing);
      expect(find.text('Heller, Gutmann and...'), findsNothing);

      await tester.tap(find.text('Verify'));
      await tester.pumpAndSettle();
      expect(find.text('Heller, Gutmann and...'), findsOneWidget);
      expect(find.text('Rippin, Kub and Mann'), findsNothing);

      await tester.tap(find.text('Allowed'));
      await tester.pumpAndSettle();
      expect(find.text('Kutch, Hermiston a...'), findsOneWidget);
      expect(find.text('Heller, Gutmann and...'), findsNothing);

      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('Keeling-Crist'), findsOneWidget);
      expect(find.text('Kozey-Boehm'), findsOneWidget);
    });

    testWidgets('filter sheet multi-selects, preserves on dismiss, and resets',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = ActivityViewModel();
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: ActivityScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Filter activity'));
      await tester.pumpAndSettle();
      expect(find.text('Filter'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);

      final sheetReviewChip = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Review'),
      );
      final sheetVerifyChip = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Verify'),
      );

      await tester.tap(sheetReviewChip);
      await tester.pumpAndSettle();
      await tester.tap(sheetVerifyChip);
      await tester.pumpAndSettle();

      expect(viewModel.selectedSheetFilters.length, 2);

      // Dismiss bottom sheet by tapping outside (top area) and verify preserved filters.
      await tester.tapAt(const Offset(180, 80));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Rippin, Kub and Mann'), findsOneWidget);
      expect(find.text('Heller, Gutmann and...'), findsOneWidget);
      expect(find.text('Keeling-Crist'), findsNothing);
      expect(find.text('Kutch, Hermiston a...'), findsNothing);

      // Reopen sheet and tap Reset.
      await tester.tap(find.byTooltip('Filter activity'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();

      expect(viewModel.selectedSheetFilters, isEmpty);
      expect(find.text('Keeling-Crist'), findsOneWidget);
      expect(find.text('Kutch, Hermiston a...'), findsOneWidget);
    });

    testWidgets('tapping activity rows opens CaseDetailsScreen or VerificationScreen',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      await tester.pumpWidget(const MaterialApp(home: ActivityScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Rippin, Kub and Mann'));
      await tester.pumpAndSettle();
      expect(find.byType(CaseDetailsScreen), findsOneWidget);
      expect(find.text('Case 108301'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(ActivityScreen), findsOneWidget);

      await tester.tap(find.text('Heller, Gutmann and...'));
      await tester.pumpAndSettle();
      expect(find.byType(VerificationScreen), findsOneWidget);
      expect(find.text('Heller, Gutmann and Zieme'), findsOneWidget);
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
        expect(find.text('\$5,920.50'), findsOneWidget);
        expect(find.text('Kozey-Boehm'), findsOneWidget);
        expect(find.text('Shopping online'), findsOneWidget);
        expect(find.text('•••7714'), findsOneWidget);
        expect(find.text('26 Dec 2020, 03:02'), findsOneWidget);
        expect(find.text('41.68, -73.12'), findsOneWidget);
        expect(find.text('118 km'), findsOneWidget);
        expect(
          find.text('Card history is loaded automatically.'),
          findsOneWidget,
        );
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

    testWidgets('default isolated submit reports unsupported backend contract honestly',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      await tester.pumpWidget(const MaterialApp(home: CheckPaymentScreen()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('check-submit-button')));
      await tester.tap(find.byKey(const ValueKey('check-submit-button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('check-submission-error')),
        findsOneWidget,
      );
      expect(
        find.textContaining('/predict'),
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
