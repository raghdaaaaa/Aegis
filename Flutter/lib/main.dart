import 'package:aegis/features/triage/presentation/screens/verification_screen.dart';
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/startup/presentation/screens/onboarding_screen.dart';

void main() {
  runApp(const AegisApp());
}

class AegisApp extends StatelessWidget {
  const AegisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'Aegis',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: VerificationScreen());
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'Aegis',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
