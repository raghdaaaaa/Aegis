import 'package:aegis/features/auth/data/services/auth_service.dart';
import 'package:aegis/features/startup/presentation/screens/onboarding_screen.dart';
import 'package:aegis/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app opens onboarding when no user is signed in', (tester) async {
    await tester.pumpWidget(AegisApp(authService: _SignedOutAuthService()));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _SignedOutAuthService extends AuthService {
  @override
  Stream<User?> get authStateChanges => Stream<User?>.value(null);
}
