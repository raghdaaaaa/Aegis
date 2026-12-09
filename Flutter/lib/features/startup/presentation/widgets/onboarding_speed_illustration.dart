import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';

class OnboardingSpeedIllustrationCard extends StatelessWidget {
  const OnboardingSpeedIllustrationCard({
    super.key,
    required this.scale,
  });

  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: scale * 176,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg - 1),
        child: CustomPaint(
          painter: const _OnboardingSpeedIllustrationPainter(),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _OnboardingSpeedIllustrationPainter extends CustomPainter {
  const _OnboardingSpeedIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final unit = (size.height / 176).clamp(0.75, 1.25);
    final center = Offset(size.width / 2, size.height / 2);

    // Subtle soft warm background shapes behind the shield.
    final warmBlobPaint = Paint()..color = const Color(0xFFE7DED7);
    final blushBlobPaint = Paint()..color = const Color(0xFFD9C7BD);
    final creamHaloPaint = Paint()..color = const Color(0xFFF0ECE4);

    canvas.drawCircle(
      center + Offset(18 * unit, -8 * unit),
      44 * unit,
      warmBlobPaint,
    );
    canvas.drawCircle(
      center + Offset(-20 * unit, 18 * unit),
      35 * unit,
      blushBlobPaint,
    );
    canvas.drawCircle(
      center + Offset(26 * unit, 28 * unit),
      19 * unit,
      creamHaloPaint,
    );

    // Crest shield centered slightly to the right to balance speed lines.
    final shieldCenter = center + Offset(12 * unit, 0);
    final outerShield = _buildShieldPath(
      center: shieldCenter,
      halfWidth: 40 * unit,
      topY: -47 * unit,
      shoulderY: -34 * unit,
      sideBottomY: 6 * unit,
      tipY: 48 * unit,
    );
    final innerShield = _buildShieldPath(
      center: shieldCenter,
      halfWidth: 34.5 * unit,
      topY: -41 * unit,
      shoulderY: -29.5 * unit,
      sideBottomY: 4 * unit,
      tipY: 41.5 * unit,
    );

    canvas.drawPath(
      outerShield,
      Paint()..color = Colors.white.withAlpha(225),
    );
    canvas.drawPath(
      outerShield,
      Paint()
        ..color = AppColors.navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1 * unit
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      innerShield,
      Paint()
        ..color = AppColors.navy.withAlpha(210)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25 * unit
        ..strokeJoin = StrokeJoin.round,
    );

    // Teal highlights along the shield corners & curves matching the design.
    final tealAccentPaint = Paint()
      ..color = AppColors.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2 * unit
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final sx = shieldCenter.dx;
    final sy = shieldCenter.dy;

    final topLeftAccent = Path()
      ..moveTo(sx - 23 * unit, sy - 38 * unit)
      ..lineTo(sx - 11 * unit, sy - 42.5 * unit);
    final topRightAccent = Path()
      ..moveTo(sx + 11 * unit, sy - 42.5 * unit)
      ..lineTo(sx + 23 * unit, sy - 38 * unit);
    final bottomLeftAccent = Path()
      ..moveTo(sx - 35 * unit, sy + 16 * unit)
      ..quadraticBezierTo(sx - 24 * unit, sy + 32 * unit, sx - 12 * unit, sy + 40 * unit);
    final bottomRightAccent = Path()
      ..moveTo(sx + 35 * unit, sy + 16 * unit)
      ..quadraticBezierTo(sx + 24 * unit, sy + 32 * unit, sx + 12 * unit, sy + 40 * unit);

    canvas.drawPath(topLeftAccent, tealAccentPaint);
    canvas.drawPath(topRightAccent, tealAccentPaint);
    canvas.drawPath(bottomLeftAccent, tealAccentPaint);
    canvas.drawPath(bottomRightAccent, tealAccentPaint);

    // Horizontal motion lines conveying fast low-friction checkout.
    final speedLinePaint = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * unit
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(shieldCenter.dx - 75 * unit, shieldCenter.dy - 9 * unit),
      Offset(shieldCenter.dx - 43 * unit, shieldCenter.dy - 9 * unit),
      speedLinePaint,
    );
    canvas.drawLine(
      Offset(shieldCenter.dx - 83 * unit, shieldCenter.dy + 1 * unit),
      Offset(shieldCenter.dx - 43 * unit, shieldCenter.dy + 1 * unit),
      speedLinePaint,
    );
    canvas.drawLine(
      Offset(shieldCenter.dx - 69 * unit, shieldCenter.dy + 11 * unit),
      Offset(shieldCenter.dx - 43 * unit, shieldCenter.dy + 11 * unit),
      speedLinePaint,
    );

    // Payment card floating across the center of the shield.
    final cardRect = Rect.fromCenter(
      center: shieldCenter + Offset(1 * unit, 1 * unit),
      width: 78 * unit,
      height: 48 * unit,
    );
    final cardRRect = RRect.fromRectAndRadius(
      cardRect,
      Radius.circular(6 * unit),
    );

    canvas.save();
    canvas.clipRRect(cardRRect);

    // Dark card body
    canvas.drawRect(cardRect, Paint()..color = const Color(0xFF0E1B2B));

    // Subtle geometric teal facets on the right side of the card.
    final backFacet = Path()
      ..moveTo(cardRect.left + cardRect.width * 0.48, cardRect.bottom)
      ..lineTo(cardRect.right - 8 * unit, cardRect.top)
      ..lineTo(cardRect.right, cardRect.top)
      ..lineTo(cardRect.right, cardRect.bottom)
      ..close();
    canvas.drawPath(backFacet, Paint()..color = const Color(0xFF0D5954));

    final frontFacet = Path()
      ..moveTo(cardRect.left + cardRect.width * 0.36, cardRect.top)
      ..lineTo(cardRect.left + cardRect.width * 0.72, cardRect.center.dy - 2 * unit)
      ..lineTo(cardRect.left + cardRect.width * 0.44, cardRect.bottom)
      ..lineTo(cardRect.left + cardRect.width * 0.62, cardRect.bottom)
      ..lineTo(cardRect.right, cardRect.center.dy + 4 * unit)
      ..lineTo(cardRect.right, cardRect.top)
      ..close();
    canvas.drawPath(frontFacet, Paint()..color = AppColors.teal);

    final innerTriangle = Path()
      ..moveTo(cardRect.right - 22 * unit, cardRect.top)
      ..lineTo(cardRect.right, cardRect.top)
      ..lineTo(cardRect.right, cardRect.top + 22 * unit)
      ..close();
    canvas.drawPath(innerTriangle, Paint()..color = const Color(0xFF179287));

    // Card chip
    final chipRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        cardRect.left + 8 * unit,
        cardRect.center.dy - 5 * unit,
        10 * unit,
        8 * unit,
      ),
      Radius.circular(2 * unit),
    );
    canvas.drawRRect(chipRect, Paint()..color = const Color(0xFF97A4B8));

    // Contactless wave glyph
    final wavePaint = Paint()
      ..color = const Color(0xFF97A4B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * unit
      ..strokeCap = StrokeCap.round;
    final waveOrigin = Offset(cardRect.left + 21 * unit, cardRect.center.dy - 1 * unit);
    for (var i = 0; i < 3; i++) {
      final r = (3.2 + i * 2.2) * unit;
      canvas.drawArc(
        Rect.fromCircle(center: waveOrigin, radius: r),
        -0.65,
        1.3,
        false,
        wavePaint,
      );
    }

    // Two small network circles bottom-right
    canvas.drawCircle(
      Offset(cardRect.right - 13 * unit, cardRect.bottom - 8 * unit),
      4 * unit,
      Paint()..color = const Color(0xFF7FA6AE),
    );
    canvas.drawCircle(
      Offset(cardRect.right - 8.5 * unit, cardRect.bottom - 8 * unit),
      4 * unit,
      Paint()..color = AppColors.teal.withAlpha(220),
    );

    canvas.restore();
  }

  Path _buildShieldPath({
    required Offset center,
    required double halfWidth,
    required double topY,
    required double shoulderY,
    required double sideBottomY,
    required double tipY,
  }) {
    final cx = center.dx;
    final cy = center.dy;
    return Path()
      ..moveTo(cx, cy + topY)
      ..lineTo(cx + halfWidth, cy + shoulderY)
      ..lineTo(cx + halfWidth, cy + sideBottomY)
      ..cubicTo(
        cx + halfWidth,
        cy + (sideBottomY + tipY) * 0.56,
        cx + halfWidth * 0.35,
        cy + tipY - 4,
        cx,
        cy + tipY,
      )
      ..cubicTo(
        cx - halfWidth * 0.35,
        cy + tipY - 4,
        cx - halfWidth,
        cy + (sideBottomY + tipY) * 0.56,
        cx - halfWidth,
        cy + sideBottomY,
      )
      ..lineTo(cx - halfWidth, cy + shoulderY)
      ..close();
  }

  @override
  bool shouldRepaint(covariant _OnboardingSpeedIllustrationPainter oldDelegate) =>
      false;
}
