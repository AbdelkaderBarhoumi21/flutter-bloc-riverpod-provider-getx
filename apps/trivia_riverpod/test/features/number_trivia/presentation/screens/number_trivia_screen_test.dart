import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trivia_riverpod/core/exceptions/app_exception.dart';
import 'package:trivia_riverpod/features/number_trivia/data/number_trivia_repository.dart';
import 'package:trivia_riverpod/features/number_trivia/domain/number_trivia.dart';
import 'package:trivia_riverpod/features/number_trivia/presentation/screens/number_trivia_screen.dart';
import 'package:trivia_riverpod/features/number_trivia/presentation/widgets/widgets.dart';

class MockNumberTriviaRepository extends Mock
    implements NumberTriviaRepository {}

void main() {
  late MockNumberTriviaRepository mockRepository;

  setUp(() {
    mockRepository = MockNumberTriviaRepository();
  });

  /// Real notifier + mocked repository: we test the screen and the
  /// notifier together, and only fake the data layer.
  Future<void> pumpScreen(WidgetTester tester) {
    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          numberTriviaRepoistoryProvider.overrideWithValue(mockRepository),
        ],
        child: const MaterialApp(home: NumberTriviaScreen()),
      ),
    );
  }

  testWidgets('should show "Start searching!" at first', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Start searching!'), findsOneWidget);
    expect(find.byType(TriviaControls), findsOneWidget);
  });

  testWidgets('should show LoadingWidget, then TriviaDisplay on success', (
    tester,
  ) async {
    // A Completer lets the test decide WHEN the repository answers.
    final completer = Completer<NumberTrivia>();
    when(
      () => mockRepository.getConcreteNumberTrivia(any()),
    ).thenAnswer((_) => completer.future);
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextField), '1');
    await tester.tap(find.text('Search'));
    await tester.pump();
    expect(find.byType(LoadingWidget), findsOneWidget);

    completer.complete(const NumberTrivia(text: 'test trivia', number: 1));
    await tester.pump();
    expect(find.byType(TriviaDisplay), findsOneWidget);
    expect(find.text('test trivia'), findsOneWidget);
  });

  testWidgets('should show the error message when the repository throws', (
    tester,
  ) async {
    when(
      () => mockRepository.getRandomNumberTrivia(),
    ).thenThrow(const ServerException());
    await pumpScreen(tester);

    await tester.tap(find.text('Get random trivia'));
    await tester.pump();

    expect(find.text('Server Failure'), findsOneWidget);
  });

  testWidgets('should show the invalid input message for bad input', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.text('Search'));
    await tester.pump();

    expect(find.text(const InvalidInputException().message), findsOneWidget);
  });
}
