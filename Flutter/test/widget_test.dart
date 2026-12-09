import 'package:flutter_test/flutter_test.dart';
import 'package:aegis/main.dart';
import 'package:aegis/features/triage/presentation/screens/verification_screen.dart';

void main() {
  testWidgets('Verification preview screen is displayed', (tester) async {
    await tester.pumpWidget(const AegisApp());

    expect(find.byType(VerificationScreen), findsOneWidget);
  });
}
