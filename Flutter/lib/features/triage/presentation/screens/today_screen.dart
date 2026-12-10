import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_bottom_nav.dart';

import '../../../activity/presentation/screens/activity_screen.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../../savings/presentation/screens/savings_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../data/models/triage_models.dart';
import '../../data/data_sources/triage_queue_data_source.dart';
import '../../data/repositories/today_dashboard_repository.dart';
import '../../data/view_model/today_dashboard_view_model.dart';
import '../widgets/today_widgets.dart';
import 'case_details_screen.dart';
import 'triage_screen.dart';
import 'verification_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    this.dashboardDataSource,
    this.authService,
  });

  final TriageQueueDataSource? dashboardDataSource;
  final AuthService? authService;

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
  late final TriageQueueDataSource _dashboardDataSource;
  late final bool _ownsDashboardDataSource;
  late final TodayDashboardViewModel _dashboardViewModel;
  Route<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    _ownsDashboardDataSource = widget.dashboardDataSource == null;
    _dashboardDataSource =
        widget.dashboardDataSource ?? TriageQueueDataSource();
    _dashboardViewModel = TodayDashboardViewModel(
      repository: TodayDashboardRepository(dataSource: _dashboardDataSource),
    );
    _dashboardViewModel.addListener(_onDashboardChanged);
    unawaited(
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
    unawaited(_dashboardViewModel.load());
  }

  void _onDashboardChanged() {
    if (mounted) setState(() {});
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
    _dashboardViewModel.removeListener(_onDashboardChanged);
    _dashboardViewModel.dispose();
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    if (_ownsDashboardDataSource) _dashboardDataSource.dispose();
    super.dispose();
  }

  Future<void> _openTriageQueue(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TriageScreen(dataSource: _dashboardDataSource),
      ),
    );
    if (mounted) {
      await _dashboardViewModel.load(showLoading: false);
    }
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
        builder: (_) => SettingsScreen(authService: widget.authService),
      ),
    );
  }

  Future<void> _showNotificationsUnavailable() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(
          'Notifications',
          style: AppTypography.title.copyWith(fontSize: 17),
        ),
        content: Text(
          'Notifications are not connected in this demo. No notification '
          'service or alert feed is available, so there are no alerts to show.',
          style: AppTypography.bodySmall.copyWith(color: AppColors.navy),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _openAttentionEntry(
    BuildContext context,
    TodayAttentionEntry entry,
  ) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final decision = entry.opensVerification
        ? await navigator.push<TriageDecision>(
            MaterialPageRoute<TriageDecision>(
              builder: (_) => VerificationScreen(
                triageCase: entry.triageCase,
              ),
            ),
          )
        : await navigator.push<TriageDecision>(
            MaterialPageRoute<TriageDecision>(
              builder: (_) => CaseDetailsScreen(
                triageCase: entry.triageCase,
              ),
            ),
          );

    if (!mounted || decision == null) return;
    final saved = await _dashboardViewModel.recordDecision(
      entry.triageCase.id,
      decision,
    );
    if (!mounted || saved) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _dashboardViewModel.lastActionError ??
              'Could not save this decision. Please try again.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppResponsive.scale(context, 1);
    final pagePadding = AppResponsive.pagePadding(context);
    final status = _dashboardViewModel.status;
    final dashboard = _dashboardViewModel.snapshot;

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
                          onTapNotifications: _showNotificationsUnavailable,
                        ),
                        if (status == TodayDashboardStatus.loading) ...[
                          SizedBox(height: scale * 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: const LinearProgressIndicator(
                              key: ValueKey('today-dashboard-loading'),
                              minHeight: 3,
                              color: AppColors.teal,
                              backgroundColor: AppColors.border,
                            ),
                          ),
                        ],
                        if (status == TodayDashboardStatus.error) ...[
                          SizedBox(height: scale * 12),
                          TodayDashboardErrorCard(
                            scale: scale,
                            message: _dashboardViewModel.errorMessage ??
                                'The dashboard could not be loaded.',
                            onRetry: () => unawaited(
                              _dashboardViewModel.load(),
                            ),
                          ),
                        ],
                        SizedBox(height: scale * 17.56),
                        QueueCard(
                          scale: scale,
                          queueCount: dashboard?.queueCount,
                          onStartTriage: () => _openTriageQueue(context),
                        ),
                        SizedBox(height: scale * 13.17),
                        TodayStatistics(
                          scale: scale,
                          fraudValue: dashboard == null
                              ? '—'
                              : '\$ ${dashboard.confirmedFraudValue.toStringAsFixed(0)}',
                          reviewedCount: dashboard?.reviewedCount,
                          otpSentCount: dashboard?.otpSentCount,
                        ),
                        SizedBox(height: scale * 19.76),
                        NeedsAttentionHeader(
                          scale: scale,
                          onSeeAll: () => _openTriageQueue(context),
                        ),
                        SizedBox(height: scale * 10.97),
                        NeedsAttentionCard(
                          scale: scale,
                          entries: dashboard?.attentionEntries ?? const [],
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
