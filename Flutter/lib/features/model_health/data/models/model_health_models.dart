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

class ModelEvaluationRow {
  const ModelEvaluationRow({
    required this.key,
    required this.name,
    required this.precision,
    required this.recall,
    required this.f1,
    required this.isActive,
  });

  final String key;
  final String name;
  final double precision;
  final double recall;
  final double f1;
  final bool isActive;

  factory ModelEvaluationRow.fromJson(Map<String, dynamic> json) {
    return ModelEvaluationRow(
      key: json['key'] as String,
      name: json['name'] as String,
      precision: (json['precision'] as num).toDouble(),
      recall: (json['recall'] as num).toDouble(),
      f1: (json['f1'] as num).toDouble(),
      isActive: json['active'] as bool? ?? false,
    );
  }
}

class ModelEvaluation {
  const ModelEvaluation({
    required this.selectedSystem,
    required this.threshold,
    required this.testTransactions,
    required this.testFrauds,
    required this.precision,
    required this.recall,
    required this.f1,
    required this.trueNegatives,
    required this.falsePositives,
    required this.falseNegatives,
    required this.truePositives,
    required this.cvModels,
    required this.xgboostTestPrAuc,
    required this.isolationForestTestPrAuc,
    required this.hybridTestPrAuc,
  });

  final String selectedSystem;
  final double threshold;
  final int testTransactions;
  final int testFrauds;
  final double precision;
  final double recall;
  final double f1;
  final int trueNegatives;
  final int falsePositives;
  final int falseNegatives;
  final int truePositives;
  final List<ModelEvaluationRow> cvModels;
  final double xgboostTestPrAuc;
  final double isolationForestTestPrAuc;
  final double hybridTestPrAuc;

  factory ModelEvaluation.fromJson(Map<String, dynamic> json) {
    final test = json['test'] as Map<String, dynamic>;
    final dataset = json['dataset'] as Map<String, dynamic>;
    final cv = json['cv'] as Map<String, dynamic>;
    final matrix = test['confusion_matrix'] as List<dynamic>;
    final prAuc = test['pr_auc'] as Map<String, dynamic>;
    final rows = cv['models'] as List<dynamic>;

    final firstRow = matrix[0] as List<dynamic>;
    final secondRow = matrix[1] as List<dynamic>;

    return ModelEvaluation(
      selectedSystem: json['selected_system'] as String,
      threshold: (json['threshold'] as num).toDouble(),
      testTransactions: dataset['test_transactions'] as int,
      testFrauds: dataset['test_frauds'] as int,
      precision: (test['precision'] as num).toDouble(),
      recall: (test['recall'] as num).toDouble(),
      f1: (test['f1'] as num).toDouble(),
      trueNegatives: firstRow[0] as int,
      falsePositives: firstRow[1] as int,
      falseNegatives: secondRow[0] as int,
      truePositives: secondRow[1] as int,
      cvModels: rows
          .map((row) =>
              ModelEvaluationRow.fromJson(row as Map<String, dynamic>))
          .toList(),
      xgboostTestPrAuc: (prAuc['xgboost'] as num).toDouble(),
      isolationForestTestPrAuc:
          (prAuc['isolation_forest'] as num).toDouble(),
      hybridTestPrAuc: (prAuc['hybrid'] as num).toDouble(),
    );
  }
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

  factory ModelHealthSummary.fromEvaluation(ModelEvaluation evaluation) {
    final activeName = switch (evaluation.selectedSystem) {
      'xgboost' => 'XGBoost supervised model',
      'hybrid' => 'Hybrid supervised + anomaly model',
      _ => evaluation.selectedSystem,
    };
    final activeKey = switch (evaluation.selectedSystem) {
      'xgboost' => 'xgb_best',
      'random_forest' => 'rf_best',
      'logistic_regression' => 'log_reg',
      _ => evaluation.selectedSystem,
    };

    return ModelHealthSummary(
      statusLabel: 'Evaluated',
      activeModelTitle: activeName,
      trainingWindowLabel:
          'Benchmark test set · ${_formatCount(evaluation.testTransactions)} transactions · ${_formatCount(evaluation.testFrauds)} frauds',
      thresholdLabel:
          'Threshold ${(evaluation.threshold * 100).toStringAsFixed(2)}%',
      metrics: [
        ModelHealthMetric(
          valueLabel: _percent(evaluation.precision),
          label: 'Precision',
        ),
        ModelHealthMetric(
          valueLabel: _percent(evaluation.recall),
          label: 'Recall',
        ),
        ModelHealthMetric(
          valueLabel: _percent(evaluation.f1),
          label: 'F1',
        ),
      ],
      outcomes: [
        ModelOutcomeStat(
          countLabel: _formatCount(evaluation.trueNegatives),
          label: 'True negatives',
          level: TriageSignalLevel.positive,
        ),
        ModelOutcomeStat(
          countLabel: _formatCount(evaluation.falsePositives),
          label: 'False positives',
          level: TriageSignalLevel.warning,
        ),
        ModelOutcomeStat(
          countLabel: _formatCount(evaluation.falseNegatives),
          label: 'False negatives',
          level: TriageSignalLevel.critical,
        ),
        ModelOutcomeStat(
          countLabel: _formatCount(evaluation.truePositives),
          label: 'Fraud caught',
          level: TriageSignalLevel.positive,
        ),
      ],
      comparedModels: evaluation.cvModels
          .map(
            (row) => ComparedModelRow(
              name: row.name,
              precision: _percent(row.precision),
              recall: _percent(row.recall),
              f1: _percent(row.f1),
              isActive: row.key == activeKey,
            ),
          )
          .toList(),
      calibrationNote:
          'The saved threshold is applied to the raw supervised probability. '
          'Benchmark test PR-AUC: XGBoost '
          '${evaluation.xgboostTestPrAuc.toStringAsFixed(3)}, isolation forest '
          '${evaluation.isolationForestTestPrAuc.toStringAsFixed(3)}, hybrid '
          '${evaluation.hybridTestPrAuc.toStringAsFixed(3)}. Source: saved '
          'notebook evaluation outputs.',
    );
  }

  static String _percent(double value) =>
      '${(value * 100).toStringAsFixed(1)}%';

  static String _formatCount(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[index]);
    }
    return buffer.toString();
  }
}
