class DemoTransaction {
  const DemoTransaction({
    required this.id,
    required this.merchant,
    required this.category,
    required this.amount,
    required this.dateTime,
    required this.card,
    this.merchantLocation = '',
  });

  final String id;
  final String merchant;
  final String category;
  final double amount;
  final DateTime dateTime;
  final String card;
  final String merchantLocation;

  factory DemoTransaction.fromJson(Map<String, dynamic> json) {
    return DemoTransaction(
      id: json['transaction_id'] as String,
      merchant: json['merchant'] as String,
      category: json['category'] as String,
      amount: (json['amount'] as num).toDouble(),
      dateTime: DateTime.parse(json['date_time'] as String),
      card: json['card'] as String,
      merchantLocation: json['merchant_location'] as String? ?? '',
    );
  }
}

class DemoPrediction {
  const DemoPrediction({
    required this.transaction,
    required this.isFraud,
    required this.selectedSystem,
    required this.rawProbability,
    required this.calibratedSupervisedProbability,
    required this.calibratedAnomalyProbability,
    required this.calibratedHybridProbability,
    required this.threshold,
    required this.transactionIndex,
    this.cardSummary,
  });

  final DemoTransaction transaction;
  final bool isFraud;
  final String selectedSystem;
  final double rawProbability;
  final double calibratedSupervisedProbability;
  final double calibratedAnomalyProbability;
  final double calibratedHybridProbability;
  final double threshold;
  final int transactionIndex;

  /// Compact per-card aggregates from the backend; null when the response
  /// does not include it (older payloads).
  final CardSummary? cardSummary;

  factory DemoPrediction.fromJson(Map<String, dynamic> json) {
    final transactionJson = json['transaction'] as Map<String, dynamic>;
    final predictionJson = json['prediction'] as Map<String, dynamic>;
    final summaryJson = json['card_summary'];

    return DemoPrediction(
      transaction: DemoTransaction.fromJson(transactionJson),
      isFraud: predictionJson['is_fraud'] as bool,
      selectedSystem: predictionJson['selected_system'] as String,
      rawProbability:
          (predictionJson['raw_supervised_probability'] as num).toDouble(),
      calibratedSupervisedProbability:
          (predictionJson['calibrated_supervised_probability'] as num)
              .toDouble(),
      calibratedAnomalyProbability:
          (predictionJson['calibrated_anomaly_probability'] as num).toDouble(),
      calibratedHybridProbability:
          (predictionJson['calibrated_hybrid_probability'] as num).toDouble(),
      threshold: (predictionJson['threshold'] as num).toDouble(),
      transactionIndex: predictionJson['transaction_index'] as int,
      cardSummary: summaryJson is Map<String, dynamic>
          ? CardSummary.fromJson(summaryJson)
          : null,
    );
  }
}

/// One payment from the card's earlier history, as stored by the backend.
class CardPayment {
  const CardPayment({
    required this.merchant,
    required this.category,
    required this.amount,
    this.dateTime,
  });

  final String merchant;
  final String category;
  final double amount;
  final DateTime? dateTime;

  factory CardPayment.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date_time'];
    return CardPayment(
      merchant: json['merchant'] as String? ?? '',
      category: json['category'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      dateTime: rawDate is String ? DateTime.tryParse(rawDate) : null,
    );
  }
}

/// `card_summary` from the backend: aggregates only, never the raw history.
/// Every numeric field is nullable — missing data stays null.
class CardSummary {
  const CardSummary({
    this.recentPayments = const [],
    this.averageAmount,
    this.amountRatio,
    this.usualAmountLow,
    this.usualAmountHigh,
    this.usualHourStart,
    this.usualHourEnd,
    this.categoryShare,
    this.usualDistanceKm,
    this.distanceKm,
    this.paymentsLast24h,
    this.hoursSinceLast,
  });

  /// Newest first, at most 16 entries.
  final List<CardPayment> recentPayments;
  final double? averageAmount;
  final double? amountRatio;
  final double? usualAmountLow;
  final double? usualAmountHigh;
  final double? usualHourStart;
  final double? usualHourEnd;
  final double? categoryShare;
  final double? usualDistanceKm;
  final double? distanceKm;
  final int? paymentsLast24h;
  final double? hoursSinceLast;

  factory CardSummary.fromJson(Map<String, dynamic> json) {
    double? asDouble(String key) => (json[key] as num?)?.toDouble();
    final rawPayments = json['recent_payments'];

    return CardSummary(
      recentPayments: rawPayments is List
          ? rawPayments
              .whereType<Map<String, dynamic>>()
              .map(CardPayment.fromJson)
              .toList(growable: false)
          : const [],
      averageAmount: asDouble('average_amount'),
      amountRatio: asDouble('amount_ratio'),
      usualAmountLow: asDouble('usual_amount_low'),
      usualAmountHigh: asDouble('usual_amount_high'),
      usualHourStart: asDouble('usual_hour_start'),
      usualHourEnd: asDouble('usual_hour_end'),
      categoryShare: asDouble('category_share'),
      usualDistanceKm: asDouble('usual_distance_km'),
      distanceKm: asDouble('distance_km'),
      paymentsLast24h: json['payments_last_24h'] as int?,
      hoursSinceLast: asDouble('hours_since_last'),
    );
  }
}

class FlaggedTransactionPage {
  const FlaggedTransactionPage({
    required this.items,
    required this.scanOffset,
    required this.hasMore,
    this.candidateCount = 0,
    this.queueCount,
  });

  final List<DemoPrediction> items;
  final int scanOffset;
  final bool hasMore;
  final int candidateCount;

  /// `count` from the queue response — the same value the dashboard exposes
  /// as `queue_count`. Null when the response omits it.
  final int? queueCount;
}

class AnalystDecision {
  const AnalystDecision({
    required this.transactionId,
    required this.decision,
    required this.isModelFraud,
    required this.amount,
    required this.merchant,
    required this.category,
    required this.riskScore,
    required this.createdAt,
    this.analystId,
  });

  final String transactionId;
  final String decision;
  final bool isModelFraud;
  final double amount;
  final String merchant;
  final String category;
  final double riskScore;
  final String? analystId;
  final String createdAt;

  String get label => analystDecisionLabel(decision);

  factory AnalystDecision.fromJson(Map<String, dynamic> json) {
    return AnalystDecision(
      transactionId: json['transaction_id'] as String,
      decision: json['decision'] as String,
      isModelFraud: json['is_model_fraud'] as bool? ?? false,
      amount: (json['amount'] as num).toDouble(),
      merchant: json['merchant'] as String,
      category: json['category'] as String,
      riskScore: (json['risk_score'] as num?)?.toDouble() ?? 0,
      analystId: json['analyst_id'] as String?,
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}

String analystDecisionLabel(String decision) => switch (decision) {
      'fraud' => 'Fraud confirmed',
      'legit' => 'Legit',
      'otp_sent' => 'OTP preview',
      'escalated' => 'Escalated',
      _ => decision,
    };
