import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trivia_riverpod/core/exceptions/app_exception.dart';
import 'package:trivia_riverpod/features/number_trivia/data/number_trivia_local_data_source.dart';
import 'package:trivia_riverpod/features/number_trivia/domain/number_trivia.dart';

import '../../../fixtures/fixture_reader.dart';

void main() {
  late NumberTriviaLocalDataSource dataSource;

  /// Instead of mocking SharedPreferences we use its built-in in-memory
  /// version. The test then checks what is really stored.
  Future<SharedPreferences> preferencesWith(Map<String, Object> values) {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  group('getLastNumberTrivia', () {
    final tNumberTrivia = NumberTrivia.fromJson(
      json.decode(fixture('trivia_cached.json')) as Map<String, dynamic>,
    );

    test(
      'should return NumberTrivia from SharedPreferences when cached',
      () async {
        final prefs = await preferencesWith({
          cachedNumberTriviaKey: fixture('trivia_cached.json'),
        });
        dataSource = NumberTriviaLocalDataSource(sharedPreferences: prefs);

        final result = await dataSource.getLastNumberTrivia();

        expect(result, tNumberTrivia);
      },
    );

    test(
      'should throw a CacheException when there is no cached value',
      () async {
        final prefs = await preferencesWith({});
        dataSource = NumberTriviaLocalDataSource(sharedPreferences: prefs);

        final call = dataSource.getLastNumberTrivia;

        expect(() => call(), throwsA(isA<CacheException>()));
      },
    );
  });

  group('cacheNumberTrivia', () {
    const tNumberTrivia = NumberTrivia(text: 'test trivia', number: 1);

    test(
      'should store the trivia as a JSON string in SharedPreferences',
      () async {
        final prefs = await preferencesWith({});
        dataSource = NumberTriviaLocalDataSource(sharedPreferences: prefs);

        await dataSource.cacheNumberTrivia(tNumberTrivia);

        expect(
          prefs.getString(cachedNumberTriviaKey),
          json.encode(tNumberTrivia.toJson()),
        );
      },
    );
  });
}
