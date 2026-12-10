import 'package:aegis/features/triage/data/models/triage_models.dart';

class TriageTestData {
  const TriageTestData._();

  static final primaryCase = _apiCase(
    id: '108301',
    merchant: 'Rippin, Kub and Mann',
    category: 'Misc online',
    amount: 4152.73,
    dateTimeLabel: '28 Dec 2020, 02:14',
    shortDateTimeLabel: '28 Dec, 02:14',
    cardLast4: '4410',
    riskScore: 76,
    anomalyScore: 0.93,
  );

  static final lindBuckridgeCase = _apiCase(
    id: '108302',
    merchant: 'Lind-Buckridge',
    category: 'Entertainment',
    amount: 2761.28,
    dateTimeLabel: '28 Dec 2020, 01:48',
    shortDateTimeLabel: '28 Dec, 01:48',
    cardLast4: '8192',
    riskScore: 92,
    anomalyScore: 0.89,
  );

  static final fisherSchowalterCase = _apiCase(
    id: '108303',
    merchant: 'Fisher-Schowalter',
    category: 'Shopping online',
    amount: 312.40,
    dateTimeLabel: '28 Dec 2020, 01:56',
    shortDateTimeLabel: '28 Dec, 01:56',
    cardLast4: '3029',
    riskScore: 48,
    anomalyScore: 0.64,
    initialStatus: VerificationStatus.expired,
  );

  static final verificationSampleCase = _apiCase(
    id: '108304',
    merchant: 'Heller, Gutmann and Zieme',
    category: 'Grocery',
    amount: 107.23,
    dateTimeLabel: '27 Dec 2020, 21:05',
    shortDateTimeLabel: '27 Dec, 21:05',
    cardLast4: '5518',
    riskScore: 1.4,
    anomalyScore: 0.41,
  );

  static final keelingCristCase = _apiCase(
    id: '274178',
    merchant: 'Keeling-Crist',
    category: 'Misc POS',
    amount: 1320.92,
    dateTimeLabel: '27 Dec 2020, 23:31',
    shortDateTimeLabel: '27 Dec, 23:31',
    cardLast4: '6104',
    riskScore: 95,
    anomalyScore: 0.91,
  );

  static final List<TriageCase> queue = [
    primaryCase,
    lindBuckridgeCase,
    fisherSchowalterCase,
  ];

  static final List<TodayAttentionEntry> attentionEntries = [
    TodayAttentionEntry(
      triageCase: primaryCase,
      initials: 'RK',
      displayMerchant: 'Rippin, Kub and Ma...',
      displayDescription: 'Misc online · 28 Dec, 02:14',
      displayStatus: 'Review',
      level: TriageSignalLevel.critical,
    ),
    TodayAttentionEntry(
      triageCase: lindBuckridgeCase,
      initials: 'LB',
      displayMerchant: 'Lind-Buckridge',
      displayDescription: 'Entertainment · 28 Dec, 01:48',
      displayStatus: 'Review',
      level: TriageSignalLevel.critical,
    ),
    TodayAttentionEntry(
      triageCase: fisherSchowalterCase,
      initials: 'FS',
      displayMerchant: 'Fisher-Schowalter',
      displayDescription: 'Shopping online · 28 Dec, 01:56',
      displayStatus: 'Review',
      level: TriageSignalLevel.warning,
    ),
  ];
}

TriageCase _apiCase({
  required String id,
  required String merchant,
  required String category,
  required double amount,
  required String dateTimeLabel,
  required String shortDateTimeLabel,
  required String cardLast4,
  required double riskScore,
  required double anomalyScore,
  VerificationStatus initialStatus = VerificationStatus.waiting,
}) {
  final probability = riskScore / 100;

  return TriageCase(
    id: id,
    statusLabel: 'Review',
    riskScore: riskScore,
    amountLabel: '\$ ${amount.toStringAsFixed(2)}',
    merchant: merchant,
    category: category,
    dateTimeLabel: dateTimeLabel,
    shortDateTimeLabel: shortDateTimeLabel,
    cardLast4: cardLast4,
    actionCosts: const [],
    flagReasons: [
      const FlagReason(
        label: 'Flagged by hybrid model',
        level: TriageSignalLevel.critical,
      ),
      FlagReason(
        label: 'Anomaly score ${anomalyScore.toStringAsFixed(2)}',
        level: TriageSignalLevel.warning,
      ),
    ],
    whyMetrics: [
      WhyMetric(
        title: 'Supervised model probability',
        valueLabel: '${riskScore.toStringAsFixed(1)}%',
        usualLabel: 'Raw supervised output · 0–100%',
        normalStart: 0,
        normalEnd: 1,
        markerPosition: probability.clamp(0, 1).toDouble(),
        level: TriageSignalLevel.critical,
      ),
    ],
    anomalyScore: anomalyScore,
    fraudPatternScore: probability,
    cardHistory: CardHistorySummary(
      cardLast4: cardLast4,
      averageLabel: 'Not returned by the API',
      latestBadgeLabel: 'Not returned by the API',
      bars: const [],
      axisLabels: const [],
      paymentsIn24h: '—',
      timeSinceLast: '—',
      usualDistance: '—',
      recentPayments: const [],
    ),
    otpConfig: OtpSessionConfig(
      flaggedTitle: 'Flagged · ${riskScore.round()} in 100 risk',
      flaggedSubtitle:
          'Supervised model probability ${riskScore.toStringAsFixed(1)}%',
      codeSentSubtitle: 'OTP provider is not connected',
      initialRemaining: initialStatus == VerificationStatus.expired
          ? Duration.zero
          : const Duration(minutes: 4, seconds: 12),
      totalDuration: const Duration(minutes: 5),
      initialStatus: initialStatus,
    ),
  );
}
