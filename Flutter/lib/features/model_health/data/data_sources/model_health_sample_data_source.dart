import '../../../triage/data/models/triage_models.dart';
import '../models/model_health_models.dart';

/// Sample model health metrics matching the reference inspection panel.
class ModelHealthSampleDataSource {
  const ModelHealthSampleDataSource._();

  static const summary = ModelHealthSummary(
    statusLabel: 'Healthy',
    activeModelTitle: 'XGBoost · xgb_best',
    trainingWindowLabel:
        'Trained on Jan 2019 – Apr 2020 · calibrated on May – Jun 2020',
    thresholdLabel: 'threshold 0.984',
    metrics: [
      ModelHealthMetric(valueLabel: '0.969', label: 'Precision'),
      ModelHealthMetric(valueLabel: '0.842', label: 'Recall'),
      ModelHealthMetric(valueLabel: '0.963', label: 'PR-AUC'),
    ],
    outcomes: [
      ModelOutcomeStat(
        countLabel: '553,516',
        label: 'Legit · passed',
        level: TriageSignalLevel.positive,
      ),
      ModelOutcomeStat(
        countLabel: '58',
        label: 'Legit · flagged',
        level: TriageSignalLevel.warning,
      ),
      ModelOutcomeStat(
        countLabel: '339',
        label: 'Fraud · missed',
        level: TriageSignalLevel.critical,
      ),
      ModelOutcomeStat(
        countLabel: '1,806',
        label: 'Fraud · caught',
        level: TriageSignalLevel.positive,
      ),
    ],
    comparedModels: [
      ComparedModelRow(
        name: 'Logistic regression',
        precision: '0.867',
        recall: '0.918',
        f1: '0.892',
      ),
      ComparedModelRow(
        name: 'Random forest',
        precision: '0.982',
        recall: '0.963',
        f1: '0.973',
      ),
      ComparedModelRow(
        name: 'XGBoost',
        precision: '0.960',
        recall: '0.966',
        f1: '0.963',
        isActive: true,
      ),
    ],
    calibrationNote:
        'Calibration stable · Brier 0.00051 vs 0.00385 no-skill',
  );
}
