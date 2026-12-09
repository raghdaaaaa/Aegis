import '../../../triage/data/data_sources/triage_sample_data_source.dart';
import '../../../triage/data/models/triage_models.dart';
import '../models/activity_models.dart';

/// Centralized temporary sample records for the Activity feed.
class ActivitySampleDataSource {
  const ActivitySampleDataSource._();

  static const List<ActivityTransactionItem> items = [
    ActivityTransactionItem(
      triageCase: TriageSampleDataSource.primaryCase,
      dateGroup: '28 DEC 2020',
      initials: 'RK',
      displayMerchant: 'Rippin, Kub and Mann',
      timeLabel: '02:14',
      actionFilter: ActivityActionFilter.review,
      decisionLabel: 'Review · 76',
      signalLevel: TriageSignalLevel.critical,
    ),
    ActivityTransactionItem(
      triageCase: TriageSampleDataSource.lindBuckridgeCase,
      dateGroup: '28 DEC 2020',
      initials: 'LB',
      displayMerchant: 'Lind-Buckridge',
      timeLabel: '01:48',
      actionFilter: ActivityActionFilter.review,
      decisionLabel: 'Review · 92',
      signalLevel: TriageSignalLevel.critical,
    ),
    ActivityTransactionItem(
      triageCase: TriageSampleDataSource.keelingCristCase,
      dateGroup: '27 DEC 2020',
      initials: 'KC',
      displayMerchant: 'Keeling-Crist',
      timeLabel: '23:31',
      actionFilter: null,
      decisionLabel: 'Fraud',
      signalLevel: TriageSignalLevel.critical,
      hasCheckmark: true,
    ),
    ActivityTransactionItem(
      triageCase: TriageSampleDataSource.verificationSampleCase,
      dateGroup: '27 DEC 2020',
      initials: 'HG',
      displayMerchant: 'Heller, Gutmann and...',
      timeLabel: '21:05',
      actionFilter: ActivityActionFilter.verify,
      decisionLabel: 'Verify · 1.4',
      signalLevel: TriageSignalLevel.warning,
      opensVerification: true,
    ),
    ActivityTransactionItem(
      triageCase: TriageSampleDataSource.kutchHermistonCase,
      dateGroup: '27 DEC 2020',
      initials: 'KH',
      displayMerchant: 'Kutch, Hermiston a...',
      timeLabel: '18:42',
      actionFilter: ActivityActionFilter.allowed,
      decisionLabel: 'Allowed · 0.2',
      signalLevel: TriageSignalLevel.positive,
    ),
    ActivityTransactionItem(
      triageCase: TriageSampleDataSource.kozeyBoehmCase,
      dateGroup: '27 DEC 2020',
      initials: 'KB',
      displayMerchant: 'Kozey-Boehm',
      timeLabel: '03:02',
      actionFilter: ActivityActionFilter.review,
      decisionLabel: 'Review · 40',
      signalLevel: TriageSignalLevel.critical,
    ),
  ];
}
