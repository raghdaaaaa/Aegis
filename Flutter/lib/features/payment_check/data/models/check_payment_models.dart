import '../../../triage/data/models/triage_models.dart';

class CheckPaymentDraft {
  const CheckPaymentDraft({
    required this.amountText,
    required this.merchant,
    required this.category,
    required this.cardDisplay,
    required this.whenText,
    required this.locationText,
    required this.distanceLabel,
  });

  final String amountText;
  final String merchant;
  final String category;
  final String cardDisplay;
  final String whenText;
  final String locationText;
  final String distanceLabel;
}

class PaymentDecisionPreview {
  const PaymentDecisionPreview({
    required this.triageCase,
    required this.recommendedTitle,
    required this.reviewCostHighlight,
    required this.expectedLossHighlight,
    required this.knownPatternScore,
    required this.unusualCardScore,
    required this.mainReason,
    required this.riskPillLabel,
  });

  final TriageCase triageCase;
  final String recommendedTitle;
  final String reviewCostHighlight;
  final String expectedLossHighlight;
  final String knownPatternScore;
  final String unusualCardScore;
  final String mainReason;
  final String riskPillLabel;
}
