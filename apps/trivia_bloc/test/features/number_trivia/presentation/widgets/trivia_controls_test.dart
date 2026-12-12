import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/bloc/number_trivia_bloc.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/widgets/trivia_controls.dart';

class MockNumberTriviaBloc
    extends MockBloc<NumberTriviaEvent, NumberTriviaState>
    implements NumberTriviaBloc {}

void main() {
  late MockNumberTriviaBloc mockNumberTriviaBloc;
  setUp(() {
    mockNumberTriviaBloc = MockNumberTriviaBloc();
    when(() => mockNumberTriviaBloc.state).thenReturn(NumberTriviaEmpty());
  });

  Future<void> pumpControls(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<NumberTriviaBloc>.value(
            value: mockNumberTriviaBloc,
            child: const TriviaControls(),
          ),
        ),
      ),
    );
  }

  testWidgets('should add GetTriviaForConcreteNumber when search is tapped', (
    tester,
  ) async {
    // arrange
    await pumpControls(tester);
    // act
    await tester.enterText(find.byType(TextField), '42');
    await tester.tap(find.text('Search'));
    await tester.pump();
    // assert
    verify(
      () => mockNumberTriviaBloc.add(GetTriviaForConcreteNumberEvent('42')),
    ).called(1);
  });
  testWidgets('should clear the text field after search', (tester) async {
    // arrange
    await pumpControls(tester);
    // act
    await tester.enterText(find.byType(TextField), '42');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    // assert
    verify(
      () => mockNumberTriviaBloc.add(GetTriviaForConcreteNumberEvent('42')),
    ).called(1);
  });

  testWidgets('should call GetRandomTrivia when random button is tapped', (
    tester,
  ) async {
    await pumpControls(tester);
    await tester.tap(find.text('Get random trivia'));
    await tester.pump();
    verify(
      () => mockNumberTriviaBloc.add(const GetTriviaForRandomNumberEvent()),
    ).called(1);
  });
}
