import 'package:aegis/features/auth/presentation/screens/login_screen.dart';
import 'package:aegis/core/widgets/app_brand_mark.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoginScreen responsive layout', () {
    testWidgets('renders without overflow at 320 by 480', (tester) async {
      await _setViewport(tester, const Size(320, 480));

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Sign in'), findsWidgets);
      expect(find.text('Continue with company SSO'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(AppBrandMark)).dy,
        closeTo(
          AppResponsive.scale(
            tester.element(find.byType(LoginScreen)),
            37.317,
          ),
          1,
        ),
      );
    });

    testWidgets('renders without overflow at 480 by 900', (tester) async {
      await _setViewport(tester, const Size(480, 900));

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Work email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(
        find.text(
          'Sign-in is protected by Firebase Authentication. '
          'Every analyst decision is recorded.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('logo respects a top display cutout', (tester) async {
      await _setViewport(tester, const Size(360, 799));
      tester.view.viewPadding = const FakeViewPadding(top: 24);
      addTearDown(tester.view.resetViewPadding);

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.byType(AppBrandMark)).dy,
        closeTo(37.317, 1),
      );
    });

    testWidgets('password visibility toggles locally', (tester) async {
      await _setViewport(tester, const Size(480, 900));

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();

      final passwordField = find.byKey(const ValueKey('password-field'));
      await tester.enterText(passwordField, 'sample-pass');
      expect(tester.widget<TextField>(passwordField).obscureText, isTrue);

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(passwordField).obscureText, isFalse);
      expect(find.text('Hide'), findsOneWidget);
    });
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
