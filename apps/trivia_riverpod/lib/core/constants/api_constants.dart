/// All URLs used by the app live here, so tests and code share one source.
///
/// Override the server at run time with:
/// `flutter run --dart-define=TRIVIA_BASE_URL=http://10.0.2.2:8083`
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = String.fromEnvironment(
    'TRIVIA_BASE_URL',
    defaultValue: 'http://10.0.2.2:8083',
  );

  static String concreteTriviaUrl(int number) => '$baseUrl/$number?json';

  static String get randomTriviaUrl => '$baseUrl/random?json';
}
