import 'package:aegis/core/utils/number_format.dart';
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

  static final secondCase = _case(
    id: 'tx-002',
    merchant: 'City Market',
    category: 'grocery',
    amount: 25,
    card: '5678',
    risk: 8,
    anomaly: 0.12,
    supervised: 0.06,
  );

  static final expiredOtpCase = _case(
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

  static final verificationCase = _case(
    id: 'tx-004',
    merchant: 'Grocery Store',
    category: 'grocery',
    amount: 107.23,
    card: '5518',
    risk: 14,
    anomaly: 0.41,
    supervised: 0.14,
  );

  static final queue = [primaryCase, secondCase, expiredOtpCase];

  static final attentionEntries = [
    _attention(primaryCase),
    _attention(secondCase),
    _attention(expiredOtpCase, opensVerification: true),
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
      statusLabel: _costs(risk, amount).recommendedLabel,
      riskScore: risk,
      amountLabel: formatMoney(amount),
      merchant: merchant,
      category: category,
      dateTimeLabel: '21 Jun 2020, 12:14',
      shortDateTimeLabel: '21 Jun, 12:14',
      cardLast4: card,
      costs: _costs(risk, amount),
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
      // Mirrors the API mapper: four Why rows, dashes where the queue
      // response carries no card history or merchant location.
      whyMetrics: [
        const WhyMetric(
          title: 'Amount vs card average',
          valueLabel: '—',
          usualLabel: 'Usual for this card: —',
        ),
        WhyMetric(
          title: 'Time of day',
          valueLabel: '12:14',
          usualLabel: 'Usual for this card: —',
          markerPosition: (12 * 60 + 14) / (24 * 60),
        ),
        const WhyMetric(
          title: 'Distance to merchant',
          valueLabel: '—',
          usualLabel: 'Usual for this card: —',
        ),
        const WhyMetric(
          title: 'Category share',
          valueLabel: '—',
          usualLabel: 'Usual for this card: —',
        ),
      ],
      anomalyScore: anomaly,
      fraudPatternScore: supervised,
      cardHistory: CardHistorySummary(
        cardLast4: card,
        averageLabel: '—',
        latestBadgeLabel: 'Current transaction',
        bars: const [],
        axisLabels: const [],
        paymentsIn24h: '—',
        timeSinceLast: '—',
        usualDistance: '—',
        recentPayments: const [],
      ),
      otpConfig: OtpSessionConfig(
        flaggedTitle: 'Flagged · ${risk.round()} in 100 risk',
        flaggedSubtitle:
            'Hybrid risk ${risk.round()}% · recommended ${_costs(risk, amount).recommendedLabel}',
        otpPreviewSubtitle: 'No SMS is sent; OTP provider is not connected',
        initialRemaining: status == VerificationStatus.expired
            ? Duration.zero
            : const Duration(minutes: 5),
        totalDuration: const Duration(minutes: 5),
        initialStatus: status,
      ),
    );
  }

  static CostBreakdown _costs(double risk, double amount) =>
      CostPolicy.evaluate(probability: risk / 100, amount: amount);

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
      atRiskLabel: triageCase.amountLabel,
      level: TriageSignalLevel.critical,
      opensVerification: opensVerification,
    );
  }
}
