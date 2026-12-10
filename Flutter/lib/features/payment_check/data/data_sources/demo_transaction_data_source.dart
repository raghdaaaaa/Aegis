import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:aegis/core/networking/api_config.dart';

import '../models/demo_transaction_models.dart';

class DemoTransactionDataSource {
  DemoTransactionDataSource({http.Client? client})
      : _client = client ?? http.Client();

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
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 12));
    _checkResponse(response);

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final items = body['items'] as List<dynamic>;
    return items
        .map((item) =>
            DemoTransaction.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<DemoPrediction> predict(String transactionId) async {
    final response = await _client
        .post(
          Uri.parse('${ApiConfig.baseUrl}/demo/predict'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'transaction_id': transactionId}),
        )
        .timeout(const Duration(seconds: 30));
    _checkResponse(response);
    return DemoPrediction.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }




  Future<List<DemoPrediction>> getFlaggedTransactions({int limit = 30}) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/triage/queue').replace(
      queryParameters: {'limit': '$limit'},
    );
    final response = await _client.get(uri).timeout(const Duration(seconds: 45));
    _checkResponse(response);
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final items = body['items'] as List<dynamic>;
    return items
        .map((item) => DemoPrediction.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _client
        .get(Uri.parse('${ApiConfig.baseUrl}/api/dashboard'))
        .timeout(const Duration(seconds: 30));
    _checkResponse(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> recordDecision({
    required String transactionId,
    required String decision,
  }) async {
    final response = await _client
        .post(
          Uri.parse('${ApiConfig.baseUrl}/api/decisions'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'transaction_id': transactionId,
            'decision': decision,
          }),
        )
        .timeout(const Duration(seconds: 15));
    _checkResponse(response);
  }


  Future<void> deleteDecision(String transactionId) async {
    final response = await _client
        .delete(Uri.parse(
          '${ApiConfig.baseUrl}/api/decisions/${Uri.encodeComponent(transactionId)}',
        ))
        .timeout(const Duration(seconds: 15));
    _checkResponse(response);
  }

  void _checkResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;

    var message = 'Request failed (${response.statusCode})';
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      message = body['detail']?.toString() ?? message;
    } catch (_) {
      // Keep the HTTP status message when the response is not JSON.
    }
    throw Exception(message);
  }

  void dispose() {
    _client.close();
  }
}
