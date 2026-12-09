import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

class ActivityCheckPaymentCard extends StatelessWidget {
  const ActivityCheckPaymentCard({super.key, required this.onTap, this.width});
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    return SizedBox(width: width, child: AppCard(
      color: AppColors.warm, borderRadius: AppRadii.md, padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: scale * 14, vertical: scale * 12),
          child: Row(children: [
            const Icon(Icons.fact_check_outlined, size: 17, color: AppColors.navy),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Check a payment manually', style: AppTypography.label.copyWith(color: AppColors.navy, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0)),
              Text('Get a decision before manual approval', style: AppTypography.caption.copyWith(fontSize: 10.5, letterSpacing: 0)),
            ])),
            const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.muted),
          ]),
        ),
      ),
    ));
  }
}
