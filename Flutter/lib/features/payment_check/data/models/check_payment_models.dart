class CheckPaymentDraft {
  const CheckPaymentDraft({
    required this.amountText,
    required this.merchant,
    required this.category,
    required this.cardDisplay,
    required this.whenText,
    required this.locationText,
  });
  final String amountText;
  final String merchant;
  final String category;
  final String cardDisplay;
  final String whenText;
  final String locationText;
}

class PaymentActionCost {
  const PaymentActionCost({
    required this.label,
    required this.amountLabel,
    required this.fraction,
    required this.description,
    this.isRecommended = false,
  });
  final String label;
  final String amountLabel;
  final double fraction;
  final String description;
  final bool isRecommended;
}

class PaymentDecisionPreview {
  const PaymentDecisionPreview({
    required this.transactionAmount,
    required this.merchant,
    required this.category,
    required this.recommendedTitle,
    required this.reviewCostHighlight,
    required this.expectedLossHighlight,
    required this.knownPatternScore,
    required this.unusualCardScore,
    required this.mainReason,
    required this.riskPillLabel,
    required this.actionCosts,
  });
  final String transactionAmount;
  final String merchant;
  final String category;
  final String recommendedTitle;
  final String reviewCostHighlight;
  final String expectedLossHighlight;
  final String knownPatternScore;
  final String unusualCardScore;
  final String mainReason;
  final String riskPillLabel;
  final List<PaymentActionCost> actionCosts;
}
