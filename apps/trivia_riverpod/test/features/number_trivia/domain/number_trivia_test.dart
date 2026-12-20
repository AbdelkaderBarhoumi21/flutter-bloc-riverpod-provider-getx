import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:trivia_riverpod/features/number_trivia/domain/number_trivia.dart';

import '../../../fixtures/fixture_reader.dart';

void main() {
  const tNumberTrivia = NumberTrivia(text: 'Test Text', number: 1);

  group('equality', () {
    test('two objects with the same values should be equal', () {
      expect(
        const NumberTrivia(text: 'a', number: 1),
        const NumberTrivia(text: 'a', number: 1),
      );
    });

    test('objects with different values should not be equal', () {
      expect(
        const NumberTrivia(text: 'a', number: 1),
        isNot(const NumberTrivia(text: 'a', number: 2)),
      );
    });
  });

  group('fromJson', () {
    test('should return a valid object when the JSON number is an integer', () {
      final jsonMap =
          json.decode(fixture('trivia.json')) as Map<String, dynamic>;

      expect(NumberTrivia.fromJson(jsonMap), tNumberTrivia);
    });

    test('should return a valid object when the JSON number is a double', () {
      final jsonMap =
          json.decode(fixture('trivia_double.json')) as Map<String, dynamic>;

      expect(NumberTrivia.fromJson(jsonMap), tNumberTrivia);
    });
  });

  group('toJson', () {
    test('should return a JSON map containing the proper data', () {
      expect(tNumberTrivia.toJson(), {'text': 'Test Text', 'number': 1});
    });
  });
}
