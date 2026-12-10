import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aegis/features/activity/presentation/screens/activity_screen.dart';
import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:aegis/features/payment_check/data/models/demo_transaction_models.dart';
import 'package:aegis/features/payment_check/data/view_model/demo_transaction_view_model.dart';

class _DecisionHistoryDataSource extends DemoTransactionDataSource {
  @override
  Future<List<AnalystDecision>> getDecisions({
    int limit = 200,
    int offset = 0,
  }) async {
    if (offset > 0) return [];
    return const [
      AnalystDecision(
        transactionId: 'decision-not-in-first-page',
        decision: 'fraud',
        isModelFraud: true,
        amount: 1128.26,
        merchant: 'fraud_Hermann and Sons',
        category: 'shopping_net',
        riskScore: 0.9967,
        createdAt: '2026-12-10T16:06:54.849581+00:00',
      ),
    ];
  }
}

void main() {
  testWidgets('shows saved decisions even when their transactions are not loaded',
      (tester) async {
    final transactionsViewModel = DemoTransactionViewModel(
      dataSource: _DecisionHistoryDataSource(),
    );
    await transactionsViewModel.loadDecisions();

    await tester.pumpWidget(
      MaterialApp(
        home: ActivityScreen(
          transactionsViewModel: transactionsViewModel,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hermann and Sons'), findsOneWidget);
    expect(find.text('Fraud confirmed'), findsOneWidget);
    expect(find.text(r'$ 1128.26'), findsOneWidget);

    transactionsViewModel.dispose();
  });
}
