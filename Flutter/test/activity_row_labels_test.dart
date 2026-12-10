import 'package:aegis/features/activity/data/models/activity_models.dart';
import 'package:aegis/features/activity/data/models/activity_transaction_mapper.dart';
import 'package:aegis/features/activity/data/view_model/activity_view_model.dart';
import 'package:aegis/features/payment_check/data/models/demo_transaction_models.dart';
import 'package:flutter_test/flutter_test.dart';

AnalystDecision _decision({
  required String decision,
  required double riskScore,
  required double amount,
  String merchant = 'Test merchant',
  String createdAt = '2020-12-28T12:00:00+00:00',
}) {
  return AnalystDecision(
    transactionId: 'txn-1',
    decision: decision,
    isModelFraud: decision == 'fraud',
    amount: amount,
    merchant: merchant,
    category: 'shopping_net',
    riskScore: riskScore,
    createdAt: createdAt,
  );
}

void main() {
  group('Activity row labels', () {
    test('uses the CostPolicy action with one decimal below ten percent', () {
      final verify = activityItemFromDecision(
        _decision(decision: 'otp_sent', riskScore: 0.014, amount: 100),
      );
      expect(verify.decisionLabel, 'Verify · 1.4');
      expect(verify.action, ActivityActionFilter.verify);
      expect(verify.status, ActivityStatus.warning);

      final allowed = activityItemFromDecision(
        _decision(decision: 'legit', riskScore: 0.002, amount: 100),
      );
      expect(allowed.decisionLabel, 'Allowed · 0.2');
      expect(allowed.action, ActivityActionFilter.allowed);
      expect(allowed.status, ActivityStatus.positive);
    });

    test('rounds whole percents and shows confirmed fraud as Fraud ✓', () {
      final review = activityItemFromDecision(
        _decision(decision: 'escalated', riskScore: 0.76, amount: 120.5),
      );
      expect(review.decisionLabel, 'Review · 76');
      expect(review.action, ActivityActionFilter.review);
      expect(review.status, ActivityStatus.critical);

      final fraud = activityItemFromDecision(
        _decision(decision: 'fraud', riskScore: 0.99, amount: 120.5),
      );
      expect(fraud.decisionLabel, 'Fraud ✓');
      expect(fraud.status, ActivityStatus.critical);
    });

    test('strips the fraud_ prefix from the merchant and keeps HH:mm', () {
      final item = activityItemFromDecision(
        _decision(
          decision: 'fraud',
          riskScore: 0.99,
          amount: 1128.26,
          merchant: 'fraud_Hermann and Sons',
        ),
      );
      expect(item.merchant, 'Hermann and Sons');
      expect(item.initials, 'HA');
      expect(item.amountLabel, '\$ 1128.26');
      expect(item.timeLabel, matches(RegExp(r'^\d{2}:\d{2}$')));
      expect(item.dateGroup, matches(RegExp(r'^\d{2} [A-Z]{3} 2020$')));
    });
  });

  group('Activity grouping', () {
    test('shows the newest day first and the newest row first', () {
      final older = activityItemFromDecision(
        _decision(
          decision: 'legit',
          riskScore: 0.002,
          amount: 10,
          createdAt: '2020-12-27T12:00:00+00:00',
        ),
      );
      final newer = activityItemFromDecision(
        _decision(
          decision: 'legit',
          riskScore: 0.002,
          amount: 20,
          createdAt: '2020-12-28T12:00:00+00:00',
        ),
      );
      final viewModel = ActivityViewModel(items: [older, newer]);
      addTearDown(viewModel.dispose);

      final groups = viewModel.groupedItems;
      expect(groups.keys.first, newer.dateGroup);
      expect(groups.values.first.single.amountLabel, '\$ 20.00');
    });
  });
}
