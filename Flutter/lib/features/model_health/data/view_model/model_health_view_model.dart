import 'package:flutter/foundation.dart';

import '../data_sources/backend_status_data_source.dart';
import '../models/backend_status.dart';
import '../models/model_health_models.dart';

enum ModelHealthState { loading, loaded, error }

class ModelHealthViewModel extends ChangeNotifier {
  ModelHealthViewModel({BackendStatusDataSource? dataSource})
      : _dataSource = dataSource ?? BackendStatusDataSource(),
        _ownsDataSource = dataSource == null;

  final BackendStatusDataSource _dataSource;
  final bool _ownsDataSource;

  ModelHealthState _state = ModelHealthState.loading;
  BackendStatus? _status;
  ModelHealthSummary _summary = ModelHealthSummary.empty;
  String? _errorMessage;

  ModelHealthState get state => _state;
  BackendStatus? get status => _status;
  ModelHealthSummary get summary => _summary;
  String? get errorMessage => _errorMessage;
  bool get isHealthy =>
      _status?.modelStatus == 'ready' && _status?.predictionReady == true;

  Future<void> load() async {
    _state = ModelHealthState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _status = await _dataSource.getStatus();
      final evaluation = _status?.evaluation;
      _summary = evaluation == null
          ? ModelHealthSummary.empty
          : ModelHealthSummary.fromEvaluation(
              evaluation,
              statusLabel: isHealthy ? 'Healthy' : 'Unavailable',
            );
      _state = ModelHealthState.loaded;
    } catch (error) {
      _status = null;
      _summary = ModelHealthSummary.empty;
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      _state = ModelHealthState.error;
    }
    notifyListeners();
  }

  Future<void> retry() => load();

  @override
  void dispose() {
    if (_ownsDataSource) _dataSource.dispose();
    super.dispose();
  }
}
