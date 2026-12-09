import 'package:flutter/material.dart';

import '../../../startup/presentation/screens/onboarding_screen.dart';
import '../../../triage/presentation/screens/today_screen.dart';
import '../../data/services/auth_service.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, this.authService});

  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    final service = authService ?? AuthService();

    return StreamBuilder(
      stream: service.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.data != null) {
          return const TodayScreen();
        }

        return const OnboardingScreen();
      },
    );
  }
}
