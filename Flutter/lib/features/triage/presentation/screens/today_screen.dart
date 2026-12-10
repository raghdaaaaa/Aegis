import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:aegis/core/theme/app_colors.dart';
import 'package:aegis/core/theme/app_spacing.dart';
import 'package:aegis/core/theme/app_typography.dart';
import 'package:aegis/core/utils/responsive.dart';
import 'package:aegis/core/widgets/app_bottom_nav.dart';
import 'package:aegis/core/widgets/app_button.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../activity/presentation/screens/activity_screen.dart';
import '../../../savings/presentation/screens/savings_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../data/models/triage_models.dart';
import '../../data/view_model/today_view_model.dart';
import '../widgets/today_widgets.dart';
import 'case_details_screen.dart';
import 'triage_screen.dart';
import 'verification_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    this.viewModel,
  });

  final TodayViewModel? viewModel;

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

  late final TodayViewModel _viewModel;
  late final bool _ownsViewModel;
  Route<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? TodayViewModel();
    unawaited(
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
    unawaited(_viewModel.load());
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
    if (_ownsViewModel) _viewModel.dispose();
    super.dispose();
  }

  String get _avatarInitials {
    if (Firebase.apps.isEmpty) return '—';
    final user = FirebaseAuth.instance.currentUser;
    final source = (user?.displayName ?? user?.email ?? '').trim();
    return _viewModel.initialsLabel(source);
  }

  Future<void> _openTriageQueue(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TriageScreen(dataSource: _viewModel.triageDataSource),
      ),
    );
    if (mounted) await _viewModel.refresh();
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
    final messenger = ScaffoldMessenger.of(context);
    final decision = entry.opensVerification
        ? await Navigator.of(context).push<TriageDecision>(
            MaterialPageRoute<TriageDecision>(
              builder: (_) => VerificationScreen(
                triageCase: entry.triageCase,
              ),
            ),
          )
        : await Navigator.of(context).push<TriageDecision>(
            MaterialPageRoute<TriageDecision>(
              builder: (_) => CaseDetailsScreen(
                triageCase: entry.triageCase,
              ),
            ),
          );

    if (!mounted || decision == null) return;
    final error = await _viewModel.recordDecision(entry.triageCase.id, decision);
    if (!mounted || error == null) return;
    messenger.showSnackBar(
      SnackBar(content: Text('Could not save this decision: $error')),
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
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    pagePadding.left,
                    scale * 20.26,
                    pagePadding.right,
                    0,
                  ),
                  child: TodayHeader(
                    scale: scale,
                    dateLabel: _viewModel.dateLabel,
                    greeting: _viewModel.greetingLabel,
                    initials: _avatarInitials,
                    onTapProfile: () => _openSettings(context),
                    onTapNotifications: _showNotificationsUnavailable,
                  ),
                ),
                SizedBox(height: scale * 17.56),
                Expanded(
                  child: ListenableBuilder(
                    listenable: _viewModel,
                    builder: (context, _) => _buildBody(context, scale, pagePadding),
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

  Widget _buildBody(BuildContext context, double scale, EdgeInsets pagePadding) {
    switch (_viewModel.status) {
      case TodayStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case TodayStatus.error:
        return Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: pagePadding.left),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: scale * 40,
                  color: AppColors.muted,
                ),
                SizedBox(height: scale * 12),
                Text(
                  _viewModel.errorMessage ?? 'Something went wrong.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall,
                ),
                SizedBox(height: scale * 16),
                SizedBox(
                  width: scale * 180,
                  child: AppPrimaryButton(
                    label: 'Retry',
                    onPressed: _viewModel.load,
                  ),
                ),
              ],
            ),
          ),
        );
      case TodayStatus.loaded:
        final snapshot = _viewModel.snapshot;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            pagePadding.left,
            0,
            pagePadding.right,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              QueueCard(
                scale: scale,
                queueCountLabel: _viewModel.queueCountLabel,
                expectedLossLabel: _viewModel.expectedLossLabel,
                onStartTriage: () => _openTriageQueue(context),
              ),
              SizedBox(height: scale * 13.17),
              TodayStatistics(
                scale: scale,
                recallLabel: _viewModel.recallLabel,
                reviewedLabel: _viewModel.reviewedLabel,
                otpLabel: _viewModel.otpLabel,
              ),
              SizedBox(height: scale * 19.76),
              NeedsAttentionHeader(
                scale: scale,
                onSeeAll: () => _openTriageQueue(context),
              ),
              SizedBox(height: scale * 10.97),
              NeedsAttentionCard(
                scale: scale,
                entries: snapshot?.attentionEntries ?? const [],
                onSelectEntry: (entry) => _openAttentionEntry(context, entry),
              ),
            ],
          ),
        );
    }
  }
}
