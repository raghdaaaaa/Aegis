import '../data_sources/triage_queue_data_source.dart';
import '../models/triage_models.dart';

class TodayDashboardRepository {
  TodayDashboardRepository({required TriageQueueDataSource dataSource})
      : _dataSource = dataSource;

  final TriageQueueDataSource _dataSource;

  Future<TodayDashboardSnapshot> loadDashboard() {
    return _dataSource.getDashboard();
  }

  Future<void> recordDecision(
    String transactionId,
    TriageDecision decision,
  ) {
    return _dataSource.recordDecision(transactionId, decision);
  }
}
