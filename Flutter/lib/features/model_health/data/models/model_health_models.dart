import '../../../triage/data/models/triage_models.dart';

class ModelHealthMetric {
  const ModelHealthMetric({
    required this.valueLabel,
    required this.label,
  });

  final String valueLabel;
  final String label;
}

class ModelOutcomeStat {
  const ModelOutcomeStat({
    required this.countLabel,
    required this.label,
    required this.level,
  });

  final String countLabel;
  final String label;
  final TriageSignalLevel level;
}

class ComparedModelRow {
  const ComparedModelRow({
    required this.name,
    required this.precision,
    required this.recall,
    required this.f1,
    this.isActive = false,
  });

  final String name;
  final String precision;
  final String recall;
  final String f1;
  final bool isActive;
}

class ModelHealthSummary {
  const ModelHealthSummary({
    required this.statusLabel,
    required this.activeModelTitle,
    required this.trainingWindowLabel,
    required this.thresholdLabel,
    required this.metrics,
    required this.outcomes,
    required this.comparedModels,
    required this.calibrationNote,
  });

  final String statusLabel;
  final String activeModelTitle;
  final String trainingWindowLabel;
  final String thresholdLabel;
  final List<ModelHealthMetric> metrics;
  final List<ModelOutcomeStat> outcomes;
  final List<ComparedModelRow> comparedModels;
  final String calibrationNote;
  static const empty = ModelHealthSummary(
    statusLabel: 'Not connected',
    activeModelTitle: 'Model details unavailable',
    trainingWindowLabel: '',
    thresholdLabel: '',
    metrics: [],
    outcomes: [],
    comparedModels: [],
    calibrationNote: '',
  );
}
