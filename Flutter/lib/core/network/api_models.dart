import '../errors/app_exceptions.dart';

class CardNumber {
  const CardNumber.int(int value)
      : _integerValue = value,
        _stringValue = null;

  const CardNumber.string(String value)
      : _integerValue = null,
        _stringValue = value;

  final int? _integerValue;
  final String? _stringValue;

  int? get integerValue => _integerValue;
  String? get stringValue => _stringValue;
  Object get value {
    if (_integerValue != null) return _integerValue;
    return _stringValue as String;
  }
}

class TransactionPayload {
  const TransactionPayload({
    required this.transactionDateTime,
    required this.cardNumber,
    required this.category,
    required this.amount,
    required this.latitude,
    required this.longitude,
    required this.merchantLatitude,
    required this.merchantLongitude,
    required this.cityPopulation,
    required this.dateOfBirth,
  });

  final String transactionDateTime;
  final CardNumber cardNumber;
  final String category;
  final double amount;
  final double latitude;
  final double longitude;
  final double merchantLatitude;
  final double merchantLongitude;
  final double cityPopulation;
  final String dateOfBirth;

  Map<String, dynamic> toJson() => {
        'trans_date_trans_time': transactionDateTime,
        'cc_num': cardNumber.value,
        'category': category,
        'amt': amount,
        'lat': latitude,
        'long': longitude,
        'merch_lat': merchantLatitude,
        'merch_long': merchantLongitude,
        'city_pop': cityPopulation,
        'dob': dateOfBirth,
      };
}

class PredictionRequestPayload {
  const PredictionRequestPayload({
    required this.transaction,
    required this.cardHistory,
  });

  final TransactionPayload transaction;
  final List<TransactionPayload> cardHistory;

  Map<String, dynamic> toJson() => {
        'transaction': transaction.toJson(),
        'card_history': cardHistory.map((item) => item.toJson()).toList(),
      };
}

class PredictionResponse {
  const PredictionResponse({
    required this.selectedSystem,
    required this.rawSupervisedProbability,
    required this.calibratedSupervisedProbability,
    required this.calibratedAnomalyProbability,
    required this.calibratedHybridProbability,
    required this.threshold,
    required this.isFraud,
    required this.transactionIndex,
  });

  factory PredictionResponse.fromJson(Map<String, dynamic> json) {
    final selectedSystem = json['selected_system'];
    if (selectedSystem is! String) {
      throw const ResponseFormatException(
        'Missing or invalid selected_system',
      );
    }

    final rawSupervisedProbability =
        _requiredNum(json, 'raw_supervised_probability');
    final calibratedSupervisedProbability =
        _requiredNum(json, 'calibrated_supervised_probability');
    final calibratedAnomalyProbability =
        _requiredNum(json, 'calibrated_anomaly_probability');
    final calibratedHybridProbability =
        _requiredNum(json, 'calibrated_hybrid_probability');
    final threshold = _requiredNum(json, 'threshold');

    final isFraud = json['is_fraud'];
    if (isFraud is! bool) {
      throw const ResponseFormatException('Missing or invalid is_fraud');
    }

    final transactionIndex = json['transaction_index'];
    if (transactionIndex is! int) {
      throw const ResponseFormatException(
        'Missing or invalid transaction_index',
      );
    }

    return PredictionResponse(
      selectedSystem: selectedSystem,
      rawSupervisedProbability: rawSupervisedProbability,
      calibratedSupervisedProbability: calibratedSupervisedProbability,
      calibratedAnomalyProbability: calibratedAnomalyProbability,
      calibratedHybridProbability: calibratedHybridProbability,
      threshold: threshold,
      isFraud: isFraud,
      transactionIndex: transactionIndex,
    );
  }

  final String selectedSystem;
  final double rawSupervisedProbability;
  final double calibratedSupervisedProbability;
  final double calibratedAnomalyProbability;
  final double calibratedHybridProbability;
  final double threshold;
  final bool isFraud;
  final int transactionIndex;

  static double _requiredNum(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! num) {
      throw ResponseFormatException('Missing or invalid $key');
    }
    return value.toDouble();
  }
}
