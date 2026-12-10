import '../../../payment_check/data/models/demo_transaction_models.dart';
import 'activity_models.dart';

ActivityTransactionItem activityItemFromTransaction(
  DemoTransaction transaction, {
  AnalystDecision? decision,
}) {
  final merchant = transaction.merchant.replaceFirst(RegExp(r'^fraud_'), '');
  final words = merchant
      .split(RegExp(r'[^A-Za-z0-9]+'))
      .where((word) => word.isNotEmpty)
      .toList();
  final initials = words.isEmpty
      ? 'TX'
      : words.take(2).map((word) => word[0].toUpperCase()).join();
  final date = transaction.dateTime;
  const months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];
  final dateGroup =
      '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  final time =
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  final mapping = _mappingForDecision(decision?.decision);

  return ActivityTransactionItem(
    id: transaction.id,
    dateGroup: dateGroup,
    initials: initials,
    merchant: merchant,
    category: transaction.category,
    timeLabel: time,
    amountLabel: '\$ ${transaction.amount.toStringAsFixed(2)}',
    action: mapping.action,
    decisionLabel: mapping.label,
    status: mapping.status,
    hasCheckmark: mapping.hasCheckmark,
  );
}

ActivityTransactionItem activityItemFromDecision(AnalystDecision decision) {
  final merchant = decision.merchant.replaceFirst(RegExp(r'^fraud_'), '');
  final words = merchant
      .split(RegExp(r'[^A-Za-z0-9]+'))
      .where((word) => word.isNotEmpty)
      .toList();
  final initials = words.isEmpty
      ? 'TX'
      : words.take(2).map((word) => word[0].toUpperCase()).join();
  final createdAt =
      DateTime.tryParse(decision.createdAt)?.toLocal() ?? DateTime.now();
  const months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];
  final dateGroup =
      '${createdAt.day.toString().padLeft(2, '0')} ${months[createdAt.month - 1]} ${createdAt.year}';
  final time =
      '${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  final mapping = _mappingForDecision(decision.decision);

  return ActivityTransactionItem(
    id: decision.transactionId,
    dateGroup: dateGroup,
    initials: initials,
    merchant: merchant,
    category: decision.category,
    timeLabel: time,
    amountLabel: '\\$ ${decision.amount.toStringAsFixed(2)}',
    action: mapping.action,
    decisionLabel: mapping.label,
    status: mapping.status,
    hasCheckmark: mapping.hasCheckmark,
  );
}

({ActivityActionFilter? action, String label, ActivityStatus status, bool hasCheckmark})
    _mappingForDecision(String? decision) {
  return switch (decision) {
    'fraud' => (
        action: ActivityActionFilter.review,
        label: 'Fraud confirmed',
        status: ActivityStatus.critical,
        hasCheckmark: false,
      ),
    'escalated' => (
        action: ActivityActionFilter.review,
        label: 'Escalated',
        status: ActivityStatus.critical,
        hasCheckmark: false,
      ),
    'otp_sent' => (
        action: ActivityActionFilter.verify,
        label: 'OTP preview',
        status: ActivityStatus.warning,
        hasCheckmark: false,
      ),
    'legit' => (
        action: ActivityActionFilter.allowed,
        label: 'Allowed',
        status: ActivityStatus.positive,
        hasCheckmark: true,
      ),
    _ => (
        action: null,
        label: 'Not checked',
        status: ActivityStatus.neutral,
        hasCheckmark: false,
      ),
  };
}
