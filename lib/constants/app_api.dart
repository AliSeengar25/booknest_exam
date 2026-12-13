class ApiEndpoints {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://booknest-exam-api.vercel.app/api',
  );

  static String get register => '$baseUrl/auth/register';
  static String get login => '$baseUrl/auth/login';
  static String get me => '$baseUrl/auth/me';
  static String get books => '$baseUrl/books';
  static String get favorites => '$baseUrl/favorites';

  static String favoriteById(int bookId) => '$favorites/$bookId';
}
