import '../../../triage/data/models/triage_models.dart';

enum ActivityTab { all, review, verify, allowed }

enum ActivityActionFilter { review, verify, allowed }

class ActivityTransactionItem {
  const ActivityTransactionItem({
    required this.triageCase,
    required this.dateGroup,
    required this.initials,
    required this.displayMerchant,
    required this.timeLabel,
    required this.actionFilter,
    required this.decisionLabel,
    required this.signalLevel,
    this.hasCheckmark = false,
    this.opensVerification = false,
  });

  final TriageCase triageCase;
  final String dateGroup;
  final String initials;
  final String displayMerchant;
  final String timeLabel;
  final ActivityActionFilter? actionFilter;
  final String decisionLabel;
  final TriageSignalLevel signalLevel;
  final bool hasCheckmark;
  final bool opensVerification;
}
