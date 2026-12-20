import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trivia_riverpod/core/providers/core_providers.dart';

import '../../../core/exceptions/app_exception.dart';
import '../domain/number_trivia.dart';

const cachedNumberTriviaKey = 'CACHED_NUMBER_TRIVIA';

final numberTriviaLocalDataSourceProvider =
    Provider<NumberTriviaLocalDataSource>((ref) {
      final sharedPreferences = ref.watch(sharedPreferencesProvider);
      return NumberTriviaLocalDataSource(sharedPreferences: sharedPreferences);
    });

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
