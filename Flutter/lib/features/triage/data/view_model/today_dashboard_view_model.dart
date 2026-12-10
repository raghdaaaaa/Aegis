import 'package:flutter/foundation.dart';

import 'package:aegis/core/errors/app_exceptions.dart';

import '../models/triage_models.dart';
import '../repositories/today_dashboard_repository.dart';

enum TodayDashboardStatus {
  loading,
  success,
  empty,
  error,
}

class TodayDashboardViewModel extends ChangeNotifier {
  TodayDashboardViewModel({
    required TodayDashboardRepository repository,
  }) : _repository = repository;

  final TodayDashboardRepository _repository;

  TodayDashboardStatus _status = TodayDashboardStatus.loading;
  TodayDashboardSnapshot? _snapshot;
  String? _errorMessage;
  String? _lastActionError;
  bool _isLoading = false;
  bool _isSavingDecision = false;
  bool _disposed = false;

  TodayDashboardStatus get status => _status;
  TodayDashboardSnapshot? get snapshot => _snapshot;
  String? get errorMessage => _errorMessage;
  String? get lastActionError => _lastActionError;
  bool get isSavingDecision => _isSavingDecision;

  Future<void> load({bool showLoading = true}) async {
    if (_isLoading) return;
    _isLoading = true;
    if (showLoading) {
      _status = TodayDashboardStatus.loading;
      _errorMessage = null;
      _snapshot = null;
      _notify();
    }

    try {
      final snapshot = await _repository.loadDashboard();
      if (_disposed) return;
      _snapshot = snapshot;
      _status = _isEmpty(snapshot)
          ? TodayDashboardStatus.empty
          : TodayDashboardStatus.success;
      _errorMessage = null;
    } catch (error) {
      if (_disposed) return;
      _snapshot = null;
      _status = TodayDashboardStatus.error;
      _errorMessage = userMessageFor(error);
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> recordDecision(
    String transactionId,
    TriageDecision decision,
  ) async {
    if (_isSavingDecision) return false;
    _isSavingDecision = true;
    _lastActionError = null;
    _notify();

    try {
      await _repository.recordDecision(transactionId, decision);
      if (_disposed) return true;
      await load(showLoading: false);
      return true;
    } catch (error) {
      if (_disposed) return false;
      _lastActionError = userMessageFor(error);
      return false;
    } finally {
      _isSavingDecision = false;
      _notify();
    }
  }

  bool _isEmpty(TodayDashboardSnapshot snapshot) {
    return snapshot.queueCount == 0 &&
        snapshot.attentionEntries.isEmpty &&
        snapshot.reviewedCount == 0 &&
        snapshot.otpSentCount == 0 &&
        snapshot.confirmedFraudValue == 0;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
