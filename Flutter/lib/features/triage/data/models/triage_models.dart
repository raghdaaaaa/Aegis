import 'cost_policy.dart';

export 'cost_policy.dart'
    show CostAction, CostActionRow, CostBreakdown, CostPolicy;

enum TriageSignalLevel { neutral, positive, warning, critical }

enum TriageDecision { legit, fraud, otpSent, escalated }

enum VerificationStatus { waiting, verified, expired, escalated }

enum CaseDetailsTab { why, costs, cardHistory }

enum VerificationStepState { completed, activeAmber, activeRed, pending }

/// One row of the verification "Progress" card, built by the view model.
class VerificationProgressStep {
  const VerificationProgressStep({
    required this.title,
    required this.subtitle,
    required this.state,
  });

  final String title;
  final String subtitle;
  final VerificationStepState state;
}

class TriageQueuePage {
  const TriageQueuePage({
    required this.cases,
    required this.scanOffset,
    required this.hasMore,
    this.queueCount,
  });

  final List<TriageCase> cases;
  final int scanOffset;
  final bool hasMore;

  /// `queue_count` reported by the API for this queue, when available.
  final int? queueCount;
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
    this.normalStart,
    this.normalEnd,
    this.markerPosition,
    this.level = TriageSignalLevel.neutral,
  });

  final String title;
  final String valueLabel;
  final String usualLabel;

  /// Usual range for this card, as fractions of the track. Null when the
  /// backend does not return the data needed to derive it.
  final double? normalStart;
  final double? normalEnd;

  /// Where the transaction's own value sits on the track; null when the
  /// backend does not return a value for the metric.
  final double? markerPosition;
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

  /// e.g. 'LAST 16 PAYMENTS', derived from the number of bars returned.
  String get headerLabel => 'LAST ${bars.length} PAYMENTS';
}

class OtpSessionConfig {
  const OtpSessionConfig({
    required this.flaggedTitle,
    required this.flaggedSubtitle,
    required this.otpPreviewSubtitle,
    required this.initialRemaining,
    required this.totalDuration,
    this.initialStatus = VerificationStatus.waiting,
  });

  final String flaggedTitle;
  final String flaggedSubtitle;
  final String otpPreviewSubtitle;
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
    required this.costs,
    required this.flagReasons,
    required this.whyMetrics,
    required this.anomalyScore,
    required this.fraudPatternScore,
    required this.cardHistory,
    required this.otpConfig,
  });

  final String id;

  /// Recommended action from [CostPolicy]: 'Allow' / 'Verify' / 'Review'.
  final String statusLabel;
  final double riskScore;
  final String amountLabel;
  final String merchant;
  final String category;
  final String dateTimeLabel;
  final String shortDateTimeLabel;
  final String cardLast4;

  /// Cost of each action for this case (see [CostPolicy]).
  final CostBreakdown costs;
  final List<FlagReason> flagReasons;
  final List<WhyMetric> whyMetrics;
  final double anomalyScore;
  final double fraudPatternScore;
  final CardHistorySummary cardHistory;
  final OtpSessionConfig otpConfig;

  /// '76 in 100 risk', rounded from calibrated_hybrid_probability.
  String get riskBadgeLabel => '${riskScore.round()} in 100 risk';

  String get idLabel => 'ID ${id.substring(0, id.length < 8 ? id.length : 8)}';

  String get caseTitleLabel => 'Case $id';

  String get cardTitleLabel => 'Card ••$cardLast4';

  String get merchantIdLabel => '$merchant · ID $id';

  String get metaLabel =>
      '$category · $dateTimeLabel · card ••$cardLast4';

  String get shortMetaLabel => '$category · $shortDateTimeLabel';

  /// 'grocery_pos · 22 Jun 2020, 01:25'
  String get transactionMetaLabel => '$category · $dateTimeLabel';

  /// Attention-list row: category, short time and card number.
  String get attentionMetaLabel =>
      '$category · $shortDateTimeLabel · $cardLast4';

  /// Info box on the Why tab, built from the calibrated probabilities.
  String get modelSignalsLabel =>
      'Unusual for this card (anomaly model ${anomalyScore.toStringAsFixed(2)}). '
      'Known fraud pattern score is ${fraudPatternScore.toStringAsFixed(2)}.';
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
    required this.atRiskLabel,
    required this.level,
    this.opensVerification = false,
  });

  final TriageCase triageCase;
  final String initials;
  final String displayMerchant;
  final String displayDescription;
  final String atRiskLabel;
  final TriageSignalLevel level;
  final bool opensVerification;
}


class TodayDashboardSnapshot {
  const TodayDashboardSnapshot({
    required this.queueCount,
    required this.recall,
    required this.reviewedCount,
    required this.otpSentCount,
    required this.attentionEntries,
  });

  final int? queueCount;

  /// Test-set recall from GET /api/status -> evaluation.test.recall (0..1).
  final double? recall;
  final int? reviewedCount;
  final int? otpSentCount;
  final List<TodayAttentionEntry> attentionEntries;
}
