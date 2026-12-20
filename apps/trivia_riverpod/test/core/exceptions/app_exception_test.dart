import 'package:flutter_test/flutter_test.dart';
import 'package:trivia_riverpod/core/exceptions/app_exception.dart';

void main() {
  group('errorMessageFor', () {
    test('should return the message of an AppException', () {
      expect(errorMessageFor(const ServerException()), 'Server Failure');
      expect(errorMessageFor(const CacheException()), 'Cache Failure');
      expect(
        errorMessageFor(const InvalidInputException()),
        'Invalid Input - The number must be a positive integer or zero',
      );
    });

    test('should return "Unexpected error" for any other error', () {
      expect(errorMessageFor(StateError('boom')), 'Unexpected error');
    });
  });
}
