import 'package:flutter/foundation.dart';

import '../models/settings_models.dart';

/// Manages local editable decision-cost inputs and notification preferences.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    SettingsDefaults? defaults,
  }) : profile = (defaults ?? SettingsDefaults.empty).profile {
    final seed = defaults ?? SettingsDefaults.empty;
    _otpCostText = seed.otpCostText;
    _otpStopsPercentText = seed.otpStopsPercentText;
    _reviewCostText = seed.reviewCostText;
    _notifyHighRiskCases = seed.notifyHighRiskCases;
    _notifyExpiredOtps = seed.notifyExpiredOtps;
    _notifyDailySummary = seed.notifyDailySummary;
  }

  final AnalystProfile profile;

  late String _otpCostText;
  late String _otpStopsPercentText;
  late String _reviewCostText;
  late bool _notifyHighRiskCases;
  late bool _notifyExpiredOtps;
  late bool _notifyDailySummary;

  String get otpCostText => _otpCostText;
  String get otpStopsPercentText => _otpStopsPercentText;
  String get reviewCostText => _reviewCostText;
  bool get notifyHighRiskCases => _notifyHighRiskCases;
  bool get notifyExpiredOtps => _notifyExpiredOtps;
  bool get notifyDailySummary => _notifyDailySummary;

  String get verifyThresholdLabel => '—';

  String get reviewThresholdLabel => '—';

  void setOtpCostText(String value) {
    _otpCostText = value;
    notifyListeners();
  }

  void setOtpStopsPercentText(String value) {
    _otpStopsPercentText = value;
    notifyListeners();
  }

  void setReviewCostText(String value) {
    _reviewCostText = value;
    notifyListeners();
  }

  void toggleHighRiskCases(bool value) {
    if (_notifyHighRiskCases == value) return;
    _notifyHighRiskCases = value;
    notifyListeners();
  }

  void toggleExpiredOtps(bool value) {
    if (_notifyExpiredOtps == value) return;
    _notifyExpiredOtps = value;
    notifyListeners();
  }

  void toggleDailySummary(bool value) {
    if (_notifyDailySummary == value) return;
    _notifyDailySummary = value;
    notifyListeners();
  }

}
