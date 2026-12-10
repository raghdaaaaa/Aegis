import 'dart:convert';

import 'package:aegis/features/activity/data/view_model/activity_view_model.dart';
import 'package:aegis/features/activity/presentation/screens/activity_screen.dart';
import 'package:aegis/features/model_health/data/data_sources/backend_status_data_source.dart';
import 'package:aegis/features/model_health/data/models/backend_status.dart';
import 'package:aegis/features/model_health/data/models/model_health_models.dart';
import 'package:aegis/features/model_health/presentation/screens/model_health_screen.dart';
import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:aegis/features/payment_check/data/models/demo_transaction_models.dart';
import 'package:aegis/features/payment_check/data/view_model/demo_transaction_view_model.dart';
import 'package:aegis/features/payment_check/presentation/screens/demo_decision_screen.dart';
import 'package:aegis/features/triage/data/data_sources/triage_queue_data_source.dart';
import 'package:aegis/features/triage/data/models/triage_models.dart';
import 'package:aegis/features/triage/presentation/screens/triage_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fixtures/triage_test_data.dart';

void main() {
  group('Analyst decisions', () {
    testWidgets(
        'records an analyst decision separately from the model prediction',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _FakeDecisionDataSource();
      addTearDown(source.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: DemoDecisionScreen(result: _prediction(), dataSource: source),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('RECOMMENDED'), findsOneWidget);
      expect(find.text('Send to review'), findsOneWidget);
      expect(find.textContaining('Your choice is saved'), findsOneWidget);
      expect(find.text('Record your decision'), findsOneWidget);

      await tester.ensureVisible(find.text('Legit'));
      await tester.tap(find.text('Legit'));
      await tester.pumpAndSettle();

      expect(source.recorded, hasLength(1));
      expect(source.recorded.single.$1, 'tx-1');
      expect(source.recorded.single.$2, 'legit');
      expect(source.saved?.decision, 'legit');
      expect(source.saved?.isModelFraud, isTrue);
      expect(find.text('Recorded · Legit'), findsOneWidget);
    });

    test('reads a saved decision and lists decision history', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        if (request.url.path == '/api/decisions/tx-1') {
          return http.Response(jsonEncode(_decisionJson('tx-1')), 200);
        }
        expect(request.url.path, '/api/decisions');
        expect(request.url.queryParameters['limit'], '25');
        expect(request.url.queryParameters['offset'], '5');
        return http.Response(
          jsonEncode({
            'items': [_decisionJson('tx-1'), _decisionJson('tx-2')],
            'count': 2,
            'limit': 25,
            'offset': 5,
          }),
          200,
        );
      });
      final source = DemoTransactionDataSource(client: client);
      addTearDown(source.dispose);

      final decision = await source.getDecision('tx-1');
      expect(decision, isNotNull);
      expect(decision!.transactionId, 'tx-1');
      expect(decision.decision, 'fraud');
      expect(decision.isModelFraud, isTrue);
      expect(decision.riskScore, 0.99);

      final history = await source.getDecisions(limit: 25, offset: 5);
      expect(history.map((item) => item.transactionId), ['tx-1', 'tx-2']);
    });

    test('posts the analyst decision and returns the saved record', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/decisions');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['transaction_id'], 'tx-1');
        expect(body['decision'], 'escalated');
        return http.Response(jsonEncode(_decisionJson('tx-1', decision: 'escalated')), 200);
      });
      final source = DemoTransactionDataSource(client: client);
      addTearDown(source.dispose);

      final saved = await source.recordDecision(
        transactionId: 'tx-1',
        decision: 'escalated',
      );
      expect(saved.transactionId, 'tx-1');
      expect(saved.decision, 'escalated');
    });
  });

  group('Activity decision history', () {
    testWidgets('shows saved analyst decisions instead of Not checked',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _ActivityDemoDataSource();
      final viewModel = DemoTransactionViewModel(dataSource: source);
      addTearDown(viewModel.dispose);
      await viewModel.loadTransactions();
      await viewModel.loadDecisions();

      await tester.pumpWidget(
        MaterialApp(
          home: ActivityScreen(
            viewModel: ActivityViewModel(),
            transactionsViewModel: viewModel,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Example Store'), findsOneWidget);
      // Confirmed fraud is shown as "Fraud ✓" instead of an action label.
      expect(find.text('Fraud ✓'), findsOneWidget);
      expect(find.text('Not checked'), findsNothing);
    });
  });

  group('Triage pagination', () {
    testWidgets('loads the next scan page when the current page is reviewed',
        (tester) async {
      await _setViewport(tester, const Size(360, 799));
      final source = _PagedTriageDataSource();
      addTearDown(source.dispose);

      await tester.pumpWidget(
        MaterialApp(home: TriageScreen(dataSource: source)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Example Store'), findsOneWidget);

      await tester.tap(find.text('Legit'));
      await tester.pumpAndSettle();

      expect(source.scanOffsets, [0, 1]);
      expect(find.text('City Market'), findsOneWidget);
    });
  });

  group('Model health evaluation', () {
    testWidgets('renders saved notebook evaluation metrics', (tester) async {
      await _setViewport(tester, const Size(360, 799));

      await tester.pumpWidget(
        MaterialApp(
          home: ModelHealthScreen(dataSource: _EvaluatedStatusDataSource()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Healthy'), findsOneWidget);
      expect(find.text('XGBoost · xgb_best'), findsOneWidget);
      expect(find.text('96.1%'), findsOneWidget);
      expect(find.text('85.5%'), findsOneWidget);
      expect(find.text('0.962'), findsOneWidget);
      expect(find.text('553,499'), findsOneWidget);
      expect(find.text('Fraud · caught'), findsOneWidget);
    });

    test('maps evaluation JSON into summary labels', () {
      final evaluation = ModelEvaluation.fromJson(_evaluationJson());
      final summary = ModelHealthSummary.fromEvaluation(evaluation);

      expect(summary.statusLabel, 'Healthy');
      expect(summary.metrics.first.valueLabel, '96.1%');
      expect(summary.outcomes, hasLength(4));
      expect(summary.comparedModels, hasLength(3));
      expect(
        summary.comparedModels.singleWhere((row) => row.isActive).name,
        'XGBoost',
      );
      expect(summary.metrics.last.label, 'PR-AUC');
    });
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

DemoPrediction _prediction() {
  return DemoPrediction(
    transaction: DemoTransaction(
      id: 'tx-1',
      merchant: 'Example Store',
      category: 'shopping',
      amount: 120.5,
      dateTime: DateTime(2020, 6, 21, 12, 14, 25),
      card: '•••• 1234',
    ),
    isFraud: true,
    selectedSystem: 'xgboost',
    rawProbability: 0.99,
    calibratedSupervisedProbability: 0.98,
    calibratedAnomalyProbability: 0.12,
    calibratedHybridProbability: 0.97,
    threshold: 0.9837456941604614,
    transactionIndex: 4,
  );
}

Map<String, dynamic> _decisionJson(
  String transactionId, {
  String decision = 'fraud',
}) {
  return {
    'transaction_id': transactionId,
    'decision': decision,
    'is_model_fraud': true,
    'amount': 120.5,
    'merchant': 'Example Store',
    'category': 'shopping',
    'risk_score': 0.99,
    'analyst_id': null,
    'created_at': '2026-12-10T10:00:00+00:00',
  };
}

class _FakeDecisionDataSource extends DemoTransactionDataSource {
  final List<(String, String)> recorded = [];
  AnalystDecision? saved;

  @override
  Future<AnalystDecision?> getDecision(String transactionId) async => saved;

  @override
  Future<AnalystDecision> recordDecision({
    required String transactionId,
    required String decision,
  }) async {
    recorded.add((transactionId, decision));
    saved = AnalystDecision.fromJson(
      _decisionJson(transactionId, decision: decision),
    );
    return saved!;
  }
}

class _ActivityDemoDataSource extends DemoTransactionDataSource {
  @override
  Future<List<DemoTransaction>> getTransactions({
    int limit = 50,
    int offset = 0,
  }) async {
    return [
      DemoTransaction(
        id: 'tx-1',
        merchant: 'Example Store',
        category: 'shopping',
        amount: 120.5,
        dateTime: DateTime(2020, 6, 21, 12, 14, 25),
        card: '•••• 1234',
      ),
    ];
  }

  @override
  Future<List<AnalystDecision>> getDecisions({
    int limit = 200,
    int offset = 0,
  }) async {
    return [AnalystDecision.fromJson(_decisionJson('tx-1'))];
  }
}

class _PagedTriageDataSource extends TriageQueueDataSource {
  final List<int> scanOffsets = [];

  @override
  Future<TriageQueuePage> getFlaggedCasePage({
    int limit = 30,
    int scanOffset = 0,
  }) async {
    scanOffsets.add(scanOffset);
    if (scanOffset == 0) {
      return TriageQueuePage(
        cases: [TriageTestData.primaryCase],
        scanOffset: 1,
        hasMore: true,
      );
    }
    return TriageQueuePage(
      cases: [TriageTestData.secondCase],
      scanOffset: 2,
      hasMore: false,
    );
  }

  @override
  Future<void> recordDecision(
    String transactionId,
    TriageDecision decision,
  ) async {}

  @override
  Future<void> deleteDecision(String transactionId) async {}
}

class _EvaluatedStatusDataSource extends BackendStatusDataSource {
  @override
  Future<BackendStatus> getStatus() async {
    return BackendStatus(
      apiStatus: 'online',
      modelStatus: 'ready',
      datasetStatus: 'ready',
      predictionReady: true,
      missingFiles: const [],
      evaluationStatus: 'ready',
      evaluation: ModelEvaluation.fromJson(_evaluationJson()),
    );
  }
}

Map<String, dynamic> _evaluationJson() {
  return {
    'selected_system': 'xgboost',
    'threshold': 0.9837456941604614,
    'dataset': {
      'train_transactions': 1296675,
      'test_transactions': 555719,
      'test_frauds': 2145,
    },
    'cv': {
      'folds': 3,
      'best_pr_auc': 0.9984,
      'models': [
        {
          'key': 'log_reg',
          'name': 'Logistic regression',
          'precision': 0.8665226781857451,
          'recall': 0.9184981684981685,
          'f1': 0.8917537230495666,
        },
        {
          'key': 'rf_best',
          'name': 'Random forest',
          'precision': 0.973422941805407,
          'recall': 0.9726800976800977,
          'f1': 0.9730513779677838,
        },
        {
          'key': 'xgb_best',
          'name': 'XGBoost',
          'precision': 0.9806990881458967,
          'recall': 0.9848901098901099,
          'f1': 0.9827901309777642,
        },
      ],
    },
    'test': {
      'precision': 0.9607329842931938,
      'recall': 0.8554778554778555,
      'f1': 0.905055487053021,
      'confusion_matrix': [
        [553499, 75],
        [310, 1835],
      ],
      'pr_auc': {
        'xgboost': 0.962,
        'isolation_forest': 0.124,
        'hybrid': 0.963,
      },
    },
  };
}
