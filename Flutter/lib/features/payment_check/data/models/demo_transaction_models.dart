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

  factory DemoPrediction.fromJson(Map<String, dynamic> json) {
    final transactionJson = json['transaction'] as Map<String, dynamic>;
    final predictionJson = json['prediction'] as Map<String, dynamic>;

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
    );
  }
}

class FlaggedTransactionPage {
  const FlaggedTransactionPage({
    required this.items,
    required this.scanOffset,
    required this.hasMore,
    this.candidateCount = 0,
  });

  final List<DemoPrediction> items;
  final int scanOffset;
  final bool hasMore;
  final int candidateCount;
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
