import 'dart:convert';

import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:aegis/features/triage/data/data_sources/triage_queue_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('loads dataset transactions and keeps only model-flagged cases', () async {
    final client = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'items': [
              {
                'transaction_id': 'tx-1',
                'merchant': 'Example Store',
                'category': 'shopping',
                'amount': 120.5,
                'date_time': '2020-06-21T12:14:25',
                'card': '•••• 1234',
              },
              {
                'transaction_id': 'tx-2',
                'merchant': 'Another Store',
                'category': 'grocery',
                'amount': 25.0,
                'date_time': '2020-06-21T13:14:25',
                'card': '•••• 5678',
              },
            ],
            'limit': 2,
            'offset': 0,
          }),
          200,
        );
      }

      final id = (jsonDecode(request.body) as Map<String, dynamic>)['transaction_id'];
      final flagged = id == 'tx-1';
      return http.Response(
        jsonEncode({
          'transaction': {
            'transaction_id': id,
            'merchant': flagged ? 'Example Store' : 'Another Store',
            'category': flagged ? 'shopping' : 'grocery',
            'amount': flagged ? 120.5 : 25.0,
            'date_time': flagged
                ? '2020-06-21T12:14:25'
                : '2020-06-21T13:14:25',
            'card': flagged ? '•••• 1234' : '•••• 5678',
          },
          'prediction': {
            'is_fraud': flagged,
            'selected_system': 'hybrid',
            'raw_supervised_probability': flagged ? 0.91 : 0.08,
            'calibrated_supervised_probability': flagged ? 0.88 : 0.06,
            'calibrated_anomaly_probability': flagged ? 0.82 : 0.12,
            'calibrated_hybrid_probability': flagged ? 0.86 : 0.07,
            'threshold': 0.5,
            'transaction_index': 4,
          },
        }),
        200,
      );
    });

    final demoSource = _TestDemoTransactionDataSource(client);
    final source = TriageQueueDataSource(transactions: demoSource);
    addTearDown(demoSource.dispose);
    addTearDown(source.dispose);

    final cases = await source.getFlaggedCases(limit: 2);

    expect(cases, hasLength(1));
    expect(cases.single.id, 'tx-1');
    expect(cases.single.merchant, 'Example Store');
    expect(cases.single.riskScore, 86);
    expect(cases.single.anomalyScore, 0.82);
    expect(cases.single.fraudPatternScore, 0.88);
    expect(cases.single.actionCosts, isEmpty);
    expect(cases.single.whyMetrics.single.title,
        'Calibrated hybrid fraud probability');
  });
}

class _TestDemoTransactionDataSource extends DemoTransactionDataSource {
  _TestDemoTransactionDataSource(http.Client client) : super(client: client);
}
