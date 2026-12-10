import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:aegis/core/errors/app_exceptions.dart';
import 'package:aegis/core/network/api_config.dart';
import 'package:aegis/core/network/api_response.dart';
import 'package:aegis/features/auth/data/services/auth_http_client_factory.dart';

import '../models/demo_transaction_models.dart';

class DemoTransactionDataSource {
  DemoTransactionDataSource({http.Client? client})
      : _client = client ?? createAuthorizedClient();

  final http.Client _client;

  Future<List<DemoTransaction>> getTransactions({
    int limit = 50,
    int offset = 0,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/demo/transactions').replace(
      queryParameters: {
        'limit': '$limit',
        'offset': '$offset',
      },
    );
    final response = await sendHttpRequest(
      () => _client.get(uri),
      timeout: const Duration(seconds: 12),
    );
    final body = _decodeObject(response);
    return _parse(
      () => (body['items'] as List<dynamic>)
          .map((item) =>
              DemoTransaction.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<DemoPrediction> predict(String transactionId) async {
    final response = await sendHttpRequest(
      () => _client.post(
        Uri.parse('${ApiConfig.baseUrl}/demo/predict'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'transaction_id': transactionId}),
      ),
      timeout: const Duration(seconds: 30),
    );
    final body = _decodeObject(response);
    return _parse(() => DemoPrediction.fromJson(body));
  }

  Future<List<DemoPrediction>> getFlaggedTransactions({
    int limit = 30,
    int scanOffset = 0,
  }) async {
    final page = await getFlaggedTransactionPage(
      limit: limit,
      scanOffset: scanOffset,
    );
    return page.items;
  }

  Future<FlaggedTransactionPage> getFlaggedTransactionPage({
    int limit = 30,
    int scanOffset = 0,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/triage/queue').replace(
      queryParameters: {
        'limit': '$limit',
        if (scanOffset > 0) 'scan_offset': '$scanOffset',
      },
    );
    final response = await sendHttpRequest(
      () => _client.get(uri),
      timeout: const Duration(seconds: 45),
    );
    final body = _decodeObject(response);
    return _parse(() {
      final items = body['items'] as List<dynamic>;
      return FlaggedTransactionPage(
        items: items
            .map((item) =>
                DemoPrediction.fromJson(item as Map<String, dynamic>))
            .toList(),
        scanOffset: body['scan_offset'] as int? ?? 0,
        hasMore: body['scan_has_more'] as bool? ?? false,
        candidateCount: body['candidate_count'] as int? ?? 0,
      );
    });
  }

  Future<Map<String, dynamic>> getDashboard() async {
    final response = await sendHttpRequest(
      () => _client.get(Uri.parse('${ApiConfig.baseUrl}/api/dashboard')),
      timeout: const Duration(seconds: 30),
    );
    return _decodeObject(response);
  }

  Future<AnalystDecision> recordDecision({
    required String transactionId,
    required String decision,
  }) async {
    final response = await sendHttpRequest(
      () => _client.post(
        Uri.parse('${ApiConfig.baseUrl}/api/decisions'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'transaction_id': transactionId,
          'decision': decision,
        }),
      ),
      timeout: const Duration(seconds: 15),
    );
    final body = _decodeObject(response);
    return _parse(() => AnalystDecision.fromJson(body));
  }

  Future<AnalystDecision?> getDecision(String transactionId) async {
    final response = await sendHttpRequest(
      () => _client.get(Uri.parse(
        '${ApiConfig.baseUrl}/api/decisions/${Uri.encodeComponent(transactionId)}',
      )),
      timeout: const Duration(seconds: 12),
    );
    if (response.statusCode == 404) return null;
    final body = _decodeObject(response);
    return _parse(() => AnalystDecision.fromJson(body));
  }

  Future<List<AnalystDecision>> getDecisions({
    int limit = 200,
    int offset = 0,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/decisions').replace(
      queryParameters: {
        'limit': '$limit',
        'offset': '$offset',
      },
    );
    final response = await sendHttpRequest(
      () => _client.get(uri),
      timeout: const Duration(seconds: 12),
    );
    final body = _decodeObject(response);
    return _parse(
      () => (body['items'] as List<dynamic>)
          .map((item) =>
              AnalystDecision.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<void> deleteDecision(String transactionId) async {
    final response = await sendHttpRequest(
      () => _client.delete(Uri.parse(
        '${ApiConfig.baseUrl}/api/decisions/${Uri.encodeComponent(transactionId)}',
      )),
      timeout: const Duration(seconds: 15),
    );
    ensureSuccessfulResponse(response);
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    ensureSuccessfulResponse(response);
    return decodeJsonObject(response);
  }

  T _parse<T>(T Function() parser) {
    try {
      return parser();
    } catch (_) {
      throw const ResponseFormatException(
        'The Aegis API returned an unexpected response.',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
