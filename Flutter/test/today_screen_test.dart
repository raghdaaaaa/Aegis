import 'package:aegis/features/triage/data/data_sources/triage_queue_data_source.dart';
import 'package:aegis/features/triage/data/models/triage_models.dart';
import 'package:aegis/features/triage/presentation/screens/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TodayScreen', () {
    testWidgets('renders API-backed empty state without overflow at 320x480',
        (tester) async {
      await _setViewport(tester, const Size(320, 480));
      final source = _EmptyDashboardDataSource();
      addTearDown(source.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(dashboardDataSource: source)),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      _expectTodayContent();
    });

    testWidgets('renders dashboard metrics at the reference size',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _EmptyDashboardDataSource();
      addTearDown(source.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(dashboardDataSource: source)),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      _expectTodayContent();

      final scrollView = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      expect(scrollView.padding, isA<EdgeInsets>());
      final padding = scrollView.padding! as EdgeInsets;
      expect(padding.left, closeTo(18, 0.01));
      expect(padding.right, closeTo(18, 0.01));
    });

    testWidgets('shows a retry state when the dashboard API is unavailable',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _FailingDashboardDataSource();
      addTearDown(source.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(dashboardDataSource: source)),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Dashboard unavailable: offline'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('No attention items yet'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders without overflow at 480x900', (tester) async {
      await _setViewport(tester, const Size(480, 900));
      final source = _EmptyDashboardDataSource();
      addTearDown(source.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TodayScreen(dashboardDataSource: source)),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      _expectTodayContent();
    });
  });
}

void _expectTodayContent() {
  expect(find.text('Today'), findsWidgets);
  expect(
    find.byWidgetPredicate(
      (widget) => widget is Text &&
          const ['Good morning', 'Good afternoon', 'Good evening']
              .contains(widget.data),
    ),
    findsOneWidget,
  );
  expect(find.text('YOUR QUEUE'), findsOneWidget);
  expect(find.text('0'), findsOneWidget);
  expect(find.text('Start triage'), findsOneWidget);
  expect(find.text('—'), findsOneWidget);
  expect(find.text('Needs attention'), findsOneWidget);
  expect(find.text('No attention items yet'), findsOneWidget);
  expect(find.text('Savings'), findsOneWidget);
  expect(find.text('Confirmed fraud'), findsOneWidget);
  expect(find.text('Reviewed'), findsOneWidget);
  expect(find.text('OTP previews'), findsOneWidget);
}

class _EmptyDashboardDataSource extends TriageQueueDataSource {
  @override
  Future<TodayDashboardSnapshot> getDashboard() async {
    return const TodayDashboardSnapshot(
      queueCount: 0,
      confirmedFraudValue: 0,
      reviewedCount: 2,
      otpPreviewCount: 1,
      attentionEntries: [],
    );
  }
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}


class _FailingDashboardDataSource extends TriageQueueDataSource {
  @override
  Future<TodayDashboardSnapshot> getDashboard() async {
    throw Exception('offline');
  }
}
