import 'package:flutter/material.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/widgets/app_card.dart';

class SettingsProfileCard extends StatelessWidget {
  const SettingsProfileCard({
    required this.initials,
    required this.roleTitle,
    required this.teamSummary,
    required this.scale,
    super.key,
  });

  final String initials;
  final String roleTitle;
  final String teamSummary;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.all(scale * 14),
      borderRadius: AppRadii.lg,
      child: Row(
        children: [
          Container(
            width: scale * 40,
            height: scale * 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(scale * 11),
            ),
            child: Text(
              initials,
              style: AppTypography.label.copyWith(
                color: AppColors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
          ),
          SizedBox(width: scale * 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  roleTitle,
                  style: AppTypography.title.copyWith(
                    fontSize: 15,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  teamSummary,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10.5,
                    letterSpacing: 0,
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
