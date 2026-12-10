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

        final user = snapshot.data;
        if (user != null) {
          final name = user.displayName?.trim().isNotEmpty == true
              ? user.displayName!.trim()
              : user.email?.trim() ?? '';
          final parts = name
              .split(RegExp(r'\\s+'))
              .where((part) => part.isNotEmpty)
              .take(2)
              .toList();
          final initials = parts.isEmpty
              ? '—'
              : parts.map((part) => part[0].toUpperCase()).join();
          return TodayScreen(profileInitials: initials);
        }

        return const OnboardingScreen();
      },
    );
  }
}
