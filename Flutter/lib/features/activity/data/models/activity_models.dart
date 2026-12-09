enum ActivityTab { all, review, verify, allowed }

enum ActivityActionFilter { review, verify, allowed }

enum ActivityStatus { neutral, positive, warning, critical }

class ActivityTransactionItem {
  const ActivityTransactionItem({
    required this.id,
    required this.dateGroup,
    required this.initials,
    required this.merchant,
    required this.category,
    required this.timeLabel,
    required this.amountLabel,
    required this.action,
    required this.decisionLabel,
    required this.status,
    this.hasCheckmark = false,
  });

  final String id;
  final String dateGroup;
  final String initials;
  final String merchant;
  final String category;
  final String timeLabel;
  final String amountLabel;
  final ActivityActionFilter? action;
  final String decisionLabel;
  final ActivityStatus status;
  final bool hasCheckmark;
}
