import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_card.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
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
    final scale = AppResponsive.scale(context, 1);
    final horizontalPadding = AppResponsive.pagePadding(context).horizontal;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      scale * 20.26,
                      horizontalPadding,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _TodayHeader(scale: scale),
                        SizedBox(height: scale * 17.56),
                        _QueueCard(scale: scale),
                        SizedBox(height: scale * 13.17),
                        _TodayStatistics(scale: scale),
                        SizedBox(height: scale * 19.76),
                        _NeedsAttentionHeader(scale: scale),
                        SizedBox(height: scale * 10.97),
                        _NeedsAttentionCard(scale: scale),
                      ],
                    ),
                  ),
                ),
                _TodayBottomNavigation(scale: scale),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TodayHeader extends StatelessWidget {
  const _TodayHeader({required this.scale});

  final double scale;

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
                'Monday, 28 Dec 2020',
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
        _NotificationButton(scale: scale),
        SizedBox(width: scale * 10.97),
        _ProfileButton(scale: scale),
      ],
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: scale * 38.415,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(scale * 10.97),
          side: const BorderSide(color: AppColors.border),
        ),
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
    );
  }
}

class _ProfileButton extends StatelessWidget {
  const _ProfileButton({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: scale * 38.415,
      height: scale * 38.415,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(scale * 10.97),
      ),
      child: Text(
        'FA',
        style: AppTypography.label.copyWith(
          color: AppColors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

class _QueueCard extends StatelessWidget {
  const _QueueCard({required this.scale});

  final double scale;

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
                  '1,978',
                  style: AppTypography.splashTitle.copyWith(
                    fontSize: 36,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(width: scale * 5),
                Flexible(
                  child: Text(
                    'cases to review',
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
              'Highest first: \$3,173 expected loss on one card',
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
                onPressed: () {},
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

class _TodayStatistics extends StatelessWidget {
  const _TodayStatistics({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatisticCard(
            scale: scale,
            value: '93.2%',
            label: 'Fraud prevented',
            valueColor: AppColors.teal,
          ),
        ),
        SizedBox(width: scale * 8),
        Expanded(
          child: _StatisticCard(
            scale: scale,
            value: '\$4,234',
            label: 'Cost / 100k txns',
            valueColor: AppColors.navy,
          ),
        ),
        SizedBox(width: scale * 8),
        Expanded(
          child: _StatisticCard(
            scale: scale,
            value: '2,241',
            label: 'OTPs sent',
            valueColor: const Color(0xFFB96B00),
          ),
        ),
      ],
    );
  }
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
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

class _NeedsAttentionHeader extends StatelessWidget {
  const _NeedsAttentionHeader({required this.scale});

  final double scale;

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
        Text(
          'See all',
          style: AppTypography.label.copyWith(
            color: AppColors.teal,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

class _NeedsAttentionCard extends StatelessWidget {
  const _NeedsAttentionCard({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    const transactions = [
      _AttentionTransaction(
        initials: 'RK',
        initialsColor: Color(0xFFE5574C),
        avatarColor: Color(0xFFFFE2DF),
        merchant: 'Rippin, Kub and Ma...',
        description: 'Misc online · 02:14 · 76 in 1...',
        amount: '\$4,152.73',
        status: '\$3,173 at risk',
        statusColor: AppColors.red,
      ),
      _AttentionTransaction(
        initials: 'LB',
        initialsColor: Color(0xFFE5574C),
        avatarColor: Color(0xFFFFE2DF),
        merchant: 'Lind-Buckridge',
        description: 'Entertainment · 01:48 · 92 i...',
        amount: '\$2,761.28',
        status: '\$2,537 at risk',
        statusColor: AppColors.red,
      ),
      _AttentionTransaction(
        initials: 'FS',
        initialsColor: Color(0xFFB96B00),
        avatarColor: Color(0xFFFFF0D8),
        merchant: 'Fisher-Schowalter',
        description: 'OTP expired · 18 min ago',
        amount: '\$312.40',
        status: 'Escalate?',
        statusColor: Color(0xFFB96B00),
      ),
    ];

    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: scale * 15.914,
        vertical: scale * 2,
      ),
      child: Column(
        children: [
          for (var index = 0; index < transactions.length; index++) ...[
            _AttentionRow(transaction: transactions[index], scale: scale),
            if (index != transactions.length - 1)
              Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}

class _AttentionTransaction {
  const _AttentionTransaction({
    required this.initials,
    required this.initialsColor,
    required this.avatarColor,
    required this.merchant,
    required this.description,
    required this.amount,
    required this.status,
    required this.statusColor,
  });

  final String initials;
  final Color initialsColor;
  final Color avatarColor;
  final String merchant;
  final String description;
  final String amount;
  final String status;
  final Color statusColor;
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({required this.transaction, required this.scale});

  final _AttentionTransaction transaction;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: scale * 10.5),
      child: Row(
        children: [
          Container(
            width: scale * 39.512,
            height: scale * 39.512,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: transaction.avatarColor,
              borderRadius: BorderRadius.circular(scale * 10.97),
            ),
            child: Text(
              transaction.initials,
              style: AppTypography.label.copyWith(
                color: transaction.initialsColor,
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
                  transaction.merchant,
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
                  transaction.description,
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
                  transaction.amount,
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
                  transaction.status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppTypography.caption.copyWith(
                    color: transaction.statusColor,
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
    );
  }
}

class _TodayBottomNavigation extends StatelessWidget {
  const _TodayBottomNavigation({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    const items = [
      (label: 'Today', icon: Icons.home_outlined, selected: true),
      (label: 'Triage', icon: Icons.inbox_outlined, selected: false),
      (label: 'Activity', icon: Icons.list_alt_outlined, selected: false),
      (label: 'Savings', icon: Icons.bar_chart_outlined, selected: false),
    ];

    return Container(
      height: scale * 68.049,
      decoration: BoxDecoration(
        color: AppColors.cream,
        border: Border(top: BorderSide(color: AppColors.border.withAlpha(150))),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: InkWell(
                onTap: () {},
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: scale * (item.selected ? 43.903 : 38.415),
                      height: scale * 25.244,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: item.selected
                            ? const Color(0xFFD9F0ED)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Icon(
                        item.icon,
                        size: scale * 17,
                        color: item.selected ? AppColors.teal : AppColors.muted,
                      ),
                    ),
                    SizedBox(height: scale * 3),
                    Text(
                      item.label,
                      maxLines: 1,
                      style: AppTypography.caption.copyWith(
                        color: item.selected ? AppColors.navy : AppColors.muted,
                        fontSize: 9,
                        fontWeight:
                            item.selected ? FontWeight.w700 : FontWeight.w400,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
