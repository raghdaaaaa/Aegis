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
}
