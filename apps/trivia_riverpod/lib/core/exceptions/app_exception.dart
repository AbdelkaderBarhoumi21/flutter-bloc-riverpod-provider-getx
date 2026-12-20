/// Every error the app knows how to show to the user.
///
/// Each subtype carries its user-facing [message], so the UI never needs a
/// separate failure-to-message mapping.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class ServerException extends AppException {
  const ServerException() : super('Server Failure');
}

final class CacheException extends AppException {
  const CacheException() : super('Cache Failure');
}

final class InvalidInputException extends AppException {
  const InvalidInputException()
    : super('Invalid Input - The number must be a positive integer or zero');
}

/// Turns any error caught by the controller into text for the UI.
String errorMessageFor(Object error) {
  return switch (error) {
    AppException(:final message) => message,
    _ => 'Unexpected error',
  };
}
