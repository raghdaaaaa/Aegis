import 'package:aegis/features/triage/data/models/triage_models.dart';

class TriageTestData {
  const TriageTestData._();

  static final primaryCase = _case(
    id: 'tx-001',
    merchant: 'Example Store',
    category: 'shopping',
    amount: 120.50,
    card: '1234',
    risk: 91,
    anomaly: 0.82,
    supervised: 0.88,
  );

  static final lindBuckridgeCase = _case(
    id: 'tx-002',
    merchant: 'City Market',
    category: 'grocery',
    amount: 25,
    card: '5678',
    risk: 8,
    anomaly: 0.12,
    supervised: 0.06,
  );

  static final fisherSchowalterCase = _case(
    id: 'tx-003',
    merchant: 'Online Retailer',
    category: 'shopping',
    amount: 312.40,
    card: '3029',
    risk: 64,
    anomaly: 0.64,
    supervised: 0.48,
    status: VerificationStatus.expired,
  );

  static final verificationSampleCase = _case(
    id: 'tx-004',
    merchant: 'Grocery Store',
    category: 'grocery',
    amount: 107.23,
    card: '5518',
    risk: 14,
    anomaly: 0.41,
    supervised: 0.14,
  );

  static final keelingCristCase = primaryCase;
  static final queue = [primaryCase, lindBuckridgeCase, fisherSchowalterCase];

  static final attentionEntries = [
    _attention(primaryCase),
    _attention(lindBuckridgeCase),
    _attention(fisherSchowalterCase, opensVerification: true),
  ];

  static TriageCase _case({
    required String id,
    required String merchant,
    required String category,
    required double amount,
    required String card,
    required double risk,
    required double anomaly,
    required double supervised,
    VerificationStatus status = VerificationStatus.waiting,
  }) {
    return TriageCase(
      id: id,
      statusLabel: status == VerificationStatus.waiting ? 'Review' : 'Verify',
      riskScore: risk,
      amountLabel: '\$ ${amount.toStringAsFixed(2)}',
      merchant: merchant,
      category: category,
      dateTimeLabel: '21 Jun 2020, 12:14',
      shortDateTimeLabel: '21 Jun, 12:14',
      cardLast4: card,
      actionCosts: const [],
      flagReasons: [
        FlagReason(
          label: 'Flagged by hybrid model',
          level: TriageSignalLevel.critical,
        ),
        FlagReason(
          label: 'Anomaly score ${anomaly.toStringAsFixed(2)}',
          level: TriageSignalLevel.warning,
        ),
      ],
      whyMetrics: [
        WhyMetric(
          title: 'Supervised model probability',
          valueLabel: '${risk.toStringAsFixed(1)}%',
          usualLabel: 'Raw supervised output · 0–100%',
          normalStart: 0,
          normalEnd: 1,
          markerPosition: risk / 100,
          level: TriageSignalLevel.critical,
        ),
      ],
      anomalyScore: anomaly,
      fraudPatternScore: supervised,
      cardHistory: CardHistorySummary(
        cardLast4: card,
        averageLabel: 'Not returned by the API',
        latestBadgeLabel: 'Current transaction',
        bars: const [],
        axisLabels: const [],
        paymentsIn24h: '—',
        timeSinceLast: '—',
        usualDistance: '—',
        recentPayments: const [],
      ),
      otpConfig: OtpSessionConfig(
        flaggedTitle: 'Flagged · ${risk.toStringAsFixed(1)} in 100 risk',
        flaggedSubtitle:
            'Supervised model probability ${risk.toStringAsFixed(1)}%',
        codeSentSubtitle: 'OTP provider is not connected',
        initialRemaining: status == VerificationStatus.expired
            ? Duration.zero
            : const Duration(minutes: 5),
        totalDuration: const Duration(minutes: 5),
        initialStatus: status,
      ),
    );
  }

  static TodayAttentionEntry _attention(
    TriageCase triageCase, {
    bool opensVerification = false,
  }) {
    final words = triageCase.merchant.split(' ');
    return TodayAttentionEntry(
      triageCase: triageCase,
      initials: words.take(2).map((word) => word[0]).join().toUpperCase(),
      displayMerchant: triageCase.merchant,
      displayDescription: '${triageCase.category} · ${triageCase.dateTimeLabel}',
      displayStatus: triageCase.statusLabel,
      level: TriageSignalLevel.critical,
      opensVerification: opensVerification,
    );
  }
}
