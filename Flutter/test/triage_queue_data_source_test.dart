import 'dart:convert';

import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:aegis/features/triage/data/data_sources/triage_queue_data_source.dart';
import 'package:aegis/features/triage/data/models/triage_models.dart';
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
                  'date_time': '2020-06-21T02:14:25',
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
    // (calibrated_hybrid_probability 0.86 * 100).round()
    expect(cases.single.riskScore, 86);
    expect(cases.single.riskBadgeLabel, '86 in 100 risk');
    expect(cases.single.statusLabel, 'Review');
    expect(cases.single.anomalyScore, 0.82);
    expect(cases.single.fraudPatternScore, 0.88);
    expect(cases.single.whyMetrics, hasLength(4));
    expect(cases.single.cardHistory.bars, isEmpty);
    expect(cases.single.flagReasons, isEmpty);
    // The response carries no card_summary: every metric stays a dash.
    expect(
      cases.single.whyMetrics.map((metric) => metric.valueLabel),
      ['—', '12:14', '—', '—'],
    );
  });

  test('maps card_summary into the Why metrics and the card history tab',
      () async {
    final client = MockClient((request) async {
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'count': 1,
            'items': [
              {
                'transaction': {
                  'transaction_id': 'tx-3',
                  'merchant': 'fraud_Example Store',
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
                'card_summary': {
                  'recent_payments': [
                    {
                      'merchant': 'fraud_Example Store',
                      'category': 'shopping',
                      'amount': 40.0,
                      'date_time': '2020-06-20T10:05:00',
                    },
                    {
                      'merchant': 'fraud_City Market',
                      'category': 'grocery',
                      'amount': 10.0,
                      'date_time': '2020-06-19T08:30:00',
                    },
                  ],
                  'average_amount': 25.0,
                  'amount_ratio': 4.82,
                  'usual_amount_low': 0.4,
                  'usual_amount_high': 1.6,
                  'usual_hour_start': 8.0,
                  'usual_hour_end': 22.0,
                  'category_share': 0.5,
                  'usual_distance_km': 12.5,
                  'distance_km': 78.0,
                  'payments_last_24h': 1,
                  'hours_since_last': 26.0,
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

    final metrics = cases.single.whyMetrics;
    expect(metrics, hasLength(4));
    expect(metrics[0].valueLabel, '4.8x');
    expect(metrics[0].usualLabel, 'Usual for this card: 0.4x–1.6x');
    expect(metrics[0].level, TriageSignalLevel.critical);
    expect(metrics[0].markerPosition, closeTo(1.0, 1e-9));
    expect(metrics[1].valueLabel, '02:14');
    expect(metrics[1].usualLabel, 'Usual for this card: 08:00–22:00');
    expect(metrics[2].valueLabel, '78.0 km');
    expect(metrics[2].usualLabel, 'Usual for this card: 12.5 km');
    expect(metrics[3].valueLabel, '50%');
    expect(metrics[3].markerPosition, 0.5);

    expect(cases.single.flagReasons.map((reason) => reason.label), [
      '4.8× usual amount',
      '78 km away',
      '2 AM, outside usual hours',
    ]);

    final history = cases.single.cardHistory;
    expect(history.averageLabel, '\$25.00');
    expect(history.latestBadgeLabel, 'Latest is 4.8x');
    expect(history.bars, hasLength(2));
    expect(history.bars[0].isLatest, isTrue);
    expect(history.bars[0].fraction, 1.0);
    expect(history.bars[1].fraction, 0.25);
    expect(history.paymentsIn24h, '1');
    expect(history.timeSinceLast, '1.1 d');
    expect(history.usualDistance, '12.5 km');
    expect(history.recentPayments, hasLength(2));
    expect(history.recentPayments[0].merchant, 'Example Store');
    expect(history.recentPayments[0].amountLabel, '\$40.00');
    expect(history.recentPayments[0].isHighlighted, isTrue);
    expect(history.axisLabels, ['20 JUN', '', '19 JUN']);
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
