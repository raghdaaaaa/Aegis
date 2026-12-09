class DemoTransaction {
  const DemoTransaction({
    required this.id,
    required this.merchant,
    required this.category,
    required this.amount,
    required this.dateTime,
    required this.card,
  });

  final String id;
  final String merchant;
  final String category;
  final double amount;
  final DateTime dateTime;
  final String card;

  factory DemoTransaction.fromJson(Map<String, dynamic> json) {
    return DemoTransaction(
      id: json['transaction_id'] as String,
      merchant: json['merchant'] as String,
      category: json['category'] as String,
      amount: (json['amount'] as num).toDouble(),
      dateTime: DateTime.parse(json['date_time'] as String),
      card: json['card'] as String,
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
