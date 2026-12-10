import 'package:aegis/core/errors/app_exceptions.dart';
import 'package:aegis/core/network/api_response.dart';
import 'package:aegis/core/network/auth_http_client.dart';
import 'package:aegis/features/payment_check/data/data_sources/demo_transaction_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AuthHttpClient', () {
    test('attaches the Firebase ID token as a Bearer header', () async {
      http.Request? captured;
      final client = AuthHttpClient(
        idToken: ({forceRefresh = false}) async => 'firebase-id-token',
        inner: MockClient((request) async {
          captured = request;
          return http.Response('{}', 200);
        }),
      );

      final response = await client.get(Uri.parse('https://aegis.test/api/x'));

      expect(response.statusCode, 200);
      expect(
        captured?.headers['Authorization'],
        'Bearer firebase-id-token',
      );
    });

    test('never sends a protected request without a token', () async {
      var called = false;
      final client = AuthHttpClient(
        idToken: ({forceRefresh = false}) async => null,
        inner: MockClient((request) async {
          called = true;
          return http.Response('{}', 200);
        }),
      );

      await expectLater(
        client.get(Uri.parse('https://aegis.test/api/x')),
        throwsA(isA<AuthenticationRequiredException>()),
      );
      expect(called, isFalse);
    });

    test('converts token-provider failures into a safe auth error', () async {
      var called = false;
      final client = AuthHttpClient(
        idToken: ({forceRefresh = false}) async {
          throw StateError('internal token detail');
        },
        inner: MockClient((request) async {
          called = true;
          return http.Response('{}', 200);
        }),
      );

      await expectLater(
        client.get(Uri.parse('https://aegis.test/api/x')),
        throwsA(
          isA<AuthenticationRequiredException>().having(
            (error) => error.message,
            'message',
            isNot(contains('internal token detail')),
          ),
        ),
      );
      expect(called, isFalse);
    });
  });

  group('Authenticated data source errors', () {
    test('401 returns UnauthorizedException with a safe message', () async {
      final dataSource = DemoTransactionDataSource(
        client: MockClient((request) async => http.Response('{}', 401)),
      );

      await expectLater(
        dataSource.getDashboard(),
        throwsA(
          isA<UnauthorizedException>().having(
            (error) => error.message,
            'message',
            contains('session'),
          ),
        ),
      );
    });

    test('403 returns ForbiddenException', () async {
      final dataSource = DemoTransactionDataSource(
        client: MockClient((request) async => http.Response('{}', 403)),
      );

      await expectLater(
        dataSource.getDashboard(),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('5xx returns ServerException', () async {
      final dataSource = DemoTransactionDataSource(
        client: MockClient((request) async => http.Response('{}', 503)),
      );

      await expectLater(
        dataSource.getDashboard(),
        throwsA(
          isA<ServerException>()
              .having((error) => error.statusCode, 'statusCode', 503),
        ),
      );
    });

    test('transport failures return NetworkException', () async {
      final dataSource = DemoTransactionDataSource(
        client: MockClient((request) async {
          throw http.ClientException('connection refused');
        }),
      );

      await expectLater(
        dataSource.getDashboard(),
        throwsA(isA<NetworkException>()),
      );
    });

    test('malformed success bodies return ResponseFormatException', () async {
      final dataSource = DemoTransactionDataSource(
        client: MockClient((request) async => http.Response('{not-json', 200)),
      );

      await expectLater(
        dataSource.getDashboard(),
        throwsA(isA<ResponseFormatException>()),
      );
    });

    test('slow requests return RequestTimeoutException', () async {
      await expectLater(
        sendHttpRequest(
          () => Future<http.Response>.delayed(
            const Duration(milliseconds: 50),
            () => http.Response('{}', 200),
          ),
          timeout: const Duration(milliseconds: 5),
        ),
        throwsA(isA<RequestTimeoutException>()),
      );
    });
  });

  group('userMessageFor', () {
    test('maps typed errors without leaking internals', () {
      expect(
        userMessageFor(const UnauthorizedException()),
        contains('session'),
      );
      expect(
        userMessageFor(const ForbiddenException()),
        contains('access'),
      );
      expect(
        userMessageFor(const RequestTimeoutException()),
        contains('timed out'),
      );
      expect(
        userMessageFor(const NetworkException('socket 10061 refused')),
        contains('internet connection'),
      );
      expect(
        userMessageFor(const ServerException('database exploded')),
        contains('unavailable'),
      );
      expect(
        userMessageFor(const ResponseFormatException('bad json')),
        contains('unexpected response'),
      );
      expect(
        userMessageFor(StateError('raw internal failure')),
        'Something went wrong. Please try again.',
      );
    });
  });
}
