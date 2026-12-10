class ApiConfig {
  const ApiConfig._();

  static const baseUrl = String.fromEnvironment(
    'AEGIS_API_BASE_URL',
    defaultValue: 'https://aegis-api-production-41746de5.up.railway.app',
  );
  static const healthPath = '/health';
  static const predictPath = '/predict';
}
