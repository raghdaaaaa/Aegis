import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../errors/app_exceptions.dart';
import 'api_config.dart';

class ApiClient {
  static const _timeout = Duration(seconds: 15);

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> getJson(String path) async {
    try {
      final response = await _client.get(
        Uri.parse('${ApiConfig.baseUrl}$path'),
        headers: {'Accept': 'application/json'},
      ).timeout(_timeout);
      return _decodeResponse(response);
    } on http.ClientException catch (error) {
      throw NetworkException(error.message);
    } on TimeoutException {
      throw const NetworkException('Aegis API request timed out');
    } catch (error) {
      if (error is AppException) rethrow;
      throw const NetworkException('Unable to connect to the Aegis API');
    }
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('${ApiConfig.baseUrl}$path'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      return _decodeResponse(response);
    } on http.ClientException catch (error) {
      throw NetworkException(error.message);
    } on TimeoutException {
      throw const NetworkException('Aegis API request timed out');
    } catch (error) {
      if (error is AppException) rethrow;
      throw const NetworkException('Unable to connect to the Aegis API');
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String? detail;
      try {
        final payload = jsonDecode(response.body);
        if (payload is Map<String, dynamic>) {
          detail = payload['detail']?.toString();
        }
      } on FormatException {
        detail = null;
      }
      throw ApiException(detail ?? 'Aegis API request failed',
          statusCode: response.statusCode);
    }

    late final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException catch (error) {
      throw ResponseFormatException(
        'Aegis API returned malformed JSON: ${error.message}',
        statusCode: response.statusCode,
      );
    }

    final payload = decoded;
    if (payload is! Map<String, dynamic>) {
      throw ResponseFormatException(
        'Aegis API returned an invalid response',
        statusCode: response.statusCode,
      );
    }
    return payload;
  }

  void close() => _client.close();
}
