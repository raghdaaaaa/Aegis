import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../errors/app_exceptions.dart';

/// Executes an HTTP request with a bounded timeout and converts transport
/// failures into the app's typed exceptions.
Future<http.Response> sendHttpRequest(
  Future<http.Response> Function() request, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  try {
    return await request().timeout(timeout);
  } on AppException {
    rethrow;
  } on TimeoutException {
    throw const RequestTimeoutException();
  } on http.ClientException catch (error) {
    throw NetworkException(error.message);
  } catch (_) {
    throw const NetworkException('Unable to connect to the Aegis API.');
  }
}

void ensureSuccessfulResponse(http.Response response) {
  if (response.statusCode >= 200 && response.statusCode < 300) return;
  throw exceptionForResponse(response);
}

AppException exceptionForResponse(http.Response response) {
  final statusCode = response.statusCode;
  if (statusCode == 401) return const UnauthorizedException();
  if (statusCode == 403) return const ForbiddenException();
  if (statusCode >= 500) {
    return ServerException(
      'The Aegis service is unavailable right now.',
      statusCode: statusCode,
    );
  }

  final detail = _readErrorDetail(response.body);
  return ApiException(
    detail ?? 'The Aegis API request could not be completed.',
    statusCode: statusCode,
  );
}

Map<String, dynamic> decodeJsonObject(http.Response response) {
  try {
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
  } catch (_) {
    // Converted to a typed response-format error below.
  }
  throw ResponseFormatException(
    'The Aegis API returned an invalid response.',
    statusCode: response.statusCode,
  );
}

String? _readErrorDetail(String body) {
  try {
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) {
      final detail = decoded['detail'];
      if (detail is String && detail.trim().isNotEmpty) return detail;
    }
  } catch (_) {
    // Keep the generic safe message when the error body is not JSON.
  }
  return null;
}
