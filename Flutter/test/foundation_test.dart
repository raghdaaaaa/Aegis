import 'package:aegis/core/errors/app_exceptions.dart';
import 'package:aegis/core/network/api_client.dart';
import 'package:aegis/core/network/api_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('CardNumber', () {
    test('supports integer card numbers', () {
      const card = CardNumber.int(123456789);

      expect(card.integerValue, 123456789);
      expect(card.stringValue, isNull);
      expect(card.value, 123456789);
    });

    test('supports string card numbers', () {
      const card = CardNumber.string('123456789');

      expect(card.integerValue, isNull);
      expect(card.stringValue, '123456789');
      expect(card.value, '123456789');
    });
  });

  group('PredictionResponse', () {
    test('parses the complete FastAPI prediction response', () {
      final response = PredictionResponse.fromJson({
        'selected_system': 'hybrid',
        'raw_supervised_probability': 0.7,
        'calibrated_supervised_probability': 0.65,
        'calibrated_anomaly_probability': 0.4,
        'calibrated_hybrid_probability': 0.72,
        'threshold': 0.5,
        'is_fraud': true,
        'transaction_index': 3,
      });

      expect(response.selectedSystem, 'hybrid');
      expect(response.isFraud, isTrue);
      expect(response.transactionIndex, 3);
    });

    test('rejects missing prediction fields', () {
      expect(
        () => PredictionResponse.fromJson({'selected_system': 'hybrid'}),
        throwsA(isA<ResponseFormatException>()),
      );
    });
  });

  group('ApiClient', () {
    test('classifies malformed successful JSON as a response format error',
        () async {
      final client = ApiClient(
        client: MockClient((request) async {
          return http.Response('{not-json', 200,
              headers: {'content-type': 'application/json'});
        }),
      );

      expect(
        client.getJson('/health'),
        throwsA(isA<ResponseFormatException>()),
      );
    });

    test('classifies malformed successful response shape safely', () async {
      final client = ApiClient(
        client: MockClient((request) async {
          return http.Response('[1, 2]', 200,
              headers: {'content-type': 'application/json'});
        }),
      );

      expect(
        client.getJson('/health'),
        throwsA(isA<ResponseFormatException>()),
      );
    });

    test('extracts FastAPI HTTP error details safely', () async {
      final client = ApiClient(
        client: MockClient((request) async {
          return http.Response('{"detail":"invalid transaction"}', 422,
              headers: {'content-type': 'application/json'});
        }),
      );

      expect(
        client.postJson('/predict', {}),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', 422)
              .having(
                  (error) => error.message, 'message', 'invalid transaction'),
        ),
      );
    });

    test('handles malformed HTTP error bodies as API errors', () async {
      final client = ApiClient(
        client: MockClient((request) async {
          return http.Response('not-json', 500);
        }),
      );

      expect(
        client.getJson('/health'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('classifies client exceptions as network failures', () async {
      final client = ApiClient(
        client: MockClient((request) async {
          throw http.ClientException('connection refused');
        }),
      );

      expect(
        client.getJson('/health'),
        throwsA(isA<NetworkException>()),
      );
    });
  });
}
