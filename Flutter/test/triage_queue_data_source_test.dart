import 'dart:convert';

import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:aegis/features/triage/data/data_sources/triage_queue_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('maps the current triage queue API response without invented details',
      () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/triage/queue');
      expect(request.url.queryParameters['limit'], '1');

      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'count': 1,
            'items': [
              {
                'transaction': {
                  'transaction_id': 'tx-1',
                  'merchant': 'Example Store',
                  'category': 'shopping',
                  'amount': 120.5,
                  'date_time': '2020-06-21T12:14:25',
                  'card': '•••• 1234',
                },
                'prediction': {
                  'is_fraud': true,
                  'selected_system': 'hybrid',
                  'raw_supervised_probability': 0.91,
                  'calibrated_supervised_probability': 0.88,
                  'calibrated_anomaly_probability': 0.82,
                  'calibrated_hybrid_probability': 0.86,
                  'threshold': 0.5,
                  'transaction_index': 4,
                },
              },
            ],
          }),
        ),
        200,
      );
    });

    final transactionSource = DemoTransactionDataSource(client: client);
    final source = TriageQueueDataSource(transactions: transactionSource);
    addTearDown(transactionSource.dispose);
    addTearDown(source.dispose);

    final cases = await source.getFlaggedCases(limit: 1);

    expect(cases, hasLength(1));
    expect(cases.single.id, 'tx-1');
    expect(cases.single.merchant, 'Example Store');
    expect(cases.single.riskScore, 91);
    expect(cases.single.anomalyScore, 0.82);
    expect(cases.single.fraudPatternScore, 0.88);
    expect(cases.single.whyMetrics, hasLength(1));
    expect(cases.single.cardHistory.bars, isEmpty);
  });

  test('passes the scan offset and returns pagination metadata', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/triage/queue');
      expect(request.url.queryParameters['limit'], '2');
      expect(request.url.queryParameters['scan_offset'], '7');

      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'count': 1,
            'scan_offset': 11,
            'scan_has_more': true,
            'candidate_count': 2145,
            'items': [
              {
                'transaction': {
                  'transaction_id': 'tx-2',
                  'merchant': 'Second Store',
                  'category': 'grocery',
                  'amount': 40,
                  'date_time': '2020-06-21T12:14:25',
                  'card': '•••• 5678',
                },
                'prediction': {
                  'is_fraud': true,
                  'selected_system': 'xgboost',
                  'raw_supervised_probability': 0.99,
                  'calibrated_supervised_probability': 0.98,
                  'calibrated_anomaly_probability': 0.1,
                  'calibrated_hybrid_probability': 0.97,
                  'threshold': 0.98,
                  'transaction_index': 2,
                },
              },
            ],
          }),
        ),
        200,
      );
    });

    final transactionSource = DemoTransactionDataSource(client: client);
    final source = TriageQueueDataSource(transactions: transactionSource);
    addTearDown(transactionSource.dispose);
    addTearDown(source.dispose);

    final page = await source.getFlaggedCasePage(limit: 2, scanOffset: 7);

    expect(page.cases.single.id, 'tx-2');
    expect(page.scanOffset, 11);
    expect(page.hasMore, isTrue);
  });
}
