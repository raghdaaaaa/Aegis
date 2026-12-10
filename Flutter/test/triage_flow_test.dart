import 'fixtures/triage_test_data.dart';
import 'package:aegis/features/triage/data/data_sources/triage_queue_data_source.dart';
import 'package:aegis/features/triage/data/models/triage_models.dart';
import 'package:aegis/features/triage/data/view_model/triage_queue_view_model.dart';
import 'package:aegis/features/triage/data/view_model/verification_view_model.dart';
import 'package:aegis/features/triage/presentation/screens/case_details_screen.dart';
import 'package:aegis/features/triage/presentation/screens/today_screen.dart';
import 'package:aegis/features/triage/presentation/screens/triage_screen.dart';
import 'package:aegis/features/triage/presentation/screens/verification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TriageScreen', () {
    testWidgets('renders case content, actions, and costs without overflow',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        final source = _TestTriageQueueDataSource();
        addTearDown(source.dispose);
        await tester.pumpWidget(
          MaterialApp(home: TriageScreen(dataSource: source)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Case 1 of 3'), findsOneWidget);
        expect(find.text('76 in 100 risk'), findsOneWidget);
        expect(find.text('ID 108301'), findsOneWidget);
        expect(find.text('\$4,152.73'), findsOneWidget);
        expect(find.text('Rippin, Kub and Mann'), findsOneWidget);
        expect(find.text('Allow'), findsOneWidget);
        expect(find.text('Verify'), findsOneWidget);
        expect(find.text('Review'), findsOneWidget);
        expect(find.text('Open full case'), findsOneWidget);
        expect(find.text('Legit'), findsOneWidget);
        expect(find.text('Fraud'), findsOneWidget);
      }
    });

    testWidgets('supports button triage, undo, completion state, and reset',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = TriageQueueViewModel(
        cases: [
          TriageTestData.primaryCase,
          TriageTestData.lindBuckridgeCase,
        ],
        displayTotalCount: 2,
      );
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TriageScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Legit'));
      await tester.pumpAndSettle();
      expect(find.text('Case 2 of 2'), findsOneWidget);
      expect(find.text('Lind-Buckridge'), findsOneWidget);

      await tester.tap(find.byTooltip('Undo last decision'));
      await tester.pumpAndSettle();
      expect(find.text('Case 1 of 2'), findsOneWidget);
      expect(find.text('Rippin, Kub and Mann'), findsOneWidget);

      await tester.tap(find.text('Legit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fraud'));
      await tester.pumpAndSettle();

      expect(find.text('Fraud marked'), findsOneWidget);
      await tester.tap(find.text('Next case · 0 left'));
      await tester.pumpAndSettle();

      expect(find.text('Queue reviewed'), findsOneWidget);
      expect(find.text('Review these cases again'), findsOneWidget);

      await tester.tap(find.text('Review these cases again'));
      await tester.pumpAndSettle();
      expect(find.text('Rippin, Kub and Mann'), findsOneWidget);
    });

    testWidgets('supports horizontal swipe right for legit and left for fraud',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = TriageQueueViewModel(
        cases: [
          TriageTestData.primaryCase,
          TriageTestData.lindBuckridgeCase,
          TriageTestData.fisherSchowalterCase,
        ],
        displayTotalCount: 3,
      );
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TriageScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      await tester.drag(
        find.byKey(const ValueKey('triage-swipe-card')),
        const Offset(140, 0),
      );
      await tester.pumpAndSettle();
      expect(viewModel.history.last.decision, TriageDecision.legit);
      expect(find.text('Lind-Buckridge'), findsOneWidget);

      await tester.drag(
        find.byKey(const ValueKey('triage-swipe-card')),
        const Offset(-140, 0),
      );
      await tester.pumpAndSettle();
      expect(viewModel.history.last.decision, TriageDecision.fraud);
      expect(find.text('Fraud marked'), findsOneWidget);
      await tester.tap(find.text('Next case · 1 left'));
      await tester.pumpAndSettle();
      expect(find.text('Fisher-Schowalter'), findsOneWidget);
    });
  });

  group('CaseDetailsScreen (Why, Costs, Card history)', () {
    testWidgets('switches across Why, Costs, and Card history tabs cleanly',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        await tester.pumpWidget(
          MaterialApp(
            home: CaseDetailsScreen(
              key: ValueKey(size),
              triageCase: TriageTestData.primaryCase,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Case 108301'), findsOneWidget);
        expect(find.text('Review'), findsOneWidget);
        expect(find.text('Amount vs card average'), findsOneWidget);
        expect(find.text('Time of day'), findsOneWidget);
        expect(find.text('Distance to merchant'), findsOneWidget);
        expect(find.text('Category share on this card'), findsOneWidget);
        expect(find.textContaining('anomaly probability 0.93'), findsOneWidget);
        expect(find.text('Send OTP'), findsOneWidget);

        await tester.tap(find.text('Costs'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('EXPECTED COST BY ACTION'), findsOneWidget);
        expect(find.text('Lowest expected cost'), findsOneWidget);
        expect(find.text('Cheapest'), findsOneWidget);

        await tester.tap(find.text('Card history'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Card ••4410'), findsOneWidget);
        expect(find.text('LAST 16 PAYMENTS'), findsOneWidget);
        expect(find.text('Average \$441'), findsOneWidget);
        expect(find.text('Latest is 9.4×'), findsOneWidget);
        expect(find.text('Payments in 24h'), findsOneWidget);
        expect(find.text('Since last one'), findsOneWidget);
        expect(find.text('Usual distance'), findsOneWidget);
        expect(find.text('Recent payments'), findsOneWidget);
        expect(find.text('Schultz, Simonis and Little'), findsOneWidget);
      }
    });
  });

  group('VerificationScreen & VerificationViewModel', () {
    testWidgets('renders waiting state across viewport sizes without overflow',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        final viewModel = VerificationViewModel(triageCase: TriageTestData.verificationSampleCase, enableTicker: false);
        addTearDown(viewModel.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: VerificationScreen(
              key: ValueKey(size),
              viewModel: viewModel,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Verification'), findsOneWidget);
        expect(find.text('Verify'), findsOneWidget);
        expect(find.text('4:12'), findsOneWidget);
        expect(find.text('Waiting for the cardholder'), findsOneWidget);
        expect(find.text('Heller, Gutmann and Zieme'), findsOneWidget);
        expect(find.text('\$107.23'), findsOneWidget);
        expect(find.text('Progress'), findsOneWidget);
        expect(find.text('Flagged · 1.4 in 100 risk'), findsOneWidget);
        expect(find.text('Code sent'), findsOneWidget);
        expect(find.text('Waiting for reply'), findsOneWidget);
        expect(find.text('Escalate to review'), findsOneWidget);
        expect(find.text('Resend code'), findsOneWidget);
        expect(find.text('Escalate now'), findsOneWidget);
      }
    });

    testWidgets('handles countdown expiry, resend, escalation, and verified state',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = VerificationViewModel(
        triageCase: TriageTestData.verificationSampleCase,
        initialRemaining: const Duration(seconds: 2),
      );
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: VerificationScreen(viewModel: viewModel),
        ),
      );

      expect(find.text('0:02'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.text('Expired'), findsOneWidget);
      expect(find.text('Verification code expired'), findsOneWidget);

      await tester.tap(find.text('Resend code'));
      await tester.pump();
      expect(find.text('Verify'), findsOneWidget);
      expect(find.text('4:12'), findsOneWidget);

      await tester.tap(find.text('Escalate now'));
      await tester.pumpAndSettle();
      expect(find.text('Review'), findsOneWidget);
      expect(find.text('Escalated to review'), findsOneWidget);

      viewModel.resendCode();
      viewModel.markVerified();
      await tester.pumpAndSettle();
      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('Cardholder verified'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
    });
  });

  group('End-to-end navigation from TodayScreen', () {
    testWidgets('navigates Today -> Triage -> Case Details -> Verification',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _TestTriageQueueDataSource();
      addTearDown(source.dispose);
      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(dashboardDataSource: source)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start triage'));
      await tester.pumpAndSettle();
      expect(find.byType(TriageScreen), findsOneWidget);

      await tester.tap(find.text('Open full case'));
      await tester.pumpAndSettle();
      expect(find.byType(CaseDetailsScreen), findsOneWidget);

      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();
      expect(find.byType(VerificationScreen), findsOneWidget);
      expect(find.text('Rippin, Kub and Mann'), findsOneWidget);
    });

    testWidgets(
        'tapping expired attention row opens Verification in expired state',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _TestTriageQueueDataSource();
      addTearDown(source.dispose);
      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(dashboardDataSource: source)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Fisher-Schowalter'));
      await tester.pumpAndSettle();
      expect(find.byType(VerificationScreen), findsOneWidget);
      expect(find.text('Verification code expired'), findsOneWidget);
    });

    testWidgets('tapping attention case, See all, and Triage nav navigates cleanly',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _TestTriageQueueDataSource();
      addTearDown(source.dispose);
      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(dashboardDataSource: source)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Rippin, Kub and Ma...'));
      await tester.pumpAndSettle();
      expect(find.byType(CaseDetailsScreen), findsOneWidget);
      expect(find.text('Case 108301'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);

      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();
      expect(find.byType(TriageScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Close triage'));
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);

      await tester.tap(find.text('Triage'));
      await tester.pumpAndSettle();
      expect(find.byType(TriageScreen), findsOneWidget);
    });
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}


class _TestTriageQueueDataSource extends TriageQueueDataSource {
  @override
  Future<List<TriageCase>> getFlaggedCases({int limit = 30}) async {
    return TriageTestData.queue.take(limit).toList();
  }

  @override
  Future<TodayDashboardSnapshot> getDashboard() async {
    return const TodayDashboardSnapshot(
      queueCount: 3,
      confirmedFraudValue: 0,
      reviewedCount: 0,
      otpSentCount: 0,
      attentionEntries: TriageTestData.attentionEntries,
    );
  }

  @override
  Future<void> recordDecision(
    String transactionId,
    TriageDecision decision,
  ) async {}

  @override
  Future<void> deleteDecision(String transactionId) async {}
}
