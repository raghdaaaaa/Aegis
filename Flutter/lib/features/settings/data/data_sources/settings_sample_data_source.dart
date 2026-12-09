import '../models/settings_models.dart';

/// Default local configuration values for the Settings screen.
class SettingsSampleDataSource {
  const SettingsSampleDataSource._();

  static const defaults = SettingsDefaults(
    profile: AnalystProfile(
      initials: 'FA',
      roleTitle: 'Fraud Analyst',
      teamSummary: 'Review team · 41 cases today',
    ),
    otpCostText: '\$1.00',
    otpStopsPercentText: '85%',
    reviewCostText: '\$8.00',
    notifyHighRiskCases: true,
    notifyExpiredOtps: true,
    notifyDailySummary: false,
  );
}
