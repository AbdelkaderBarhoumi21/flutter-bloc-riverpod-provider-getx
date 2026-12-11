import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trivia_bloc/core/error/failure.dart';
import 'package:trivia_bloc/core/usecases/usecase.dart';
import 'package:trivia_bloc/core/utils/input_converter.dart';
import 'package:trivia_bloc/features/number_trivia/domain/entities/number_trivia.dart';
import 'package:trivia_bloc/features/number_trivia/domain/usecases/get_concrete_number_trivia.dart';
import 'package:trivia_bloc/features/number_trivia/domain/usecases/get_random_number_trivia.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/bloc/number_trivia_bloc.dart';

class MockGetConcreteNumberTrivia extends Mock
    implements GetConcreteNumberTrivia {}

class MockGetRandomNumberTrivia extends Mock implements GetRandomNumberTrivia {}

class MockInputConverter extends Mock implements InputConverter {}

void main() {
  late MockGetConcreteNumberTrivia mockGetConcreteNumberTrivia;
  late MockGetRandomNumberTrivia mockGetRandomNumberTrivia;
  late MockInputConverter mockInputConverter;

  setUpAll(() {
    registerFallbackValue(const NumberTriviaParams(number: 1));
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    mockGetRandomNumberTrivia = MockGetRandomNumberTrivia();
    mockGetConcreteNumberTrivia = MockGetConcreteNumberTrivia();
    mockInputConverter = MockInputConverter();
  });

  NumberTriviaBloc buildBloc() => NumberTriviaBloc(
    getConcreteNumberTrivia: mockGetConcreteNumberTrivia,
    getRandomNumberTrivia: mockGetRandomNumberTrivia,
    inputConverter: mockInputConverter,
  );

  test('Initial state should be NumberTriviaEmpty', () {
    expect(buildBloc().state, const NumberTriviaEmpty());
  });

  group('GetTriviaForConcreteNumber', () {
    const tNumberString = '1';
    const tNumberParsed = 1;
    const tNumberTrivia = NumberTrivia(text: 'test trivia', number: 1);
    void setUpInputConverterSuccess() {
      when(() => mockInputConverter.stringToUnsignedInteger(any()))
          .thenReturn(const Right(tNumberParsed));
    }

    blocTest(
      'Should call input converter to validate abd convert the string',
      setUp: () {
        setUpInputConverterSuccess();
        when(() => mockGetConcreteNumberTrivia(any()))
            .thenAnswer((_) async => const Right(tNumberTrivia));
      },
      act: (bloc) =>
          bloc.add(const GetTriviaForConcreteNumberEvent(tNumberString)),
      verify: (_) {
        verify(() => mockInputConverter.stringToUnsignedInteger(tNumberString))
            .called(1);
      },
      build: buildBloc,
    );

    blocTest(
      'Should emit error when the inpunt is invalid',
      setUp: () {
        when(() => mockInputConverter.stringToUnsignedInteger(any()))
            .thenReturn(const Left(InvalidInputFailure()));
      },
      act: (bloc) => bloc.add(const GetTriviaForConcreteNumberEvent("abc")),
      expect: () => [
        const NumberTriviaError(message: invalidInputFailureMessage),
      ],
      verify: (_) => verifyZeroInteractions(mockGetConcreteNumberTrivia),
      build: buildBloc,
    );
    blocTest(
      'should return data from the concrete usecase',
      setUp: () {
        setUpInputConverterSuccess();
        when(() => mockGetConcreteNumberTrivia(any()))
            .thenAnswer((_) async => const Right(tNumberTrivia));
      },
      act: (bloc) =>
          bloc.add(const GetTriviaForConcreteNumberEvent(tNumberString)),
      verify: (_) {
        verify(
          () => mockGetConcreteNumberTrivia(
            const NumberTriviaParams(number: tNumberParsed),
          ),
        ).called(1);
      },
      build: buildBloc,
    );
    blocTest<NumberTriviaBloc, NumberTriviaState>(
      'should emit [Loading, Error] when getting data fails on the server',
      setUp: () {
        setUpInputConverterSuccess();
        when(() => mockGetConcreteNumberTrivia(any()))
            .thenAnswer((_) async => const Left(ServerFailure()));
      },
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const GetTriviaForConcreteNumberEvent(tNumberString)),
      expect: () => const [
        NumberTriviaLoading(),
        NumberTriviaError(message: serverFailureMessage),
      ],
    );
    blocTest<NumberTriviaBloc, NumberTriviaState>(
      'should emit [Loading, Error] with the cache message for a CacheFailure',
      setUp: () {
        setUpInputConverterSuccess();
        when(() => mockGetConcreteNumberTrivia(any()))
            .thenAnswer((_) async => const Left(CacheFailure()));
      },
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const GetTriviaForConcreteNumberEvent(tNumberString)),
      expect: () => const [
        NumberTriviaLoading(),
        NumberTriviaError(message: cacheFailureMessage),
      ],
    );
  });
  group('GetTriviaForRandomNumber', () {
    const tNumberTrivia = NumberTrivia(text: 'test trivia', number: 1);

    blocTest<NumberTriviaBloc, NumberTriviaState>(
      'should get data from the random use case',
      setUp: () {
        when(() => mockGetRandomNumberTrivia(any()))
            .thenAnswer((_) async => const Right(tNumberTrivia));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const GetTriviaForRandomNumberEvent()),
      verify: (_) {
        verify(() => mockGetRandomNumberTrivia(const NoParams())).called(1);
      },
    );

    blocTest<NumberTriviaBloc, NumberTriviaState>(
      'should emit [Loading, Loaded] when data is gotten successfully',
      setUp: () {
        when(() => mockGetRandomNumberTrivia(any()))
            .thenAnswer((_) async => const Right(tNumberTrivia));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const GetTriviaForRandomNumberEvent()),
      expect: () => const [
        NumberTriviaLoading(),
        NumberTriviaLoaded(trivia: tNumberTrivia),
      ],
    );

    blocTest<NumberTriviaBloc, NumberTriviaState>(
      'should emit [Loading, Error] when getting data fails on the server',
      setUp: () {
        when(() => mockGetRandomNumberTrivia(any()))
            .thenAnswer((_) async => const Left(ServerFailure()));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const GetTriviaForRandomNumberEvent()),
      expect: () => const [
        NumberTriviaLoading(),
        NumberTriviaError(message: serverFailureMessage),
      ],
    );

    blocTest<NumberTriviaBloc, NumberTriviaState>(
      'should emit [Loading, Error] with the cache message for a CacheFailure',
      setUp: () {
        when(() => mockGetRandomNumberTrivia(any()))
            .thenAnswer((_) async => const Left(CacheFailure()));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const GetTriviaForRandomNumberEvent()),
      expect: () => const [
        NumberTriviaLoading(),
        NumberTriviaError(message: cacheFailureMessage),
      ],
    );
  });
}
