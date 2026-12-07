import 'package:aegis/features/startup/presentation/screens/onboarding_screen.dart';
import 'package:aegis/features/startup/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Startup screen layout constraints', () {
    testWidgets('Onboarding fits a compact viewport with scrollable content',
        (tester) async {
      await _setViewport(tester, const Size(320, 480));

      await tester.pumpWidget(
        MaterialApp(
          home: OnboardingScreen(onSkip: () {}, onNext: () {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('Onboarding fits a large viewport without overflow',
        (tester) async {
      await _setViewport(tester, const Size(480, 900));

      await tester.pumpWidget(
        MaterialApp(
          home: OnboardingScreen(onSkip: () {}, onNext: () {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('Splash fits a compact viewport', (tester) async {
      await _setViewport(tester, const Size(320, 480));

      await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Aegis'), findsOneWidget);
    });

    testWidgets('Splash fits a large viewport', (tester) async {
      await _setViewport(tester, const Size(480, 900));

      await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Aegis'), findsOneWidget);
    });
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
