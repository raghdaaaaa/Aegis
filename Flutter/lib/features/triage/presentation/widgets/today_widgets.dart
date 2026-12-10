import 'package:flutter/material.dart';
import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/widgets/app_card.dart';
import '../../data/models/triage_models.dart';
import 'triage_shared_widgets.dart';

class TodayHeader extends StatelessWidget {
  const TodayHeader({
    required this.scale,
    required this.onTapProfile,
    required this.onTapNotifications,
  });

  final double scale;
  final VoidCallback onTapProfile;
  final VoidCallback onTapNotifications;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Today',
                style: AppTypography.caption.copyWith(fontSize: 10),
              ),
              const SizedBox(height: 1),
              Text(
                'Good morning',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.sectionTitle.copyWith(
                  fontSize: 22,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: scale * 10),
        NotificationButton(
          scale: scale,
          onTap: onTapNotifications,
        ),
        SizedBox(width: scale * 10.97),
        ProfileButton(
          scale: scale,
          onTap: onTapProfile,
        ),
      ],
    );
  }
}

class NotificationButton extends StatelessWidget {
  const NotificationButton({
    required this.scale,
    required this.onTap,
  });

  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Notifications',
      child: SizedBox.square(
        dimension: scale * 38.415,
        child: Material(
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(scale * 10.97),
            side: const BorderSide(color: AppColors.border),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(scale * 10.97),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.notifications_none_rounded,
                    size: scale * 18, color: AppColors.navy),
                Positioned(
                  top: scale * 5,
                  right: scale * 5,
                  child: Container(
                    width: scale * 6,
                    height: scale * 6,
                    decoration: const BoxDecoration(
                      color: AppColors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileButton extends StatelessWidget {
  const ProfileButton({
    required this.scale,
    required this.onTap,
  });

  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Settings',
      child: SizedBox.square(
        dimension: scale * 38.415,
        child: Material(
          color: AppColors.navy,
          borderRadius: BorderRadius.circular(scale * 10.97),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(scale * 10.97),
            child: Center(
              child: Text(
                '—',
                style: AppTypography.label.copyWith(
                  color: AppColors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class QueueCard extends StatelessWidget {
  const QueueCard({
    required this.scale,
    required this.onStartTriage,
    this.queueCount,
  });

  final double scale;
  final VoidCallback onStartTriage;
  final int? queueCount;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: scale * 196.463),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(scale * 18.11),
        decoration: BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.circular(scale * AppRadii.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'YOUR QUEUE',
              style: AppTypography.label.copyWith(
                color: const Color(0xFFB8C0D0),
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 1),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  queueCount?.toString() ?? '—',
                  style: AppTypography.splashTitle.copyWith(
                    fontSize: 36,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(width: scale * 5),
                Flexible(
                  child: Text(
                    'transactions waiting for review',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: const Color(0xFFD8DDE7),
                      fontSize: 11,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              'Flagged transactions not yet reviewed by an analyst.',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: const Color(0xFFCED4E0),
                fontSize: 10,
                letterSpacing: 0,
              ),
            ),
            SizedBox(height: scale * 11),
            SizedBox(
              width: double.infinity,
              height: scale * 40,
              child: FilledButton.icon(
                onPressed: onStartTriage,
                iconAlignment: IconAlignment.end,
                icon: Icon(Icons.arrow_forward, size: scale * 15),
                label: const Text('Start triage'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.navy,
                  textStyle: AppTypography.button.copyWith(
                    fontSize: 12,
                    letterSpacing: 0,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(scale * 12.62),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TodayStatistics extends StatelessWidget {
  const TodayStatistics({
    required this.scale,
    required this.fraudValue,
    this.reviewedCount,
    this.otpSentCount,
  });

  final double scale;
  final String fraudValue;
  final int? reviewedCount;
  final int? otpSentCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatisticCard(
            scale: scale,
            value: fraudValue,
            label: 'Confirmed fraud',
            valueColor: AppColors.teal,
          ),
        ),
        SizedBox(width: scale * 8),
        Expanded(
          child: StatisticCard(
            scale: scale,
            value: reviewedCount?.toString() ?? '—',
            label: 'Reviewed',
            valueColor: AppColors.navy,
          ),
        ),
        SizedBox(width: scale * 8),
        Expanded(
          child: StatisticCard(
            scale: scale,
            value: otpSentCount?.toString() ?? '—',
            label: 'OTP previews',
            valueColor: const Color(0xFFB96B00),
          ),
        ),
      ],
    );
  }
}

class StatisticCard extends StatelessWidget {
  const StatisticCard({
    required this.scale,
    required this.value,
    required this.label,
    required this.valueColor,
  });

  final double scale;
  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: scale * 65.854),
      padding: EdgeInsets.symmetric(
        horizontal: scale * 8,
        vertical: scale * 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(scale * 13.17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: AppTypography.title.copyWith(
                fontSize: 15,
                color: valueColor,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              fontSize: 9,
              height: 1.15,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class NeedsAttentionHeader extends StatelessWidget {
  const NeedsAttentionHeader({
    required this.scale,
    required this.onSeeAll,
  });

  final double scale;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Needs attention',
            style: AppTypography.title.copyWith(
              fontSize: 15,
              letterSpacing: 0,
            ),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onSeeAll,
          child: Text(
            'See all',
            style: AppTypography.label.copyWith(
              color: AppColors.teal,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
        ),
      ],
    );
  }
}

class TodayDashboardErrorCard extends StatelessWidget {
  const TodayDashboardErrorCard({
    super.key,
    required this.scale,
    required this.message,
    required this.onRetry,
  });

  final double scale;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      key: const ValueKey('today-dashboard-error'),
      color: AppColors.amberTint,
      borderColor: AppColors.amber.withAlpha(80),
      borderRadius: AppRadii.md,
      padding: EdgeInsets.symmetric(
        horizontal: scale * 14,
        vertical: scale * 11,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: AppColors.amber,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dashboard unavailable',
                  style: AppTypography.label.copyWith(
                    color: AppColors.navy,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.navy,
                    fontSize: 10.5,
                    height: 1.3,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.teal,
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: AppTypography.label.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class NeedsAttentionCard extends StatelessWidget {
  const NeedsAttentionCard({
    required this.scale,
    required this.onSelectEntry,
    this.entries = const [],
  });

  final double scale;
  final ValueChanged<TodayAttentionEntry> onSelectEntry;
  final List<TodayAttentionEntry> entries;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: scale * 15.914,
        vertical: scale * 2,
      ),
      child: entries.isEmpty
          ? Padding(
              padding: EdgeInsets.symmetric(vertical: scale * 18),
              child: Text(
                'No attention items yet',
                textAlign: TextAlign.center,
                style: AppTypography.caption,
              ),
            )
          : Column(
              children: [
                for (var index = 0; index < entries.length; index++) ...[
                  AttentionRow(
                    entry: entries[index],
                    scale: scale,
                    onTap: () => onSelectEntry(entries[index]),
                  ),
                  if (index != entries.length - 1)
                    Divider(height: 1, color: AppColors.border),
                ],
              ],
            ),
    );
  }
}

class AttentionRow extends StatelessWidget {
  const AttentionRow({
    required this.entry,
    required this.scale,
    required this.onTap,
  });

  final TodayAttentionEntry entry;
  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = colorsForTone(toneForSignal(entry.level));
    final initialsColor = entry.level == TriageSignalLevel.critical
        ? const Color(0xFFE5574C)
        : tone.foreground;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: scale * 10.5),
      child: Row(
        children: [
          Container(
            width: scale * 39.512,
            height: scale * 39.512,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tone.background,
              borderRadius: BorderRadius.circular(scale * 10.97),
            ),
            child: Text(
              entry.initials,
              style: AppTypography.label.copyWith(
                color: initialsColor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
          ),
          SizedBox(width: scale * 12.622),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.displayMerchant,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(
                    color: AppColors.navy,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.displayDescription,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    fontSize: 9.5,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: scale * 6),
          SizedBox(
            width: scale * 76,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  entry.triageCase.amountLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppTypography.label.copyWith(
                    color: AppColors.navy,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.displayStatus,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppTypography.caption.copyWith(
                    color: tone.foreground,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
