enum TriageSignalLevel { neutral, positive, warning, critical }

enum TriageDecision { legit, fraud, otpSent, escalated }

enum VerificationStatus { waiting, verified, expired, escalated }

class ActionCostOption {
  const ActionCostOption({
    required this.label,
    required this.amountLabel,
    required this.fraction,
    required this.description,
    this.isRecommended = false,
  });

  final String label;
  final String amountLabel;
  final double fraction;
  final String description;
  final bool isRecommended;
}

class FlagReason {
  const FlagReason({
    required this.label,
    required this.level,
  });

  final String label;
  final TriageSignalLevel level;
}

class WhyMetric {
  const WhyMetric({
    required this.title,
    required this.valueLabel,
    required this.usualLabel,
    required this.normalStart,
    required this.normalEnd,
    required this.markerPosition,
    required this.level,
  });

  final String title;
  final String valueLabel;
  final String usualLabel;
  final double normalStart;
  final double normalEnd;
  final double markerPosition;
  final TriageSignalLevel level;
}

class CardPaymentBar {
  const CardPaymentBar({
    required this.fraction,
    this.isLatest = false,
  });

  final double fraction;
  final bool isLatest;
}

class RecentPayment {
  const RecentPayment({
    required this.merchant,
    required this.dateTimeCategory,
    required this.amountLabel,
    this.isHighlighted = false,
  });

  final String merchant;
  final String dateTimeCategory;
  final String amountLabel;
  final bool isHighlighted;
}

class CardHistorySummary {
  const CardHistorySummary({
    required this.cardLast4,
    required this.averageLabel,
    required this.latestBadgeLabel,
    required this.bars,
    required this.axisLabels,
    required this.paymentsIn24h,
    required this.timeSinceLast,
    required this.usualDistance,
    required this.recentPayments,
  });

  final String cardLast4;
  final String averageLabel;
  final String latestBadgeLabel;
  final List<CardPaymentBar> bars;
  final List<String> axisLabels;
  final String paymentsIn24h;
  final String timeSinceLast;
  final String usualDistance;
  final List<RecentPayment> recentPayments;
}

class OtpSessionConfig {
  const OtpSessionConfig({
    required this.flaggedTitle,
    required this.flaggedSubtitle,
    required this.codeSentSubtitle,
    required this.initialRemaining,
    required this.totalDuration,
    this.initialStatus = VerificationStatus.waiting,
  });

  final String flaggedTitle;
  final String flaggedSubtitle;
  final String codeSentSubtitle;
  final Duration initialRemaining;
  final Duration totalDuration;
  final VerificationStatus initialStatus;
}

class TriageCase {
  const TriageCase({
    required this.id,
    required this.statusLabel,
    required this.riskScore,
    required this.amountLabel,
    required this.merchant,
    required this.category,
    required this.dateTimeLabel,
    required this.shortDateTimeLabel,
    required this.cardLast4,
    required this.actionCosts,
    required this.flagReasons,
    required this.whyMetrics,
    required this.anomalyScore,
    required this.fraudPatternScore,
    required this.cardHistory,
    required this.otpConfig,
  });

  final String id;
  final String statusLabel;
  final double riskScore;
  final String amountLabel;
  final String merchant;
  final String category;
  final String dateTimeLabel;
  final String shortDateTimeLabel;
  final String cardLast4;
  final List<ActionCostOption> actionCosts;
  final List<FlagReason> flagReasons;
  final List<WhyMetric> whyMetrics;
  final double anomalyScore;
  final double fraudPatternScore;
  final CardHistorySummary cardHistory;
  final OtpSessionConfig otpConfig;

  ActionCostOption get recommendedAction => actionCosts.firstWhere(
        (option) => option.isRecommended,
        orElse: () => actionCosts.first,
      );
}

class TriageDecisionRecord {
  const TriageDecisionRecord({
    required this.index,
    required this.triageCase,
    required this.decision,
  });

  final int index;
  final TriageCase triageCase;
  final TriageDecision decision;
}

class TodayAttentionEntry {
  const TodayAttentionEntry({
    required this.triageCase,
    required this.initials,
    required this.displayMerchant,
    required this.displayDescription,
    required this.displayStatus,
    required this.level,
    this.opensVerification = false,
  });

  final TriageCase triageCase;
  final String initials;
  final String displayMerchant;
  final String displayDescription;
  final String displayStatus;
  final TriageSignalLevel level;
  final bool opensVerification;
}


class TodayDashboardSnapshot {
  const TodayDashboardSnapshot({
    required this.queueCount,
    required this.confirmedFraudValue,
    required this.reviewedCount,
    required this.otpSentCount,
    required this.attentionEntries,
  });

  final int queueCount;
  final double confirmedFraudValue;
  final int reviewedCount;
  final int otpSentCount;
  final List<TodayAttentionEntry> attentionEntries;
}
