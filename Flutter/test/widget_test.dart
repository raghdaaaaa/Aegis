import 'package:flutter_test/flutter_test.dart';
import 'package:aegis/main.dart';
import 'package:aegis/features/startup/presentation/screens/onboarding_screen.dart';

void main() {
  testWidgets('Onboarding screen is displayed on app launch', (tester) async {
    await tester.pumpWidget(const AegisApp());

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
