class ApiConstants {
  ApiConstants._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://172.24.217.104:8000',
  );

  static const String predict = '/predict';
  static const String health = '/health';
  static const String models = '/models';
}