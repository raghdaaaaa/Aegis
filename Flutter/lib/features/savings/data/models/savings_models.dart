import '../../../triage/data/models/triage_models.dart';

enum SavingsPeriod { week, month, halfYear }

class SavingsModelComparison {
  const SavingsModelComparison({
    required this.name,
    required this.costLabel,
    required this.barFraction,
    required this.subtitle,
    this.isAdopted = false,
  });

  final String name;
  final String costLabel;
  final double barFraction;
  final String subtitle;
  final bool isAdopted;

  factory SavingsModelComparison.fromJson(Map<String, dynamic> json) {
    return SavingsModelComparison(
      name: json['name'] as String,
      costLabel: json['costLabel'] as String,
      barFraction: (json['barFraction'] as num).toDouble(),
      subtitle: json['subtitle'] as String,
      isAdopted: json['isAdopted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'costLabel': costLabel,
      'barFraction': barFraction,
      'subtitle': subtitle,
      'isAdopted': isAdopted,
    };
  }
}

class SavingsCostBreakdownItem {
  const SavingsCostBreakdownItem({
    required this.amountLabel,
    required this.label,
    required this.weight,
    required this.level,
  });

  final String amountLabel;
  final String label;
  final int weight;
  final TriageSignalLevel level;
}

class SavingsPeriodSnapshot {
  const SavingsPeriodSnapshot({
    required this.period,
    required this.periodLabel,
    required this.savedPer100kLabel,
    required this.totalSavingsLabel,
    required this.comparisonLine,
    required this.aegisCostLabel,
    required this.comparisons,
    required this.costBreakdown,
  });

  final SavingsPeriod period;
  final String periodLabel;
  final String savedPer100kLabel;
  final String totalSavingsLabel;
  final String comparisonLine;
  final String aegisCostLabel;
  final List<SavingsModelComparison> comparisons;
  final List<SavingsCostBreakdownItem> costBreakdown;

  factory SavingsPeriodSnapshot.fromMap(SavingsPeriod period, Map<String, dynamic> json) {
    final comparisonsList = (json['comparisons'] as List<dynamic>)
        .map((item) => SavingsModelComparison.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
    final costBreakdownList = (json['costBreakdown'] as List<dynamic>)
        .map((item) => SavingsCostBreakdownItem(
              amountLabel: item['amountLabel'] as String,
              label: item['label'] as String,
              weight: (item['weight'] as int?) ?? 1,
              level: TriageSignalLevel.values.byName(item['level'] as String),
            ))
        .toList(growable: false);

    return SavingsPeriodSnapshot(
      period: period,
      periodLabel: json['periodLabel'] as String,
      savedPer100kLabel: json['savedPer100kLabel'] as String,
      totalSavingsLabel: json['totalSavingsLabel'] as String,
      comparisonLine: json['comparisonLine'] as String,
      aegisCostLabel: json['aegisCostLabel'] as String,
      comparisons: comparisonsList,
      costBreakdown: costBreakdownList,
    );
  }

  /// Create from Analytics API response (week/month period).
  factory SavingsPeriodSnapshot.fromAnalyticsApi(SavingsPeriod period, Map<String, dynamic> json) {
    final reviewed = json['reviewed_count'] as int;
    final fraud = json['fraud_confirmed_count'] as int;
    final legit = json['legit_count'] as int;
    final otp = json['otp_sent_count'] as int;
    final escalated = json['escalated_count'] as int;
    final fraudValue = (json['confirmed_fraud_value'] as num).toDouble();
    final maximum = [fraud, legit, otp, escalated, 1].reduce((a, b) => a > b ? a : b);

    return SavingsPeriodSnapshot(
      period: period,
      periodLabel: switch (period) {
        SavingsPeriod.week => 'Last 7 days',
        SavingsPeriod.month => 'Last 30 days',
        SavingsPeriod.halfYear => 'Last 6 months',
      },
      savedPer100kLabel: fraudValue.toStringAsFixed(0),
      totalSavingsLabel: fraudValue.toStringAsFixed(0),
      comparisonLine: '$reviewed analyst decisions · $fraud confirmed fraud cases',
      aegisCostLabel: 'Review outcomes',
      comparisons: [
        SavingsModelComparison(
          name: 'Confirmed fraud',
          costLabel: reviewed.toString(),
          barFraction: fraud / maximum,
          subtitle: 'Transactions marked as fraud by the analyst',
        ),
        SavingsModelComparison(
          name: 'Legitimate',
          costLabel: legit.toString(),
          barFraction: legit / maximum,
          subtitle: 'Transactions confirmed as legitimate',
        ),
        SavingsModelComparison(
          name: 'OTP preview',
          costLabel: otp.toString(),
          barFraction: otp / maximum,
          subtitle: 'Local OTP preview flow was opened',
        ),
        SavingsModelComparison(
          name: 'Escalated',
          costLabel: escalated.toString(),
          barFraction: escalated / maximum,
          subtitle: 'Cases escalated for further review',
        ),
      ],
      costBreakdown: reviewed == 0 ? [] : [
        SavingsCostBreakdownItem(
          amountLabel: fraud.toString(),
          label: 'Fraud',
          weight: fraud,
          level: TriageSignalLevel.critical,
        ),
        SavingsCostBreakdownItem(
          amountLabel: legit.toString(),
          label: 'Legitimate',
          weight: legit,
          level: TriageSignalLevel.positive,
        ),
        SavingsCostBreakdownItem(
          amountLabel: otp.toString(),
          label: 'OTP preview',
          weight: otp,
          level: TriageSignalLevel.warning,
        ),
        SavingsCostBreakdownItem(
          amountLabel: escalated.toString(),
          label: 'Escalated',
          weight: escalated,
          level: TriageSignalLevel.neutral,
        ),
      ],
    );
  }
}