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
    testWidgets('renders API-derived case fields without fabricated costs',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        final viewModel = _queueViewModel();
        addTearDown(viewModel.dispose);

        await tester.pumpWidget(
          MaterialApp(home: TriageScreen(viewModel: viewModel)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Case 1 of 3'), findsOneWidget);
        expect(find.text('91 in 100 risk'), findsOneWidget);
        expect(find.text('ID tx-001'), findsOneWidget);
        expect(find.text('\$ 120.50'), findsOneWidget);
        expect(find.text('Example Store'), findsOneWidget);
        expect(find.text('Open full case'), findsOneWidget);
        expect(find.text('Legit'), findsOneWidget);
        expect(find.byTooltip('Open OTP preview'), findsOneWidget);
        expect(find.text('Fraud'), findsOneWidget);
        expect(find.text('COST OF EACH ACTION'), findsNothing);
      }
    });

    testWidgets('supports decisions, undo, completion, and reset',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = _queueViewModel(cases: [
        TriageTestData.primaryCase,
        TriageTestData.secondCase,
      ]);
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TriageScreen(viewModel: viewModel)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Legit'));
      await tester.pumpAndSettle();
      expect(find.text('Case 2 of 2'), findsOneWidget);
      expect(find.text('City Market'), findsOneWidget);

      await tester.tap(find.byTooltip('Undo last decision'));
      await tester.pumpAndSettle();
      expect(find.text('Case 1 of 2'), findsOneWidget);
      expect(find.text('Example Store'), findsOneWidget);

      await tester.tap(find.text('Legit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fraud'));
      await tester.pumpAndSettle();

      expect(find.text('Fraud decision saved'), findsOneWidget);
      await tester.tap(find.text('Next case · 0 left'));
      await tester.pumpAndSettle();

      expect(find.text('Queue reviewed'), findsOneWidget);
      expect(find.text('Review these cases again'), findsOneWidget);

      await tester.tap(find.text('Review these cases again'));
      await tester.pumpAndSettle();
      expect(find.text('Case 1 of 2'), findsOneWidget);
      expect(find.text('Example Store'), findsOneWidget);
    });

    testWidgets('supports swipe decisions using the same decision flow',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = _queueViewModel();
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
      expect(find.text('City Market'), findsOneWidget);

      await tester.drag(
        find.byKey(const ValueKey('triage-swipe-card')),
        const Offset(-140, 0),
      );
      await tester.pumpAndSettle();
      expect(viewModel.history.last.decision, TriageDecision.fraud);
      expect(find.text('Fraud decision saved'), findsOneWidget);

      await tester.tap(find.text('Next case · 1 left'));
      await tester.pumpAndSettle();
      expect(find.text('Online Retailer'), findsOneWidget);
    });
  });

  group('CaseDetailsScreen', () {
    testWidgets('shows model signals and honest unavailable states',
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
        expect(find.text('Case tx-001'), findsOneWidget);
        expect(find.text('Supervised model probability'), findsOneWidget);
        expect(find.textContaining('anomaly probability 0.82'), findsOneWidget);

        await tester.tap(find.text('Costs'));
        await tester.pumpAndSettle();
        expect(
          find.text('Cost estimates are not provided by the prediction API.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Card history'));
        await tester.pumpAndSettle();
        expect(
          find.text('Card history is not included in the prediction response.'),
          findsOneWidget,
        );
      }
    });
  });

  group('VerificationScreen and VerificationViewModel', () {
    testWidgets('renders API case details across viewport sizes',
        (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(360, 799),
        Size(480, 900),
      ]) {
        await _setViewport(tester, size);
        final viewModel = VerificationViewModel(
          triageCase: TriageTestData.verificationCase,
          enableTicker: false,
        );
        addTearDown(viewModel.dispose);

        await tester.pumpWidget(
          MaterialApp(home: VerificationScreen(viewModel: viewModel)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Verification'), findsOneWidget);
        expect(find.text('Verify'), findsOneWidget);
        expect(find.text('5:00'), findsOneWidget);
        expect(find.text('Grocery Store'), findsOneWidget);
        expect(find.text('\$ 107.23'), findsOneWidget);
        expect(find.text('Progress'), findsOneWidget);
      }
    });

    testWidgets('handles preview expiry, restart, escalation, and verified state',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final viewModel = VerificationViewModel(
        triageCase: TriageTestData.verificationCase,
        initialRemaining: const Duration(seconds: 2),
      );
      addTearDown(viewModel.dispose);

      await tester.pumpWidget(
        MaterialApp(home: VerificationScreen(viewModel: viewModel)),
      );

      expect(find.text('0:02'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Expired'), findsOneWidget);
      expect(find.text('Verification code expired'), findsOneWidget);

      await tester.tap(find.text('Restart preview'));
      await tester.pumpAndSettle();
      expect(find.text('5:00'), findsOneWidget);

      await tester.tap(find.text('Escalate now'));
      await tester.pumpAndSettle();
      expect(find.text('Review'), findsOneWidget);
      expect(find.text('Escalated to review'), findsOneWidget);

      viewModel.restartPreview();
      viewModel.markVerified();
      await tester.pumpAndSettle();
      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('Cardholder verified'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
    });
  });

  group('Today and triage navigation', () {
    testWidgets('navigates from Today through triage, case details, and OTP',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _TestTriageDataSource();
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

      await tester.tap(find.text('OTP preview'));
      await tester.pumpAndSettle();
      expect(find.byType(VerificationScreen), findsOneWidget);
      expect(find.text('Example Store'), findsOneWidget);
    });

    testWidgets('opens expired verification from the attention list',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _TestTriageDataSource();
      addTearDown(source.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(dashboardDataSource: source)),
      );
      await tester.pumpAndSettle();

      final expiredEntry = find.text('Online Retailer');
      await tester.ensureVisible(expiredEntry);
      await tester.tap(expiredEntry);
      await tester.pumpAndSettle();

      expect(find.byType(VerificationScreen), findsOneWidget);
      expect(find.text('Verification code expired'), findsOneWidget);
    });

    testWidgets('attention details, See all, and Triage navigation work',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _TestTriageDataSource();
      addTearDown(source.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(dashboardDataSource: source)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Example Store').first);
      await tester.pumpAndSettle();
      expect(find.byType(CaseDetailsScreen), findsOneWidget);
      expect(find.text('Case tx-001'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();
      expect(find.byType(TriageScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Close triage'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Triage'));
      await tester.pumpAndSettle();
      expect(find.byType(TriageScreen), findsOneWidget);
    });
  });
}

TriageQueueViewModel _queueViewModel({List<TriageCase>? cases}) {
  final queue = cases ?? TriageTestData.queue;
  return TriageQueueViewModel(
    cases: queue,
    displayTotalCount: queue.length,
  );
}

class _TestTriageDataSource extends TriageQueueDataSource {
  @override
  Future<List<TriageCase>> getFlaggedCases({int limit = 30}) async {
    return TriageTestData.queue.take(limit).toList();
  }

  @override
  Future<TriageQueuePage> getFlaggedCasePage({
    int limit = 30,
    int scanOffset = 0,
  }) async {
    return TriageQueuePage(
      cases: TriageTestData.queue.skip(scanOffset).take(limit).toList(),
      scanOffset: scanOffset + TriageTestData.queue.length,
      hasMore: false,
    );
  }

  @override
  Future<TodayDashboardSnapshot> getDashboard() async {
    return TodayDashboardSnapshot(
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

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
