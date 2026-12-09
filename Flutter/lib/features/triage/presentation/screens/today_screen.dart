import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_bottom_nav.dart';
import 'package:aegis/core/widgets/app_card.dart';

import '../../../activity/presentation/screens/activity_screen.dart';
import '../../../savings/presentation/screens/savings_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../data/models/triage_models.dart';
import '../widgets/triage_shared_widgets.dart';
import 'case_details_screen.dart';
import 'triage_screen.dart';
import 'verification_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  static void open(BuildContext context) {
    final navigator = Navigator.of(context);
    Route<dynamic>? existingRoute;
    for (final route in _TodayScreenState._activeRoutes) {
      if (route.navigator == navigator && route.isActive) {
        existingRoute = route;
        break;
      }
    }

    if (existingRoute != null) {
      navigator.popUntil((route) => route == existingRoute);
      return;
    }

    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const TodayScreen(),
      ),
    );
  }

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  static final Set<Route<dynamic>> _activeRoutes = <Route<dynamic>>{};
  Route<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    unawaited(
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      if (_route != null) {
        _activeRoutes.remove(_route);
      }
      _route = route;
      if (route != null) {
        _activeRoutes.add(route);
      }
    }
  }

  @override
  void dispose() {
    if (_route != null) {
      _activeRoutes.remove(_route);
      _route = null;
    }
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  void _openTriageQueue(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const TriageScreen(),
      ),
    );
  }

  void _openActivity(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ActivityScreen(),
      ),
    );
  }

  void _openSavings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SavingsScreen(),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SettingsScreen(),
      ),
    );
  }

  void _openAttentionEntry(BuildContext context, TodayAttentionEntry entry) {
    if (entry.opensVerification) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VerificationScreen(triageCase: entry.triageCase),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CaseDetailsScreen(triageCase: entry.triageCase),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);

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
                      pagePadding.left,
                      scale * 20.26,
                      pagePadding.right,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _TodayHeader(
                          scale: scale,
                          onTapProfile: () => _openSettings(context),
                        ),
                        SizedBox(height: scale * 17.56),
                        _QueueCard(
                          scale: scale,
                          onStartTriage: () => _openTriageQueue(context),
                        ),
                        SizedBox(height: scale * 13.17),
                        _TodayStatistics(scale: scale),
                        SizedBox(height: scale * 19.76),
                        _NeedsAttentionHeader(
                          scale: scale,
                          onSeeAll: () => _openTriageQueue(context),
                        ),
                        SizedBox(height: scale * 10.97),
                        _NeedsAttentionCard(
                          scale: scale,
                          onSelectEntry: (entry) =>
                              _openAttentionEntry(context, entry),
                        ),
                      ],
                    ),
                  ),
                ),
                AppBottomNav(
                  selected: AppNavDestination.today,
                  onTapTriage: () => _openTriageQueue(context),
                  onTapActivity: () => _openActivity(context),
                  onTapSavings: () => _openSavings(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TodayHeader extends StatelessWidget {
  const _TodayHeader({
    required this.scale,
    required this.onTapProfile,
  });

  final double scale;
  final VoidCallback onTapProfile;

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
        _ProfileButton(
          scale: scale,
          onTap: onTapProfile,
        ),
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
  const _ProfileButton({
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
                'FA',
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

class _QueueCard extends StatelessWidget {
  const _QueueCard({
    required this.scale,
    required this.onStartTriage,
  });

  final double scale;
  final VoidCallback onStartTriage;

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
  const _NeedsAttentionHeader({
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

class _NeedsAttentionCard extends StatelessWidget {
  const _NeedsAttentionCard({
    required this.scale,
    required this.onSelectEntry,
  });

  final double scale;
  final ValueChanged<TodayAttentionEntry> onSelectEntry;

  @override
  Widget build(BuildContext context) {
    const entries = TriageSampleDataSource.attentionEntries;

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
            _AttentionRow(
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

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({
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
