class AnalystProfile {
  const AnalystProfile({
    required this.initials,
    required this.roleTitle,
    required this.teamSummary,
  });

  final String initials;
  final String roleTitle;
  final String teamSummary;
}

class SettingsDefaults {
  const SettingsDefaults({
    required this.profile,
    required this.otpCostText,
    required this.otpStopsPercentText,
    required this.reviewCostText,
    required this.notifyHighRiskCases,
    required this.notifyExpiredOtps,
    required this.notifyDailySummary,
  });

  final AnalystProfile profile;
  final String otpCostText;
  final String otpStopsPercentText;
  final String reviewCostText;
  final bool notifyHighRiskCases;
  final bool notifyExpiredOtps;
  final bool notifyDailySummary;
  static const empty = SettingsDefaults(
    profile: AnalystProfile(initials: '', roleTitle: '', teamSummary: ''),
    otpCostText: '',
    otpStopsPercentText: '',
    reviewCostText: '',
    notifyHighRiskCases: false,
    notifyExpiredOtps: false,
    notifyDailySummary: false,
  );
}
