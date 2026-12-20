import 'package:flutter_test/flutter_test.dart';
import 'package:trivia_riverpod/core/exceptions/app_exception.dart';
import 'package:trivia_riverpod/core/utils/input_converter.dart';

void main() {
  group('stringToUnsignedInteger', () {
    test('should return an int when the string is an unsigned integer', () {
      expect(stringToUnsignedInteger('123'), 123);
    });

    test('should accept zero', () {
      expect(stringToUnsignedInteger('0'), 0);
    });

    test('should throw InvalidInputException for a non-number', () {
      expect(
        () => stringToUnsignedInteger('abc'),
        throwsA(isA<InvalidInputException>()),
      );
    });

    test('should throw InvalidInputException for a decimal', () {
      expect(
        () => stringToUnsignedInteger('1.0'),
        throwsA(isA<InvalidInputException>()),
      );
    });

    test('should throw InvalidInputException for a negative integer', () {
      expect(
        () => stringToUnsignedInteger('-123'),
        throwsA(isA<InvalidInputException>()),
      );
    });

    test('should throw InvalidInputException for an empty string', () {
      expect(
        () => stringToUnsignedInteger(''),
        throwsA(isA<InvalidInputException>()),
      );
    });
  });
}
