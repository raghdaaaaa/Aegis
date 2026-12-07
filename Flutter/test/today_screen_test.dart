import 'package:aegis/features/triage/presentation/screens/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TodayScreen', () {
    testWidgets('renders the reference sections without overflow at 320x480',
        (tester) async {
      await _setViewport(tester, const Size(320, 480));

      await tester.pumpWidget(const MaterialApp(home: TodayScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      _expectTodayContent();
    });

    testWidgets('renders without overflow at the reference size',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));

      await tester.pumpWidget(const MaterialApp(home: TodayScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      _expectTodayContent();

      final scrollView =
          tester.widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
      expect(scrollView.padding, isA<EdgeInsets>());
      final padding = scrollView.padding! as EdgeInsets;
      expect(padding.left, closeTo(18, 0.01));
      expect(padding.right, closeTo(18, 0.01));

      expect(
        tester.getRect(find.text('Fisher-Schowalter')).bottom,
        lessThan(tester.getRect(find.text('Today')).top),
      );
      expect(tester.getRect(find.text('Today')).top, greaterThan(700));
    });

    testWidgets('renders without overflow at 480x900', (tester) async {
      await _setViewport(tester, const Size(480, 900));

      await tester.pumpWidget(const MaterialApp(home: TodayScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      _expectTodayContent();
    });
  });
}

void _expectTodayContent() {
  expect(find.text('Monday, 28 Dec 2020'), findsOneWidget);
  expect(find.text('Good morning'), findsOneWidget);
  expect(find.text('YOUR QUEUE'), findsOneWidget);
  expect(find.text('1,978'), findsOneWidget);
  expect(find.text('Start triage'), findsOneWidget);
  expect(find.text('93.2%'), findsOneWidget);
  expect(find.text('\$4,234'), findsOneWidget);
  expect(find.text('2,241'), findsOneWidget);
  expect(find.text('Needs attention'), findsOneWidget);
  expect(find.text('Rippin, Kub and Ma...'), findsOneWidget);
  expect(find.text('Lind-Buckridge'), findsOneWidget);
  expect(find.text('Fisher-Schowalter'), findsOneWidget);
  expect(find.text('Savings'), findsOneWidget);
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
