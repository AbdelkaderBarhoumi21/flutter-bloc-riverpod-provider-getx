import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trivia_bloc/core/error/exceptions.dart';
import 'package:trivia_bloc/features/number_trivia/data/datasources/number_trivia_local_data_source.dart';
import 'package:trivia_bloc/features/number_trivia/data/models/number_trivia_model.dart';

import '../../../../fixtures/fixture_reader.dart';

void main() {
  late NumberTriviaLocalDataSourceImpl dataSource;

  /// Instead of mocking SharedPreferences we use its built-in in-memory
  /// version. The test then checks what is really stored.
  Future<SharedPreferences> preferencesWith(Map<String, Object> values) {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  group('getLastNumberTrivia', () {
    final tNumberTriviaModel = NumberTriviaModel.fromJson(
      json.decode(fixture('trivia_cached.json')) as Map<String, dynamic>,
    );

    test(
      'should return NumberTriviaModel from sharedPreferences when cached',
      () async {
        // arrange
        final prefs = await preferencesWith({
          cachedNumberTriviaKey: fixture('trivia_cached.json'),
        });

        dataSource = NumberTriviaLocalDataSourceImpl(sharedPreferences: prefs);
        // act
        final result = await dataSource.getLastNumberTrivia();
        // assert
        expect(result, tNumberTriviaModel);
      },
    );

    test('should throw cache exception when there is no cached data', () async {
      //arrange
      final prefs = await preferencesWith({});
      dataSource = NumberTriviaLocalDataSourceImpl(sharedPreferences: prefs);
      // act
      final call = dataSource.getLastNumberTrivia();

      // assert
      expect(() => call, throwsA(isA<CacheException>()));
    });
  });
  group('cacheNumberTrivia', () {
    const tNumberTriviaModel = NumberTriviaModel(
      text: 'test trivia',
      number: 1,
    );

    test(
      'should store the trivia as a JSON string in SharedPreferences',
      () async {
        // arrange
        final prefs = await preferencesWith({});
        dataSource = NumberTriviaLocalDataSourceImpl(sharedPreferences: prefs);
        // act
        await dataSource.cacheNumberTrivia(tNumberTriviaModel);
        // assert
        final expectedJsonString = json.encode(tNumberTriviaModel.toJson());
        expect(prefs.getString(cachedNumberTriviaKey), expectedJsonString);
      },
    );
  });
}
