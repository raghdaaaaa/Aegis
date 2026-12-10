import 'package:aegis/features/triage/data/data_sources/triage_queue_data_source.dart';
import 'package:aegis/features/triage/data/models/triage_models.dart';
import 'package:aegis/features/triage/data/view_model/today_view_model.dart';
import 'package:aegis/features/triage/presentation/screens/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TodayScreen', () {
    testWidgets('renders without overflow at 320x480', (tester) async {
      await _pumpToday(tester, const Size(320, 480));
      _expectTodayContent();
    });

    testWidgets('renders without overflow at 360x799', (tester) async {
      await _pumpToday(tester, const Size(360, 799));
      _expectTodayContent();

      final scrollView = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      final padding = scrollView.padding! as EdgeInsets;
      expect(padding.left, closeTo(18, 0.01));
      expect(padding.right, closeTo(18, 0.01));
    });

    testWidgets('renders without overflow at 480x900', (tester) async {
      await _pumpToday(tester, const Size(480, 900));
      _expectTodayContent();
    });

    testWidgets('explains that notifications are not connected',
        (tester) async {
      await _pumpToday(tester, const Size(360, 799));

      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      expect(
        find.textContaining('Notifications are not connected'),
        findsOneWidget,
      );

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Today'), findsWidgets);
    });
  });
}

Future<void> _pumpToday(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final source = _EmptyDashboardDataSource();
  addTearDown(source.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: TodayScreen(viewModel: TodayViewModel(dataSource: source)),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void _expectTodayContent() {
  expect(find.text('Today'), findsWidgets);
  expect(
    find.textContaining(RegExp(r'^Good (morning|afternoon|evening)$')),
    findsOneWidget,
  );
  expect(find.text('YOUR QUEUE'), findsOneWidget);
  expect(find.text('0'), findsNWidgets(3));
  expect(find.text('Start triage'), findsOneWidget);
  expect(find.text('Needs attention'), findsOneWidget);
  expect(find.text('No attention items yet'), findsOneWidget);
  expect(find.text('Savings'), findsOneWidget);
}

class _EmptyDashboardDataSource extends TriageQueueDataSource {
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
