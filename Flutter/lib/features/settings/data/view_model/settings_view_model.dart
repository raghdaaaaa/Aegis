import 'package:flutter/foundation.dart';

import '../data_sources/settings_sample_data_source.dart';
import '../models/settings_models.dart';

/// Manages local editable decision-cost inputs and notification preferences.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    SettingsDefaults? defaults,
  }) : profile = (defaults ?? SettingsSampleDataSource.defaults).profile {
    final seed = defaults ?? SettingsSampleDataSource.defaults;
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

  String get verifyThresholdLabel {
    final otpCost = _parseNumber(_otpCostText);
    final stopPercent = _parseNumber(_otpStopsPercentText);
    if (otpCost == null ||
        stopPercent == null ||
        otpCost <= 0 ||
        stopPercent <= 0 ||
        stopPercent >= 100) {
      return '\$1.18';
    }
    return '\$${(otpCost / (stopPercent / 100)).toStringAsFixed(2)}';
  }

  String get reviewThresholdLabel {
    final otpCost = _parseNumber(_otpCostText);
    final reviewCost = _parseNumber(_reviewCostText);
    final stopPercent = _parseNumber(_otpStopsPercentText);
    if (otpCost == null ||
        reviewCost == null ||
        stopPercent == null ||
        stopPercent <= 0 ||
        stopPercent >= 100 ||
        reviewCost <= otpCost) {
      return '\$46.67';
    }
    final threshold = (reviewCost - otpCost) / (1 - stopPercent / 100);
    return '\$${threshold.toStringAsFixed(2)}';
  }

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

  double? _parseNumber(String raw) {
    final cleaned =
        raw.replaceAll('\$', '').replaceAll('%', '').replaceAll(',', '').trim();
    if (cleaned.isEmpty) return null;
    final parsed = double.tryParse(cleaned);
    if (parsed == null || !parsed.isFinite) return null;
    return parsed;
  }
}
