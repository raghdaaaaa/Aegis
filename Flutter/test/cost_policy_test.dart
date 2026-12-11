import 'package:aegis/features/triage/data/models/cost_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CostPolicy', () {
    test('exposes the expected loss thresholds', () {
      expect(CostPolicy.verifyAboveLoss.toStringAsFixed(2), '1.18');
      expect(CostPolicy.reviewAboveLoss.toStringAsFixed(2), '46.67');
    });

    test('picks Verify when the OTP is the cheapest action', () {
      // Hand-checked: expected loss = 0.10 * 100 = 10.00
      // allow  = 10.00
      // verify = 1.0 + (1 - 0.85) * 10.00 = 2.50
      // review = 8.00  -> argmin = verify
      final costs = CostPolicy.evaluate(probability: 0.10, amount: 100);

      expect(costs.expectedLoss, 10.0);
      expect(costs.expectedLossLabel, '\$10.00');
      expect(costs.recommendedAction, CostAction.verify);
      expect(costs.recommendedLabel, 'Verify');
      expect(
        costs.rows.map((row) => (row.label, row.priceLabel, row.isCheapest)),
        [
          ('Allow', '\$10.00', false),
          ('Verify', '\$2.50', true),
          ('Review', '\$8.00', false),
        ],
      );
      expect(
        costs.otpLineLabel,
        'Expected loss \$10.00 > \$2.50 → OTP is cheapest',
      );
    });

    test('picks Review when it beats both other actions', () {
      // Hand-checked: expected loss = 0.90 * 100 = 90.00
      // allow  = 90.00
      // verify = 1.0 + 0.15 * 90.00 = 14.50
      // review = 8.00  -> argmin = review
      final costs = CostPolicy.evaluate(probability: 0.90, amount: 100);

      expect(costs.expectedLoss, 90.0);
      expect(costs.recommendedAction, CostAction.review);
      expect(costs.recommendedLabel, 'Review');
      expect(
        costs.rows.map((row) => (row.label, row.priceLabel, row.isCheapest)),
        [
          ('Allow', '\$90.00', false),
          ('Verify', '\$14.50', false),
          ('Review', '\$8.00', true),
        ],
      );
      // The cheapest bar is the shortest one.
      expect(
        costs.rows.firstWhere((row) => row.isCheapest).fraction,
        lessThan(costs.rows.firstWhere((row) => row.label == 'Allow').fraction),
      );
    });
  });
}
