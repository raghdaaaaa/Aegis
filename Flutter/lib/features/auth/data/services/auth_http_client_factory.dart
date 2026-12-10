import 'package:http/http.dart' as http;

import 'package:aegis/core/network/auth_http_client.dart';

import 'auth_service.dart';

http.Client createAuthorizedClient({AuthService? authService}) {
  final service = authService ?? AuthService();
  return AuthHttpClient(idToken: service.getIdToken);
}
