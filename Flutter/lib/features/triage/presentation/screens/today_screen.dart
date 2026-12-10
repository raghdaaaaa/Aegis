import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_bottom_nav.dart';

import '../../../activity/presentation/screens/activity_screen.dart';
import '../../../savings/presentation/screens/savings_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../data/models/triage_models.dart';
import '../../data/data_sources/triage_queue_data_source.dart';
import '../widgets/today_widgets.dart';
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
  final TriageQueueDataSource _dashboardDataSource = TriageQueueDataSource();
  TodayDashboardSnapshot? _dashboard;
  Route<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    unawaited(
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
    unawaited(_loadDashboard());
  }

  Future<void> _loadDashboard() async {
    try {
      final result = await _dashboardDataSource.getDashboard();
      if (mounted) setState(() => _dashboard = result);
    } catch (_) {
      if (mounted) setState(() => _dashboard = null);
    }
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
    _dashboardDataSource.dispose();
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
                        TodayHeader(
                          scale: scale,
                          onTapProfile: () => _openSettings(context),
                        ),
                        SizedBox(height: scale * 17.56),
                        QueueCard(
                          scale: scale,
                          queueCount: _dashboard?.queueCount,
                          onStartTriage: () => _openTriageQueue(context),
                        ),
                        SizedBox(height: scale * 13.17),
                        TodayStatistics(
                          scale: scale,
                          fraudValue: _dashboard == null
                              ? '—'
                              : '\$ ${_dashboard!.confirmedFraudValue.toStringAsFixed(0)}',
                          reviewedCount: _dashboard?.reviewedCount,
                          otpSentCount: _dashboard?.otpSentCount,
                        ),
                        SizedBox(height: scale * 19.76),
                        NeedsAttentionHeader(
                          scale: scale,
                          onSeeAll: () => _openTriageQueue(context),
                        ),
                        SizedBox(height: scale * 10.97),
                        NeedsAttentionCard(
                          scale: scale,
                          entries: _dashboard?.attentionEntries ?? const [],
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
