class ApiConfig {
  const ApiConfig._();

  /// Override for local development:
  /// `flutter run --dart-define=AEGIS_API_BASE_URL=http://10.0.2.2:8000`
  static const baseUrl = String.fromEnvironment(
    'AEGIS_API_BASE_URL',
    defaultValue: 'https://aegis-api-production-41746de5.up.railway.app',
  );
}
