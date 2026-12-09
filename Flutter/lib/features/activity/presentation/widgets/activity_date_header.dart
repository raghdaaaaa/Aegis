import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_typography.dart';

class ActivityDateHeader extends StatelessWidget {
  const ActivityDateHeader({super.key, required this.label, this.width});
  final String label;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(label, style: AppTypography.label.copyWith(
        color: AppColors.muted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6,
      )),
    );
  }
}
