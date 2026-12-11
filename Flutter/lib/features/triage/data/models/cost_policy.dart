import 'package:aegis/core/utils/number_format.dart';

/// Cost-aware decision layer.
///
/// The constants below are copied from the cost cell of
/// `ML/notebooks/ML Project.ipynb`:
///
/// ```python
/// COST_VERIFY = 1.0
/// OTP_STOP    = 0.85
/// COST_REVIEW = 8.0
/// ```
///
/// For a case with calibrated hybrid probability `p` and amount `a`:
///
/// ```python
/// expected_loss = p * a
/// allow  = expected_loss
/// verify = COST_VERIFY + (1 - OTP_STOP) * expected_loss
/// review = COST_REVIEW
/// decision = argmin(allow, verify, review)
/// ```
///
/// This class is the single source of truth for those numbers inside the
/// Flutter app; nothing else may hard-code a cost value.
library;

enum CostAction { allow, verify, review }

/// One rendered row of the "cost of each action" comparison.
class CostActionRow {
  const CostActionRow({
    required this.action,
    required this.label,
    required this.priceLabel,
    required this.fraction,
    required this.isCheapest,
  });

  final CostAction action;

  /// 'Allow' / 'Verify' / 'Review'.
  final String label;

  /// Pre-formatted price, e.g. '$8.00'.
  final String priceLabel;

  /// Bar width as a fraction of the most expensive action (0..1).
  final double fraction;

  final bool isCheapest;
}

/// The three action costs for one case, fully pre-formatted for the UI.
class CostBreakdown {
  const CostBreakdown({
    required this.expectedLoss,
    required this.expectedLossLabel,
    required this.rows,
    required this.recommendedAction,
    required this.recommendedLabel,
    required this.otpLineLabel,
  });

  final double expectedLoss;
  final String expectedLossLabel;
  final List<CostActionRow> rows;
  final CostAction recommendedAction;

  /// 'Allow' / 'Verify' / 'Review' — the argmin of the three costs.
  final String recommendedLabel;

  /// e.g. 'Expected loss $3156.07 > $474.41 → OTP is cheapest'.
  final String otpLineLabel;
}

class CostPolicy {
  const CostPolicy._();

  static const double costVerify = 1.0;
  static const double otpStop = 0.85;
  static const double costReview = 8.0;

  static double get verifyAboveLoss => costVerify / otpStop;

  static double get reviewAboveLoss =>
      (costReview - costVerify) / (1 - otpStop);

  /// Builds the cost comparison for a case with calibrated hybrid
  /// probability [probability] and transaction [amount].
  static CostBreakdown evaluate({
    required double probability,
    required double amount,
  }) {
    final p = probability.clamp(0.0, 1.0).toDouble();
    final safeAmount = amount < 0 ? 0.0 : amount;
    final expectedLoss = p * safeAmount;

    final allow = expectedLoss;
    final verify = costVerify + (1 - otpStop) * expectedLoss;
    final review = costReview;

    var recommended = CostAction.allow;
    var cheapest = allow;
    if (verify < cheapest) {
      recommended = CostAction.verify;
      cheapest = verify;
    }
    if (review < cheapest) {
      recommended = CostAction.review;
      cheapest = review;
    }

    final highest = [allow, verify, review]
        .reduce((a, b) => a > b ? a : b);
    double fractionOf(double value) =>
        highest <= 0 ? 1.0 : (value / highest).clamp(0.12, 1.0).toDouble();

    final rows = <CostActionRow>[
      CostActionRow(
        action: CostAction.allow,
        label: 'Allow',
        priceLabel: money(allow),
        fraction: fractionOf(allow),
        isCheapest: recommended == CostAction.allow,
      ),
      CostActionRow(
        action: CostAction.verify,
        label: 'Verify',
        priceLabel: money(verify),
        fraction: fractionOf(verify),
        isCheapest: recommended == CostAction.verify,
      ),
      CostActionRow(
        action: CostAction.review,
        label: 'Review',
        priceLabel: money(review),
        fraction: fractionOf(review),
        isCheapest: recommended == CostAction.review,
      ),
    ];

    final recommendedLabel = switch (recommended) {
      CostAction.allow => 'Allow',
      CostAction.verify => 'Verify',
      CostAction.review => 'Review',
    };

    final otpLineLabel = recommended == CostAction.verify
        ? 'Expected loss ${money(expectedLoss)} > ${money(verify)} → OTP is '
            'cheapest'
        : 'Expected loss ${money(expectedLoss)} · OTP ${money(verify)} → '
            '$recommendedLabel is cheapest';

    return CostBreakdown(
      expectedLoss: expectedLoss,
      expectedLossLabel: money(expectedLoss),
      rows: rows,
      recommendedAction: recommended,
      recommendedLabel: recommendedLabel,
      otpLineLabel: otpLineLabel,
    );
  }

  /// Formats a dollar amount, e.g. 8 -> '$8.00'.
  static String money(double value) => '\$${value.toStringAsFixed(2)}';
}
