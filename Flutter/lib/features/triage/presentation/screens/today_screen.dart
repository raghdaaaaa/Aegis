import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_bottom_nav.dart';

import '../../../activity/presentation/screens/activity_screen.dart';
import '../../../savings/presentation/screens/savings_screen.dart';
import '../../../model_health/data/data_sources/backend_status_data_source.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../data/models/triage_models.dart';
import '../../data/data_sources/triage_queue_data_source.dart';
import '../widgets/today_widgets.dart';
import 'case_details_screen.dart';
import 'triage_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    this.dashboardDataSource,
    this.backendStatusDataSource,
    this.activityScreenBuilder,
    this.savingsScreenBuilder,
    this.profileInitials = '—',
  });

  final TriageQueueDataSource? dashboardDataSource;
  final BackendStatusDataSource? backendStatusDataSource;
  final WidgetBuilder? activityScreenBuilder;
  final WidgetBuilder? savingsScreenBuilder;
  final String profileInitials;

  static void open(
    BuildContext context, {
    TriageQueueDataSource? dashboardDataSource,
  }) {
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
        builder: (_) => TodayScreen(dashboardDataSource: dashboardDataSource),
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
  TodayDashboardSnapshot? _dashboard;
  String? _loadError;
  bool _isLoading = true;
  Route<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    _ownsDashboardDataSource = widget.dashboardDataSource == null;
    _dashboardDataSource =
        widget.dashboardDataSource ?? TriageQueueDataSource();
    unawaited(
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
    unawaited(_loadDashboard());
  }

  Future<void> _loadDashboard() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }
    try {
      final result = await _dashboardDataSource.getDashboard();
      if (mounted) setState(() => _dashboard = result);
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadError = error.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
    if (_ownsDashboardDataSource) _dashboardDataSource.dispose();
    super.dispose();
  }

  Future<void> _openTriageQueue(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TriageScreen(dataSource: _dashboardDataSource),
      ),
    );
    if (mounted) await _loadDashboard();
  }

  void _openActivity(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: widget.activityScreenBuilder ?? (_) => const ActivityScreen(),
      ),
    );
  }

  void _openSavings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: widget.savingsScreenBuilder ?? (_) => const SavingsScreen(),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          backendStatusDataSource: widget.backendStatusDataSource,
        ),
      ),
    );
  }

  Future<void> _openAttentionEntry(
    BuildContext context,
    TodayAttentionEntry entry,
  ) async {
    final decision = await Navigator.of(context).push<TriageDecision>(
      MaterialPageRoute<TriageDecision>(
        builder: (_) => CaseDetailsScreen(
          triageCase: entry.triageCase,
        ),
      ),
    );

    if (!mounted || decision == null) return;
    try {
      await _dashboardDataSource.recordDecision(entry.triageCase.id, decision);
      await _loadDashboard();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not save this decision: ${error.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    }
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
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
                          greeting: _greeting,
                          profileInitials: widget.profileInitials,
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
                          otpPreviewCount: _dashboard?.otpPreviewCount,
                        ),
                        SizedBox(height: scale * 19.76),
                        NeedsAttentionHeader(
                          scale: scale,
                          onSeeAll: () => _openTriageQueue(context),
                        ),
                        SizedBox(height: scale * 10.97),
                        if (_isLoading && _dashboard == null)
                          const Center(child: CircularProgressIndicator())
                        else if (_loadError != null && _dashboard == null)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: scale * 18),
                            child: Column(
                              children: [
                                Text(
                                  'Dashboard unavailable: $_loadError',
                                  textAlign: TextAlign.center,
                                ),
                                TextButton(
                                  onPressed: _loadDashboard,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          if (_loadError != null)
                            Padding(
                              padding: EdgeInsets.only(bottom: scale * 8),
                              child: Text(
                                'Could not refresh dashboard. Showing the last available data.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          NeedsAttentionCard(
                            scale: scale,
                            entries: _dashboard?.attentionEntries ?? const [],
                            onSelectEntry: (entry) =>
                                _openAttentionEntry(context, entry),
                          ),
                        ],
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
