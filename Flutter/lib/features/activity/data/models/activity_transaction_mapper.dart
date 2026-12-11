import 'package:aegis/core/utils/number_format.dart';

import '../../../payment_check/data/models/demo_transaction_models.dart';
import '../../../triage/data/models/cost_policy.dart';
import 'activity_models.dart';

/// Activity row for a transaction the analyst has not decided yet. It carries
/// no risk score, so it shows "Not checked" and belongs to no action filter.
ActivityTransactionItem activityItemFromTransaction(
  DemoTransaction transaction,
) {
  final merchant = _stripFraudPrefix(transaction.merchant);
  final date = transaction.dateTime;
  return ActivityTransactionItem(
    id: transaction.id,
    sortMoment: date,
    dateGroup: _dateGroup(date),
    initials: _initials(merchant),
    merchant: merchant,
    category: transaction.category,
    timeLabel: _time(date),
    amountLabel: '\$ ${transaction.amount.toStringAsFixed(2)}',
    action: null,
    decisionLabel: 'Not checked',
    status: ActivityStatus.neutral,
    hasCheckmark: false,
  );
}

/// Activity row for a recorded analyst decision.
///
/// The right-hand label is `<CostPolicy action> · <risk %>` computed from the
/// stored `risk_score` and `amount`, except for a confirmed fraud, which is
/// shown as "Fraud ✓" instead.
ActivityTransactionItem activityItemFromDecision(AnalystDecision decision) {
  final merchant = _stripFraudPrefix(decision.merchant);
  final createdAt = DateTime.tryParse(decision.createdAt)?.toLocal();
  final costs = CostPolicy.evaluate(
    probability: decision.riskScore,
    amount: decision.amount,
  );
  final confirmedFraud = decision.decision == 'fraud';
  final action = _filterFor(costs.recommendedAction);

  return ActivityTransactionItem(
    id: decision.transactionId,
    sortMoment: createdAt,
    dateGroup: createdAt == null ? '—' : _dateGroup(createdAt),
    initials: _initials(merchant),
    merchant: merchant,
    category: decision.category,
    timeLabel: createdAt == null ? '—' : _time(createdAt),
    amountLabel: '\$ ${decision.amount.toStringAsFixed(2)}',
    action: action,
    decisionLabel: confirmedFraud
        ? 'Fraud ✓'
        : '${_actionLabel(costs.recommendedAction)} · '
            '${_riskLabel(decision.riskScore)}',
    status: confirmedFraud ? ActivityStatus.critical : _statusFor(action),
    hasCheckmark: false,
  );
}

/// 'Review · 76', 'Verify · 1.4', 'Allowed · 0.2': one decimal below ten
/// percent, whole numbers above.
String _riskLabel(double riskScore) {
  final percent = riskScore * 100;
  return percent < 10 ? percent.toStringAsFixed(1) : percent.round().toString();
}

/// 'Review' / 'Verify' / 'Allowed' — the same words the tabs and filter chips
/// use (CostPolicy calls the cheapest action "Allow").
String _actionLabel(CostAction action) => switch (action) {
      CostAction.review => 'Review',
      CostAction.verify => 'Verify',
      CostAction.allow => 'Allowed',
    };

ActivityActionFilter? _filterFor(CostAction action) => switch (action) {
      CostAction.review => ActivityActionFilter.review,
      CostAction.verify => ActivityActionFilter.verify,
      CostAction.allow => ActivityActionFilter.allowed,
    };

ActivityStatus _statusFor(ActivityActionFilter? action) => switch (action) {
      ActivityActionFilter.review => ActivityStatus.critical,
      ActivityActionFilter.verify => ActivityStatus.warning,
      ActivityActionFilter.allowed => ActivityStatus.positive,
      null => ActivityStatus.neutral,
    };

String _stripFraudPrefix(String merchant) =>
    merchant.replaceFirst(RegExp(r'^fraud_'), '');

String _initials(String merchant) {
  final words = merchant
      .split(RegExp(r'[^A-Za-z0-9]+'))
      .where((word) => word.isNotEmpty)
      .toList();
  if (words.isEmpty) return 'TX';
  return words.take(2).map((word) => word[0].toUpperCase()).join();
}

String _dateGroup(DateTime date) {
  const months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];
  return '${date.day.toString().padLeft(2, '0')} '
      '${months[date.month - 1]} ${date.year}';
}

String _time(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:'
    '${date.minute.toString().padLeft(2, '0')}';
