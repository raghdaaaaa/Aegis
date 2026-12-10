import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/widgets/app_brand_mark.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
  }

  @override
  void dispose() {
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _SplashOrbitPainter()),
          SafeArea(
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppBrandMark(size: 83.415),
                      const SizedBox(height: 12),
                      Text('Aegis', style: AppTypography.splashTitle),
                      const SizedBox(height: 4),
                      Text(
                        'Every transaction, weighed in dollars.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmall.copyWith(
                          color: const Color.fromARGB(166, 255, 255, 255),
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 64),
                    child: Text(
                      "Preparing your workspace...",
                      style: AppTypography.caption.copyWith(
                        color: const Color.fromARGB(128, 255, 255, 255),
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashOrbitPainter extends CustomPainter {
  const _SplashOrbitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color.fromARGB(13, 255, 255, 255)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final center = Offset(size.width / 2, size.height * 0.447);
    const firstDiameter = 127.059;
    const diameterStep = 84.706;

    for (var diameter = firstDiameter;
        diameter <= size.height + diameterStep;
        diameter += diameterStep) {
      canvas.drawCircle(center, diameter / 2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashOrbitPainter oldDelegate) => false;
}
