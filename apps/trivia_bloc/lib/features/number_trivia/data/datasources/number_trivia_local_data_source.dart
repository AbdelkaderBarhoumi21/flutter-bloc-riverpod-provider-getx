import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:trivia_bloc/core/error/exceptions.dart';
import 'package:trivia_bloc/features/number_trivia/data/models/number_trivia_model.dart';

const cachedNumberTriviaKey = 'CACHED_NUMBER_TRIVIA';

abstract interface class NumberTriviaLocalDataSource {
  /// Returns the [NumberTriviaModel] cached the last time the device was
  /// online.
  ///
  /// Throws a [CacheException] if nothing is cached.
  Future<NumberTriviaModel> getLastNumberTrivia();
  Future<void> cacheNumberTrivia(NumberTriviaModel triviaToCache);
}

class NumberTriviaLocalDataSourceImpl implements NumberTriviaLocalDataSource {
  const NumberTriviaLocalDataSourceImpl({required this.sharedPreferences});
  @override
  Future<NumberTriviaModel> getLastNumberTrivia() async {
    final jsonString = sharedPreferences.getString(cachedNumberTriviaKey);
    if (jsonString == null) {
      throw CacheException();
    }
    return NumberTriviaModel.fromJson(
      json.decode(jsonString) as Map<String, dynamic>,
    );
  }

  final SharedPreferences sharedPreferences;
  @override
  Future<void> cacheNumberTrivia(NumberTriviaModel triviaToCache) async {
    await sharedPreferences.setString(
      cachedNumberTriviaKey,
      json.encode(triviaToCache.toJson()),
    );
  }
}
