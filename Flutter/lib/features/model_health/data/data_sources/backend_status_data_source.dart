import 'package:http/http.dart' as http;

import 'package:aegis/core/errors/app_exceptions.dart';
import 'package:aegis/core/network/api_config.dart';
import 'package:aegis/core/network/api_response.dart';

import '../models/backend_status.dart';

class BackendStatusDataSource {
  BackendStatusDataSource({http.Client? client}) : _client = client;

  final http.Client? _client;

  Future<BackendStatus> getStatus() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/status');
    final response = await sendHttpRequest(
      () => _client == null ? http.get(uri) : _client.get(uri),
      timeout: const Duration(seconds: 12),
    );
    ensureSuccessfulResponse(response);
    try {
      return BackendStatus.fromJson(decodeJsonObject(response));
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ResponseFormatException(
        'The Aegis API returned an unexpected status response.',
      );
    }
  }

  void dispose() {
    _client?.close();
  }
}
