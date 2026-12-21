import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trivia_riverpod/core/exceptions/app_exception.dart';
import 'package:trivia_riverpod/core/utils/input_converter.dart';
import 'package:trivia_riverpod/features/number_trivia/data/number_trivia_repository.dart';
import 'package:trivia_riverpod/features/number_trivia/domain/number_trivia.dart';

/// `autoDispose`: the controller is destroyed when no widget watches it.
final numberTriviaNotifierProvider =
    AsyncNotifierProvider.autoDispose<NumberTriviaNotifier, NumberTrivia?>(
      NumberTriviaNotifier.new,
    );

/// State is `AsyncValue<NumberTrivia?>`:
/// - `AsyncData(null)`   -> nothing searched yet ("Start searching!")
/// - `AsyncLoading()`    -> request running
/// - `AsyncData(trivia)` -> show the trivia
/// - `AsyncError(e)`     -> show `errorMessageFor(e)`
class NumberTriviaNotifier extends AsyncNotifier<NumberTrivia?> {
  @override
  FutureOr<NumberTrivia?> build() {
    // TODO: implement build
    throw UnimplementedError();
  }

  Future<void> getConcreteNumberTrivia(String input) async {
    final int number;

    try {
      number = stringToUnsignedInteger(input);
    } on InvalidInputException catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return;
    }
    final repository = ref.read(numberTriviaRepoistoryProvider);
    await _load(() => repository.getConcreteNumberTrivia(number));
  }

  Future<void> getTriviaForRandomNumber() async {
    final repository = ref.read(numberTriviaRepoistoryProvider);
    await _load(() => repository.getRandomNumberTrivia());
  }

  Future<void> _load(Future<NumberTrivia> Function() fetch) async {
    state = const AsyncLoading();
    // guard = try/catch that returns AsyncData on success, AsyncError on error.

    final result = await AsyncValue.guard<NumberTrivia?>(fetch);
    // The screen may have closed while we waited.
    if (!ref.mounted) return;
    state = result;
  }
}
