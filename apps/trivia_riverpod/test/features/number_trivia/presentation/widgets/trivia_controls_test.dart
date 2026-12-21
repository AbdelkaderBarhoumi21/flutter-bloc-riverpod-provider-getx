import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trivia_riverpod/features/number_trivia/domain/number_trivia.dart';
import 'package:trivia_riverpod/features/number_trivia/presentation/notifiers/number_trivia_notifier.dart';
import 'package:trivia_riverpod/features/number_trivia/presentation/widgets/trivia_controls.dart';

/// A fake controller that only records which methods was called
class FakeNumberTriviaNotifier extends NumberTriviaNotifier {
  final calls = <String>[];
  @override
  FutureOr<NumberTrivia?> build() => null;
  @override
  Future<void> getConcreteNumberTrivia(String input) async =>
      calls.add('getConcreteNumberTrivia($input)');
  @override
  Future<void> getTriviaForRandomNumber() async =>
      calls.add('getTriviaForRandomNumber()');
}

void main() {
  late FakeNumberTriviaNotifier fakeNotifier;
  Future<void> pumpControlls(WidgetTester tester) {
    fakeNotifier = FakeNumberTriviaNotifier();
    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          numberTriviaNotifierProvider.overrideWith(() => fakeNotifier),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, child) {
                ref.watch(numberTriviaNotifierProvider);
                return child!;
              },
              child: const TriviaControls(),
            ),
          ),
        ),
      ),
    );
  }
}
