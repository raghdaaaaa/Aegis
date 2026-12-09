import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';

class ActivitySearchField extends StatelessWidget {
  const ActivitySearchField({super.key, required this.controller, required this.onChanged, required this.onClear, this.width});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    return SizedBox(
      width: width,
      height: scale * 44,
      child: TextField(
        key: const ValueKey('activity-search-field'),
        controller: controller,
        onChanged: onChanged,
        style: AppTypography.body.copyWith(fontSize: 13, letterSpacing: 0),
        decoration: InputDecoration(
          isDense: true,
          hintText: 'Merchant, category or ID',
          hintStyle: AppTypography.body.copyWith(color: AppColors.muted, fontSize: 12.5, letterSpacing: 0),
          prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.muted),
          suffixIcon: controller.text.isEmpty ? null : IconButton(
            tooltip: 'Clear search',
            icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.muted),
            onPressed: onClear,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        ),
      ),
    );
  }
}
