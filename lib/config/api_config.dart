class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5000',
  );

  static const String products = '$baseUrl/api/products';
  static const String orders = '$baseUrl/api/orders';
  static const String login = '$baseUrl/api/auth/login';
}
