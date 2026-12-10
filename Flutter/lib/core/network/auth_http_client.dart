import 'package:http/http.dart' as http;

import '../errors/app_exceptions.dart';

typedef IdTokenProvider = Future<String?> Function({bool forceRefresh});

/// Adds the current Firebase ID token to every request sent through it.
///
/// Tokens are never logged. A failure to obtain a token aborts the request
/// with [AuthenticationRequiredException] instead of sending it unauthenticated.
class AuthHttpClient extends http.BaseClient {
  AuthHttpClient({
    required IdTokenProvider idToken,
    http.Client? inner,
  })  : _idToken = idToken,
        _inner = inner ?? http.Client();

  final IdTokenProvider _idToken;
  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    String? token;
    try {
      token = await _idToken(forceRefresh: false);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AuthenticationRequiredException();
    }

    final trimmedToken = token?.trim();
    if (trimmedToken == null || trimmedToken.isEmpty) {
      throw const AuthenticationRequiredException();
    }
    request.headers['Authorization'] = 'Bearer $trimmedToken';

    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}
