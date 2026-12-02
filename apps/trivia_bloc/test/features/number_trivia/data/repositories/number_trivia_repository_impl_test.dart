import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trivia_bloc/core/error/exceptions.dart';
import 'package:trivia_bloc/core/error/failure.dart';
import 'package:trivia_bloc/core/network/network_info.dart';
import 'package:trivia_bloc/features/number_trivia/data/datasources/number_trivia_local_data_source.dart';
import 'package:trivia_bloc/features/number_trivia/data/datasources/number_trivia_remote_data_source.dart';
import 'package:trivia_bloc/features/number_trivia/data/models/number_trivia_model.dart';
import 'package:trivia_bloc/features/number_trivia/data/repositories/number_trivia_repository_impl.dart';
import 'package:trivia_bloc/features/number_trivia/domain/entities/number_trivia.dart';

class MockRemoteDataSource extends Mock
    implements NumberTriviaRemoteDataSource {}

class MockLocalDataSource extends Mock implements NumberTriviaLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late NumberTriviaRepositoryImpl repository;
  late MockRemoteDataSource mockRemoteDataSource;
  late MockLocalDataSource mockLocalDataSource;
  late MockNetworkInfo mockNetworkInfo;

  setUpAll(() {
    registerFallbackValue(const NumberTriviaModel(text: 'fallback', number: 0));
  });

  setUp(() {
    mockRemoteDataSource = MockRemoteDataSource();
    mockLocalDataSource = MockLocalDataSource();
    mockNetworkInfo = MockNetworkInfo();
    repository = NumberTriviaRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
      networkInfo: mockNetworkInfo,
    );
    // Caching succeeds by default.
    when(() => mockLocalDataSource.cacheNumberTrivia(any()))
        .thenAnswer((_) async {});
  });

  void runTestsOnline(void Function() body) {
    group('device is online', () {
      setUp(() {
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      });
      body();
    });
  }

  void runTestsOffline(void Function() body) {
    group('device is offline', () {
      setUp(() {
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      });
      body();
    });
  }

  group('getConcreteNumberTrivia', () {
    const tNumber = 1;
    const tNumberTriviaModel = NumberTriviaModel(
      text: 'test trivia',
      number: tNumber,
    );
    const NumberTrivia tNumberTrivia = tNumberTriviaModel;

    test('should check if the device is online', () async {
      // arrange
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemoteDataSource.getConcreteNumberTrivia(any()))
          .thenAnswer((_) async => tNumberTriviaModel);
      // act
      await repository.getConcreteNumberTrivia(tNumber);
      // assert
      verify(() => mockNetworkInfo.isConnected).called(1);
    });

    runTestsOnline(() {
      test('should return remote data when the remote call succeeds', () async {
        when(() => mockRemoteDataSource.getConcreteNumberTrivia(any()))
            .thenAnswer((_) async => tNumberTriviaModel);

        final result = await repository.getConcreteNumberTrivia(tNumber);

        verify(() => mockRemoteDataSource.getConcreteNumberTrivia(tNumber));
        expect(result, const Right<Failure, NumberTrivia>(tNumberTrivia));
      });

      test(
        'should cache the data locally when the remote call succeeds',
        () async {
          when(() => mockRemoteDataSource.getConcreteNumberTrivia(any()))
              .thenAnswer((_) async => tNumberTriviaModel);

          await repository.getConcreteNumberTrivia(tNumber);

          verify(
            () => mockLocalDataSource.cacheNumberTrivia(tNumberTriviaModel),
          ).called(1);
        },
      );

      test('should return ServerFailure when the remote call fails', () async {
        when(() => mockRemoteDataSource.getConcreteNumberTrivia(any()))
            .thenThrow(ServerException());

        final result = await repository.getConcreteNumberTrivia(tNumber);

        verifyNever(() => mockLocalDataSource.cacheNumberTrivia(any()));
        expect(result, const Left<Failure, NumberTrivia>(ServerFailure()));
      });
    });

    runTestsOffline(() {
      test('should return the last cached data when it is present', () async {
        when(() => mockLocalDataSource.getLastNumberTrivia())
            .thenAnswer((_) async => tNumberTriviaModel);

        final result = await repository.getConcreteNumberTrivia(tNumber);

        verifyZeroInteractions(mockRemoteDataSource);
        verify(() => mockLocalDataSource.getLastNumberTrivia()).called(1);
        expect(result, const Right<Failure, NumberTrivia>(tNumberTrivia));
      });

      test('should return CacheFailure when no data is cached', () async {
        when(() => mockLocalDataSource.getLastNumberTrivia())
            .thenThrow(CacheException());

        final result = await repository.getConcreteNumberTrivia(tNumber);

        verifyZeroInteractions(mockRemoteDataSource);
        expect(result, const Left<Failure, NumberTrivia>(CacheFailure()));
      });
    });
  });

  group('getRandomNumberTrivia', () {
    const tNumberTriviaModel = NumberTriviaModel(
      text: 'test trivia',
      number: 123,
    );
    const NumberTrivia tNumberTrivia = tNumberTriviaModel;

    test('should check if the device is online', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemoteDataSource.getRandomNumberTrivia())
          .thenAnswer((_) async => tNumberTriviaModel);

      await repository.getRandomNumberTrivia();

      verify(() => mockNetworkInfo.isConnected).called(1);
    });

    runTestsOnline(() {
      test('should return remote data when the remote call succeeds', () async {
        when(() => mockRemoteDataSource.getRandomNumberTrivia())
            .thenAnswer((_) async => tNumberTriviaModel);

        final result = await repository.getRandomNumberTrivia();

        verify(() => mockRemoteDataSource.getRandomNumberTrivia());
        expect(result, const Right<Failure, NumberTrivia>(tNumberTrivia));
      });

      test(
        'should cache the data locally when the remote call succeeds',
        () async {
          when(() => mockRemoteDataSource.getRandomNumberTrivia())
              .thenAnswer((_) async => tNumberTriviaModel);

          await repository.getRandomNumberTrivia();

          verify(
            () => mockLocalDataSource.cacheNumberTrivia(tNumberTriviaModel),
          ).called(1);
        },
      );

      test('should return ServerFailure when the remote call fails', () async {
        when(() => mockRemoteDataSource.getRandomNumberTrivia())
            .thenThrow(ServerException());

        final result = await repository.getRandomNumberTrivia();

        verifyNever(() => mockLocalDataSource.cacheNumberTrivia(any()));
        expect(result, const Left<Failure, NumberTrivia>(ServerFailure()));
      });
    });

    runTestsOffline(() {
      test('should return the last cached data when it is present', () async {
        when(() => mockLocalDataSource.getLastNumberTrivia())
            .thenAnswer((_) async => tNumberTriviaModel);

        final result = await repository.getRandomNumberTrivia();

        verifyZeroInteractions(mockRemoteDataSource);
        expect(result, const Right<Failure, NumberTrivia>(tNumberTrivia));
      });

      test('should return CacheFailure when no data is cached', () async {
        when(() => mockLocalDataSource.getLastNumberTrivia())
            .thenThrow(CacheException());

        final result = await repository.getRandomNumberTrivia();

        verifyZeroInteractions(mockRemoteDataSource);
        expect(result, const Left<Failure, NumberTrivia>(CacheFailure()));
      });
    });
  });
}
