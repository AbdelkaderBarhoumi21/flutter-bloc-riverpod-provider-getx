import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trivia_riverpod/core/exceptions/app_exception.dart';
import 'package:trivia_riverpod/features/number_trivia/data/number_trivia_repository.dart';
import 'package:trivia_riverpod/features/number_trivia/domain/number_trivia.dart';
import 'package:trivia_riverpod/features/number_trivia/presentation/notifiers/number_trivia_notifier.dart';

class MockNumberTriviaRepository extends Mock
    implements NumberTriviaRepository {}

void main() {
  late MockNumberTriviaRepository mockRepository;
  late ProviderContainer container;
  late List<AsyncValue<NumberTrivia?>> states;
  const tNumberTrivia = NumberTrivia(text: 'test trivia', number: 1);

  setUp(() {
    mockRepository = MockNumberTriviaRepository();
    container = ProviderContainer(
      overrides: [
        numberTriviaRepoistoryProvider.overrideWithValue(mockRepository),
      ],
    );
    states = [];
    container.listen(
      numberTriviaNotifierProvider,
      (previous, next) => states.add(next),
      fireImmediately: true,
    );
  });

  NumberTriviaNotifier notifier() =>
      container.read(numberTriviaNotifierProvider.notifier);

  final isEmptyData = isA<AsyncData<NumberTrivia?>>().having(
    (s) => s.value,
    'value',
    isNull,
  );
  final isLoading = isA<AsyncLoading<NumberTrivia?>>();
  Matcher isDataWith(NumberTrivia trivia) =>
      isA<AsyncData<NumberTrivia?>>().having((s) => s.value, 'value', trivia);
  Matcher isErrorOf<T>() => isA<AsyncError<NumberTrivia?>>().having(
    (s) => s.error,
    'error',
    isA<T>(),
  );

  test('initial state should be AsyncData(null)', () {
    expect(states, [isEmptyData]);
  });

  group('getTriviaForConcreteNumber', () {
    test('should call the repository with the parsed number', () async {
      when(() => mockRepository.getConcreteNumberTrivia(any()))
          .thenAnswer((_) async => tNumberTrivia);
      await notifier().getConcreteNumberTrivia('1');
      verify(() => mockRepository.getConcreteNumberTrivia(1)).called(1);
    });
    test(
      'should emit AsyncError(InvalidInputException) for invalid input',
      () async {
        await notifier().getConcreteNumberTrivia('A');
        expect(states, [isEmptyData, isErrorOf<InvalidInputException>()]);
      },
    );

    test(
      'should emit [loading,data] when the data is gotten succesfully',
      () async {
        when(() => mockRepository.getConcreteNumberTrivia(any()))
            .thenAnswer((_) async => tNumberTrivia);
        await notifier().getConcreteNumberTrivia('1');
        expect(states, [isEmptyData, isLoading, isDataWith(tNumberTrivia)]);
      },
    );

    test('should emit [loading ,error] when there is no cache', () async {
      when(() => mockRepository.getConcreteNumberTrivia(any()))
          .thenThrow(const CacheException());

      await notifier().getConcreteNumberTrivia('1');
      expect(states, [isEmptyData, isLoading, isErrorOf<CacheException>()]);
    });
  });
  group('getTriviaForRandomNumber', () {
    test(
      'should emit [loading, data] when data is gotten successfully',
      () async {
        when(() => mockRepository.getRandomNumberTrivia())
            .thenAnswer((_) async => tNumberTrivia);

        await notifier().getTriviaForRandomNumber();

        verify(() => mockRepository.getRandomNumberTrivia()).called(1);
        expect(states, [isEmptyData, isLoading, isDataWith(tNumberTrivia)]);
      },
    );

    test('should emit [loading, error] when the server fails', () async {
      when(() => mockRepository.getRandomNumberTrivia())
          .thenThrow(const ServerException());

      await notifier().getTriviaForRandomNumber();

      expect(states, [isEmptyData, isLoading, isErrorOf<ServerException>()]);
    });
  });
}
