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
    required this.barFraction,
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
  final double barFraction;
  final String? note;

  double get _costTotal => fraudLoss + otpCost + reviewCost;
  int get fraudLossFlex => _flex(fraudLoss);
  int get otpCostFlex => _flex(otpCost);
  int get reviewCostFlex => _flex(reviewCost);
  String get costLabel => _money(costPer100k);
  String get fraudLossLabel => _money(fraudLoss);
  String get otpCostLabel => _money(otpCost);
  String get reviewCostLabel => _money(reviewCost);
  String get preventionLabel {
    final rate = (preventionRate * 100).toStringAsFixed(1);
    return '$rate% stopped${note == null || note!.isEmpty ? '' : ' · $note'}';
  }

  int _flex(double value) {
    if (_costTotal <= 0 || value <= 0) return 0;
    return (value / _costTotal * 1000).round().clamp(1, 1000).toInt();
  }

  factory SavingsStrategy.fromJson(
    Map<String, dynamic> json, {
    required double baselineCost,
  }) {
    double number(String key) => (json[key] as num).toDouble();
    final cost = number('cost_per_100k');
    return SavingsStrategy(
      key: json['key'] as String,
      name: json['name'] as String,
      costPer100k: cost,
      preventionRate: number('prevention_rate'),
      fraudLoss: number('fraud_loss'),
      otpCost: number('otp_cost'),
      reviewCost: number('review_cost'),
      adopted: json['adopted'] as bool? ?? false,
      barFraction: baselineCost <= 0 ? 0 : (cost / baselineCost).clamp(0.0, 1.0).toDouble(),
      note: json['note'] as String?,
    );
  }

  static String _money(double value) => '$ ${value.toStringAsFixed(0)}';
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

  double? get savedPer100k {
    final baseline = noModel;
    final selected = adopted;
    if (baseline == null || selected == null) return null;
    return baseline.costPer100k - selected.costPer100k;
  }

  String get savedPer100kLabel =>
      savedPer100k == null ? '—' : SavingsStrategy._money(savedPer100k!);

  String get comparisonLine {
    final baseline = noModel;
    final selected = adopted;
    if (baseline == null || selected == null || baseline.costPer100k == 0) {
      return '—';
    }
    final percent = (1 - selected.costPer100k / baseline.costPer100k) * 100;
    return '${SavingsStrategy._money(baseline.costPer100k)} without a model → '
        '${SavingsStrategy._money(selected.costPer100k)} with Aegis '
        '(−${percent.toStringAsFixed(1)}%)';
  }

  String get adoptedCostHeading => adopted == null
      ? 'Where the — goes'
      : 'Where the ${SavingsStrategy._money(adopted!.costPer100k)} goes';

  SavingsStrategy? _byKey(String key) {
    for (final strategy in strategies) {
      if (strategy.key == key) return strategy;
    }
    return null;
  }

  factory SavingsPolicyComparison.fromApiJson(Map<String, dynamic> json) {
    final raw = json['strategies'];
    final rawStrategies = raw is List
        ? raw.whereType<Map<String, dynamic>>().toList(growable: false)
        : const <Map<String, dynamic>>[];
    final baseline = rawStrategies.where((item) => item['key'] == 'no_model');
    final baselineCost = baseline.isEmpty
        ? 0.0
        : (baseline.first['cost_per_100k'] as num).toDouble();
    return SavingsPolicyComparison(
      periodLabel: json['period_label'] as String? ?? '—',
      testFrauds: (json['test_frauds'] as num?)?.toInt() ?? 0,
      strategies: rawStrategies
          .map((item) => SavingsStrategy.fromJson(
                item,
                baselineCost: baselineCost,
              ))
          .toList(growable: false),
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
  String get reviewedLabel => _count(reviewed);
  String get fraudConfirmedLabel => _count(fraudConfirmed);
  String get otpsSentLabel => _count(otpsSent);
  String get escalatedLabel => _count(escalated);
  String get confirmedFraudValueLabel => confirmedFraudValue == null
      ? '—'
      : '$ ${confirmedFraudValue!.toStringAsFixed(2)}';

  factory SavingsAnalytics.fromApiJson(Map<String, dynamic> json) {
    int? count(String key) => (json[key] as num?)?.toInt();
    return SavingsAnalytics(
      reviewed: count('reviewed_count'),
      fraudConfirmed: count('fraud_confirmed_count'),
      legit: count('legit_count'),
      otpsSent: count('otp_sent_count'),
      escalated: count('escalated_count'),
      confirmedFraudValue: (json['confirmed_fraud_value'] as num?)?.toDouble(),
    );
  }

  static String _count(int? value) => value?.toString() ?? '—';
}

String _formatCurrency(double value, {int decimalPlaces = 0}) {
  final parts = value.toStringAsFixed(decimalPlaces).split('.');
  final digits = parts.first;
  final formatted = StringBuffer(r';
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      formatted.write(',');
    }
    formatted.write(digits[index]);
  }
  if (decimalPlaces > 0) {
    formatted
      ..write('.')
      ..write(parts.last);
  }
  return formatted.toString();
}
);
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      formatted.write(',');
    }
    formatted.write(digits[index]);
  }
  if (decimalPlaces > 0) {
    formatted
      ..write('.')
      ..write(parts.last);
  }
  return formatted.toString();
}
