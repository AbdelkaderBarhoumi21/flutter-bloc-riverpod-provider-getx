import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:trivia_riverpod/core/providers/core_providers.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/exceptions/app_exception.dart';
import '../domain/number_trivia.dart';

final numberTriviaRemoteDataSourceProvider =
    Provider<NumberTriviaRemoteDataSource>((ref) {
      final client = ref.watch(httpClientProvider);
      return NumberTriviaRemoteDataSource(client: client);
    });

class NumberTriviaRemoteDataSource {
  const NumberTriviaRemoteDataSource({required this.client});

  final http.Client client;

  /// Throws a [ServerException] for every error.
  Future<NumberTrivia> getConcreteNumberTrivia(int number) =>
      _getTriviaFromUrl(ApiConstants.concreteTriviaUrl(number));

  /// Throws a [ServerException] for every error.
  Future<NumberTrivia> getRandomNumberTrivia() =>
      _getTriviaFromUrl(ApiConstants.randomTriviaUrl);

  Future<NumberTrivia> _getTriviaFromUrl(String url) async {
    try {
      final response = await client.get(
        Uri.parse(url),
        headers: const {'Content-Type': 'application/json'},
      );
      if (response.statusCode != 200) {
        throw const ServerException();
      }
      return NumberTrivia.fromJson(
        json.decode(response.body) as Map<String, dynamic>,
      );
    } on ServerException {
      rethrow;
    } catch (_) {
      // Anything else (bad URL, no network, timeout, invalid JSON) is a
      // server problem from the app's point of view.
      throw const ServerException();
    }
  }
}
