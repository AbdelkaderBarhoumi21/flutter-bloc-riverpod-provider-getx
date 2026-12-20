import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/exceptions/app_exception.dart';
import '../domain/number_trivia.dart';

const cachedNumberTriviaKey = 'CACHED_NUMBER_TRIVIA';

// TODO(riverpod): write `numberTriviaLocalDataSourceProvider` here by hand
// (docs/state_management_guides/02_riverpod_architecture.md, Step 9).

class NumberTriviaLocalDataSource {
  const NumberTriviaLocalDataSource({required this.sharedPreferences});

  final SharedPreferences sharedPreferences;

  /// Throws a [CacheException] if nothing is cached.
  Future<NumberTrivia> getLastNumberTrivia() async {
    final jsonString = sharedPreferences.getString(cachedNumberTriviaKey);
    if (jsonString == null) {
      throw const CacheException();
    }
    return NumberTrivia.fromJson(
      json.decode(jsonString) as Map<String, dynamic>,
    );
  }

  Future<void> cacheNumberTrivia(NumberTrivia triviaToCache) async {
    await sharedPreferences.setString(
      cachedNumberTriviaKey,
      json.encode(triviaToCache.toJson()),
    );
  }
}
