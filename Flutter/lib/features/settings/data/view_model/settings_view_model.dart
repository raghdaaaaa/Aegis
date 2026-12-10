import 'package:flutter/foundation.dart';

import '../../../auth/data/services/auth_service.dart';
import '../../../triage/data/data_sources/triage_queue_data_source.dart';
import '../../../triage/data/models/cost_policy.dart';
import '../models/settings_models.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    AuthService? authService,
    TriageQueueDataSource? dashboardDataSource,
  })  : _authService = authService ?? AuthService(),
        _dashboardDataSource =
            dashboardDataSource ?? TriageQueueDataSource(),
        _ownsDashboardDataSource = dashboardDataSource == null {
    _loadProfile();
  }

  final AuthService _authService;
  final TriageQueueDataSource _dashboardDataSource;
  final bool _ownsDashboardDataSource;

  AnalystProfile _profile = const AnalystProfile(
    initials: 'FA',
    roleTitle: 'Fraud Analyst',
    teamSummary: 'Review team · — cases reviewed',
  );

  bool _highValueAlerts = true;
  bool _expiredOtpAlerts = true;
  bool _dailySummary = false;

  AnalystProfile get profile => _profile;
  bool get isSignedIn => _authService.currentUser != null;
  bool get highValueAlerts => _highValueAlerts;
  bool get expiredOtpAlerts => _expiredOtpAlerts;
  bool get dailySummary => _dailySummary;

  String get otpCostLabel => CostPolicy.money(CostPolicy.costVerify);
  String get otpStopLabel => '${(CostPolicy.otpStop * 100).round()}%';
  String get reviewCostLabel => CostPolicy.money(CostPolicy.costReview);
  String get verifyAboveLossLabel =>
      CostPolicy.money(CostPolicy.verifyAboveLoss);
  String get reviewAboveLossLabel =>
      CostPolicy.money(CostPolicy.reviewAboveLoss);

  void _loadProfile() {
    final user = _authService.currentUser;
    final name = user?.displayName?.trim() ?? '';
    final email = user?.email?.trim() ?? '';
    final display = name.isNotEmpty ? name : (email.isNotEmpty ? email : 'Fraud Analyst');
    final parts = display
        .split(RegExp(r'[^A-Za-z0-9]+'))
        .where((part) => part.isNotEmpty)
        .toList();
    final initials = parts.isEmpty
        ? 'FA'
        : parts.take(2).map((part) => part[0].toUpperCase()).join();
    _profile = AnalystProfile(
      initials: initials,
      roleTitle: display,
      teamSummary: 'Review team · — cases reviewed',
    );
    notifyListeners();
    if (user != null) _loadReviewedCount();
  }

  Future<void> _loadReviewedCount() async {
    try {
      final snapshot = await _dashboardDataSource.getDashboard()
          .timeout(const Duration(seconds: 8));
      _profile = AnalystProfile(
        initials: _profile.initials,
        roleTitle: _profile.roleTitle,
        teamSummary:
            'Review team · ${snapshot.reviewedCount?.toString() ?? '—'} cases reviewed',
      );
      notifyListeners();
    } catch (_) {
      // Keep the dash when dashboard statistics are unavailable.
    }
  }

  void setHighValueAlerts(bool value) {
    _highValueAlerts = value;
    notifyListeners();
  }

  void setExpiredOtpAlerts(bool value) {
    _expiredOtpAlerts = value;
    notifyListeners();
  }

  void setDailySummary(bool value) {
    _dailySummary = value;
    notifyListeners();
  }

  Future<String?> signOut() async {
    try {
      await _authService.signOut();
      return null;
    } catch (error) {
      if (error is AuthServiceException) return error.message;
      return 'Could not sign out. Please try again.';
    }
  }

  @override
  void dispose() {
    if (_ownsDashboardDataSource) _dashboardDataSource.dispose();
    super.dispose();
  }
}
