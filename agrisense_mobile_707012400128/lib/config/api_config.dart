class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'AGRI_API_URL',
    defaultValue: 'http://10.21.36.39:8000/api',
  );
}
