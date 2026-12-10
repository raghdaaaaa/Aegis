import 'dart:convert';

import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:aegis/features/triage/data/data_sources/triage_queue_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('parses flagged cases returned by the triage queue API', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.path, '/api/triage/queue');
      return http.Response(
        jsonEncode({
          'items': [
            _predictionJson(
              id: 'tx-1',
              merchant: 'Example Store',
              category: 'shopping',
              amount: 120.5,
              isFraud: true,
              rawProbability: 0.91,
              supervisedProbability: 0.88,
              anomalyProbability: 0.82,
            ),
            _predictionJson(
              id: 'tx-2',
              merchant: 'Another Store',
              category: 'grocery',
              amount: 25,
              isFraud: true,
              rawProbability: 0.08,
              supervisedProbability: 0.06,
              anomalyProbability: 0.12,
            ),
          ],
          'count': 2,
        }),
        200,
      );
    });

    final demoSource = _TestDemoTransactionDataSource(client);
    final source = TriageQueueDataSource(transactions: demoSource);
    addTearDown(demoSource.dispose);
    addTearDown(source.dispose);

    final cases = await source.getFlaggedCases(limit: 2);

    expect(cases, hasLength(2));
    expect(cases.first.id, 'tx-1');
    expect(cases.first.merchant, 'Example Store');
    expect(cases.first.riskScore, 91);
    expect(cases.first.anomalyScore, 0.82);
    expect(cases.first.fraudPatternScore, 0.88);
    expect(cases.first.actionCosts, isEmpty);
    expect(cases.first.whyMetrics.single.title,
        'Supervised model probability');
    expect(cases.last.id, 'tx-2');
    expect(cases.last.riskScore, 8);
  });
}

Map<String, dynamic> _predictionJson({
  required String id,
  required String merchant,
  required String category,
  required double amount,
  required bool isFraud,
  required double rawProbability,
  required double supervisedProbability,
  required double anomalyProbability,
}) {
  return {
    'transaction': {
      'transaction_id': id,
      'merchant': merchant,
      'category': category,
      'amount': amount,
      'date_time': '2020-06-21T12:14:25',
      'card': '•••• 1234',
    },
    'prediction': {
      'is_fraud': isFraud,
      'selected_system': 'hybrid',
      'raw_supervised_probability': rawProbability,
      'calibrated_supervised_probability': supervisedProbability,
      'calibrated_anomaly_probability': anomalyProbability,
      'calibrated_hybrid_probability': 0.86,
      'threshold': 0.5,
      'transaction_index': 4,
    },
  };
}

class _TestDemoTransactionDataSource extends DemoTransactionDataSource {
  _TestDemoTransactionDataSource(http.Client client) : super(client: client);
}
