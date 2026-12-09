import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:aegis/core/networking/api_config.dart';

import '../models/backend_status.dart';

class BackendStatusDataSource {
  BackendStatusDataSource({http.Client? client}) : _client = client;

  final http.Client? _client;

  Future<BackendStatus> getStatus() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/status');
    final response = await (_client == null ? http.get(uri) : _client!.get(uri))
        .timeout(const Duration(seconds: 12));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Status request failed (${response.statusCode})');
    }

    return BackendStatus.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  void dispose() {
    _client?.close();
  }
}
