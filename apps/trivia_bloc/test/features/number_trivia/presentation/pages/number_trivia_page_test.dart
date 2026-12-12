import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trivia_bloc/features/number_trivia/domain/entities/number_trivia.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/bloc/number_trivia_bloc.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/pages/number_trivia_page.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/widgets/widgets.dart';
import 'package:trivia_bloc/injection_container.dart';

class MockNumberTriviaBloc
    extends MockBloc<NumberTriviaEvent, NumberTriviaState>
    implements NumberTriviaBloc {}

void main() {
  late MockNumberTriviaBloc mockBloc;

  setUp(() {
    mockBloc = MockNumberTriviaBloc();
  });

  Future<void> pumpView(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<NumberTriviaBloc>.value(
          value: mockBloc,
          child: const NumberTriviaView(),
        ),
      ),
    );
  }

  group('NumberTriviaView', () {
    testWidgets('should show "Start searching!" for NumberTriviaEmpty', (
      tester,
    ) async {
      when(() => mockBloc.state).thenReturn(const NumberTriviaEmpty());

      await pumpView(tester);

      expect(find.text('Start searching!'), findsOneWidget);
      expect(find.byType(TriviaControls), findsOneWidget);
    });

    testWidgets('should show LoadingWidget for NumberTriviaLoading', (
      tester,
    ) async {
      when(() => mockBloc.state).thenReturn(const NumberTriviaLoading());

      await pumpView(tester);

      expect(find.byType(LoadingWidget), findsOneWidget);
    });

    testWidgets('should show TriviaDisplay for NumberTriviaLoaded', (
      tester,
    ) async {
      const trivia = NumberTrivia(text: 'test trivia', number: 1);
      when(() => mockBloc.state)
          .thenReturn(const NumberTriviaLoaded(trivia: trivia));

      await pumpView(tester);

      expect(find.byType(TriviaDisplay), findsOneWidget);
      expect(find.text('test trivia'), findsOneWidget);
    });

    testWidgets('should show the error message for NumberTriviaError', (
      tester,
    ) async {
      when(() => mockBloc.state)
          .thenReturn(const NumberTriviaError(message: serverFailureMessage));

      await pumpView(tester);

      expect(find.text(serverFailureMessage), findsOneWidget);
    });

    testWidgets('should rebuild when the bloc emits new states', (
      tester,
    ) async {
      const trivia = NumberTrivia(text: 'streamed trivia', number: 5);
      whenListen(
        mockBloc,
        Stream<NumberTriviaState>.fromIterable(const [
          NumberTriviaLoading(),
          NumberTriviaLoaded(trivia: trivia),
        ]),
        initialState: const NumberTriviaEmpty(),
      );

      await pumpView(tester);
      expect(find.text('Start searching!'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('streamed trivia'), findsOneWidget);
    });
  });

  group('NumberTriviaPage', () {
    tearDown(() => sl.reset());

    testWidgets('should get the bloc from get_it and show the view', (
      tester,
    ) async {
      when(() => mockBloc.state).thenReturn(const NumberTriviaEmpty());
      sl.registerFactory<NumberTriviaBloc>(() => mockBloc);

      await tester.pumpWidget(const MaterialApp(home: NumberTriviaPage()));

      expect(find.byType(NumberTriviaView), findsOneWidget);
      expect(find.text('Start searching!'), findsOneWidget);
    });
  });
}
