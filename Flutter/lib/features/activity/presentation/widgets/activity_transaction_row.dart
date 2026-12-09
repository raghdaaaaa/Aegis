import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import '../../data/models/activity_models.dart';

class ActivityTransactionRow extends StatelessWidget {
  const ActivityTransactionRow({super.key, required this.item, this.onTap, this.width});
  final ActivityTransactionItem item;
  final VoidCallback? onTap;
  final double? width;

  Color get _backgroundColor => switch (item.status) {
    ActivityStatus.critical => AppColors.redTint,
    ActivityStatus.warning => AppColors.amberTint,
    ActivityStatus.positive => AppColors.tealTint,
    ActivityStatus.neutral => AppColors.warm,
  };
  Color get _foregroundColor => switch (item.status) {
    ActivityStatus.critical => AppColors.red,
    ActivityStatus.warning => AppColors.amber,
    ActivityStatus.positive => AppColors.teal,
    ActivityStatus.neutral => AppColors.muted,
  };

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    return SizedBox(width: width, child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: scale * 10.5),
        child: Row(children: [
          Container(
            width: scale * 38, height: scale * 38, alignment: Alignment.center,
            decoration: BoxDecoration(color: _backgroundColor, borderRadius: BorderRadius.circular(scale * 10.5)),
            child: Text(item.initials, style: AppTypography.label.copyWith(color: _foregroundColor, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0)),
          ),
          SizedBox(width: scale * 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.merchant, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.label.copyWith(color: AppColors.navy, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0)),
            const SizedBox(height: 2),
            Text('${item.category} · ${item.timeLabel}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.caption.copyWith(fontSize: 10, letterSpacing: 0)),
          ])),
          SizedBox(width: scale * 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(item.amountLabel, style: AppTypography.label.copyWith(color: AppColors.navy, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
            const SizedBox(height: 2),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Text(item.decisionLabel, style: AppTypography.caption.copyWith(color: _foregroundColor, fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: 0)),
              if (item.hasCheckmark) ...[const SizedBox(width: 2), Icon(Icons.check_rounded, size: 10, color: _foregroundColor)],
            ]),
          ]),
        ]),
      ),
    ));
  }
}
