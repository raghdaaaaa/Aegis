enum SavingsPeriod { week, month, halfYear }

class SavingsStrategy {
  const SavingsStrategy({
    required this.key,
    required this.name,
    required this.costPer100k,
    required this.preventionRate,
    required this.fraudLoss,
    required this.otpCost,
    required this.reviewCost,
    required this.adopted,
    this.note,
  });

  final String key;
  final String name;
  final double costPer100k;
  final double preventionRate;
  final double fraudLoss;
  final double otpCost;
  final double reviewCost;
  final bool adopted;
  final String? note;

  factory SavingsStrategy.fromJson(Map<String, dynamic> json) {
    double number(String key) => (json[key] as num).toDouble();
    return SavingsStrategy(
      key: json['key'] as String,
      name: json['name'] as String,
      costPer100k: number('cost_per_100k'),
      preventionRate: number('prevention_rate'),
      fraudLoss: number('fraud_loss'),
      otpCost: number('otp_cost'),
      reviewCost: number('review_cost'),
      adopted: json['adopted'] as bool? ?? false,
      note: json['note'] as String?,
    );
  }
}

class SavingsPolicyComparison {
  const SavingsPolicyComparison({
    required this.periodLabel,
    required this.testFrauds,
    required this.strategies,
  });

  final String periodLabel;
  final int testFrauds;
  final List<SavingsStrategy> strategies;

  SavingsStrategy? get noModel => _byKey('no_model');
  SavingsStrategy? get adopted {
    for (final strategy in strategies) {
      if (strategy.adopted) return strategy;
    }
    return null;
  }

  SavingsStrategy? _byKey(String key) {
    for (final strategy in strategies) {
      if (strategy.key == key) return strategy;
    }
    return null;
  }

  factory SavingsPolicyComparison.fromApiJson(Map<String, dynamic> json) {
    final raw = json['strategies'];
    return SavingsPolicyComparison(
      periodLabel: json['period_label'] as String? ?? '—',
      testFrauds: (json['test_frauds'] as num?)?.toInt() ?? 0,
      strategies: raw is List
          ? raw.whereType<Map<String, dynamic>>()
              .map(SavingsStrategy.fromJson).toList(growable: false)
          : const [],
    );
  }
}

class SavingsAnalytics {
  const SavingsAnalytics({
    required this.reviewed,
    required this.fraudConfirmed,
    required this.legit,
    required this.otpsSent,
    required this.escalated,
    required this.confirmedFraudValue,
  });

  final int? reviewed;
  final int? fraudConfirmed;
  final int? legit;
  final int? otpsSent;
  final int? escalated;
  final double? confirmedFraudValue;

  bool get hasDecisions => (reviewed ?? 0) > 0;

  factory SavingsAnalytics.fromApiJson(Map<String, dynamic> json) {
    int? count(String key) => (json[key] as num?)?.toInt();
    return SavingsAnalytics(
      reviewed: count('reviewed_count'),
      fraudConfirmed: count('fraud_confirmed_count'),
      legit: count('legit_count'),
      otpsSent: count('otp_sent_count'),
      escalated: count('escalated_count'),
      confirmedFraudValue:
          (json['confirmed_fraud_value'] as num?)?.toDouble(),
    );
  }
}
