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
