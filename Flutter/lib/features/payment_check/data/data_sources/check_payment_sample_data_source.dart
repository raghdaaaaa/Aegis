import '../models/check_payment_models.dart';

/// Sample defaults and selectable categories for the Check a Payment form.
class CheckPaymentSampleDataSource {
  const CheckPaymentSampleDataSource._();

  static const initialDraft = CheckPaymentDraft(
    amountText: '\$5,920.50',
    merchant: 'Kozey-Boehm',
    category: 'Shopping online',
    cardDisplay: '•••7714',
    whenText: '26 Dec 2020, 03:02',
    locationText: '41.68, -73.12',
    distanceLabel: '118 km',
  );

  static const List<String> categories = [
    'Shopping online',
    'Misc online',
    'Misc POS',
    'Grocery',
    'Entertainment',
    'Gas & transport',
    'Home',
    'Food & dining',
  ];
}
