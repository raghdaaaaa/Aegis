import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../errors/app_exceptions.dart';
import 'api_config.dart';
import 'api_response.dart';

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
      ensureSuccessfulResponse(response);
      return decodeJsonObject(response);
    } on http.ClientException catch (error) {
      throw NetworkException(error.message);
    } on TimeoutException {
      throw const RequestTimeoutException();
    } catch (error) {
      if (error is AppException) rethrow;
      throw const NetworkException('Unable to connect to the Aegis API.');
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
      ensureSuccessfulResponse(response);
      return decodeJsonObject(response);
    } on http.ClientException catch (error) {
      throw NetworkException(error.message);
    } on TimeoutException {
      throw const RequestTimeoutException();
    } catch (error) {
      if (error is AppException) rethrow;
      throw const NetworkException('Unable to connect to the Aegis API.');
    }
  }

  void close() => _client.close();
}
