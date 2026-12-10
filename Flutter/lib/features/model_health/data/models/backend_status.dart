import 'model_health_models.dart';

class BackendStatus {
  const BackendStatus({
    required this.apiStatus,
    required this.modelStatus,
    required this.datasetStatus,
    required this.predictionReady,
    required this.missingFiles,
    this.evaluationStatus = 'not_available',
    this.evaluation,
  });

  final String apiStatus;
  final String modelStatus;
  final String datasetStatus;
  final bool predictionReady;
  final List<String> missingFiles;
  final String evaluationStatus;
  final ModelEvaluation? evaluation;

  factory BackendStatus.fromJson(Map<String, dynamic> json) {
    final evaluationJson = json['evaluation'];
    return BackendStatus(
      apiStatus: json['api_status'] as String? ?? 'unknown',
      modelStatus: json['model_status'] as String? ?? 'unknown',
      datasetStatus: json['dataset_status'] as String? ?? 'unknown',
      predictionReady: json['prediction_ready'] as bool? ?? false,
      missingFiles: (json['missing_files'] as List<dynamic>? ?? const [])
          .map((file) => file.toString())
          .toList(),
      evaluationStatus: json['evaluation_status'] as String? ?? 'not_available',
      evaluation: evaluationJson is Map<String, dynamic>
          ? ModelEvaluation.fromJson(evaluationJson)
          : null,
    );
  }
}
