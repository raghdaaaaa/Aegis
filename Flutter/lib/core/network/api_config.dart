class ApiConfig {
  const ApiConfig._();

  static const baseUrl = String.fromEnvironment(
    'AEGIS_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );
  static const healthPath = '/health';
  static const predictPath = '/predict';
}
