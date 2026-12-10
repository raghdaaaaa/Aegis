import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:aegis/features/payment_check/data/models/demo_transaction_models.dart';
import 'package:aegis/features/payment_check/data/view_model/demo_transaction_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

DemoPrediction _prediction({double? distanceKm}) {
  return DemoPrediction(
    transaction: DemoTransaction(
      id: 'tx-1',
      merchant: 'fraud_Example Store',
      category: 'shopping_net',
      amount: 120.5,
      dateTime: DateTime(2020, 6, 21, 12, 14, 25),
      card: '•••• 1234',
      merchantLocation: '35.10, -80.10',
    ),
    isFraud: true,
    selectedSystem: 'xgboost',
    rawProbability: 0.99,
    calibratedSupervisedProbability: 0.98,
    calibratedAnomalyProbability: 0.12,
    calibratedHybridProbability: 0.97,
    threshold: 0.5,
    transactionIndex: 4,
    cardSummary: CardSummary(distanceKm: distanceKm),
  );
}

class _FakeDataSource extends DemoTransactionDataSource {
  _FakeDataSource({this.distanceKm, this.errorMessage});

  final double? distanceKm;
  final String? errorMessage;

  @override
  Future<List<DemoTransaction>> getTransactions({
    int limit = 50,
    int offset = 0,
  }) async {
    return [
      DemoTransaction(
        id: 'tx-1',
        merchant: 'fraud_Example Store',
        category: 'shopping_net',
        amount: 120.5,
        dateTime: DateTime(2020, 6, 21, 12, 14, 25),
        card: '•••• 1234',
        merchantLocation: '35.10, -80.10',
      ),
    ];
  }

  @override
  Future<DemoPrediction> predict(
    String transactionId, {
    double? amount,
    String? merchant,
    String? category,
    DateTime? dateTime,
  }) async {
    final message = errorMessage;
    if (message != null) throw Exception(message);
    return _prediction(distanceKm: distanceKm);
  }
}

void main() {
  test('submitDecision validates the form before calling the backend', () async {
    final viewModel = DemoTransactionViewModel(dataSource: _FakeDataSource());
    addTearDown(viewModel.dispose);
    await viewModel.loadTransactions();

    viewModel.amountText = '';
    expect(await viewModel.submitDecision(), isFalse);
    expect(viewModel.formErrorMessage, 'Enter a valid amount and merchant.');
  });

  test('submitDecision surfaces the server message and the real distance',
      () async {
    final failing = DemoTransactionViewModel(
      dataSource: _FakeDataSource(errorMessage: 'Transaction ID was not found'),
    );
    addTearDown(failing.dispose);
    await failing.loadTransactions();
    expect(await failing.submitDecision(), isFalse);
    expect(failing.formErrorMessage, 'Transaction ID was not found');
    expect(failing.distanceChipLabel, isNull);

    final working = DemoTransactionViewModel(
      dataSource: _FakeDataSource(distanceKm: 118.4),
    );
    addTearDown(working.dispose);
    await working.loadTransactions();
    expect(await working.submitDecision(), isTrue);
    // The chip only appears when the backend reports a distance.
    expect(working.distanceChipLabel, '118 km');
    expect(working.costs, isNotNull);
    expect(working.costs!.recommendedLabel, 'Review');
  });

  test('the form is filled from the selected benchmark transaction', () async {
    final viewModel = DemoTransactionViewModel(dataSource: _FakeDataSource());
    addTearDown(viewModel.dispose);
    await viewModel.loadTransactions();

    expect(viewModel.amountText, '120.50');
    expect(viewModel.merchantText, 'Example Store');
    expect(viewModel.category, 'shopping_net');
    expect(viewModel.dateLabel, '21 Jun 2020, 12:14');

    viewModel.setAmount('42');
    viewModel.setMerchant('Corner shop');
    viewModel.setCategory('travel');
    expect(viewModel.amountText, '42');
    expect(viewModel.merchantText, 'Corner shop');
    expect(viewModel.category, 'travel');
  });
}
