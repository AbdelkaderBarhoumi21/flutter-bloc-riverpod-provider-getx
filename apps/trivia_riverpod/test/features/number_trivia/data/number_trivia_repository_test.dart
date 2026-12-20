import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trivia_riverpod/core/exceptions/app_exception.dart';
import 'package:trivia_riverpod/core/network/network_info.dart';
import 'package:trivia_riverpod/features/number_trivia/data/number_trivia_local_data_source.dart';
import 'package:trivia_riverpod/features/number_trivia/data/number_trivia_remote_data_source.dart';
import 'package:trivia_riverpod/features/number_trivia/data/number_trivia_repository.dart';
import 'package:trivia_riverpod/features/number_trivia/domain/number_trivia.dart';

class MockRemoteDataSource extends Mock
    implements NumberTriviaRemoteDataSource {}

class MockLocalDataSource extends Mock implements NumberTriviaLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late NumberTriviaRepository repository;
  late MockRemoteDataSource mockRemoteDataSource;
  late MockLocalDataSource mockLocalDataSource;
  late MockNetworkInfo mockNetworkInfo;

  setUpAll(() {
    registerFallbackValue(const NumberTrivia(text: 'fallback', number: 0));
  });

  setUp(() {
    mockRemoteDataSource = MockRemoteDataSource();
    mockLocalDataSource = MockLocalDataSource();
    mockNetworkInfo = MockNetworkInfo();
    repository = NumberTriviaRepository(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
      networkInfo: mockNetworkInfo,
    );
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
    const tNumberTrivia = NumberTrivia(text: 'test trivia', number: tNumber);

    test('should check if the device is online', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemoteDataSource.getConcreteNumberTrivia(any()))
          .thenAnswer((_) async => tNumberTrivia);

      await repository.getConcreteNumberTrivia(tNumber);

      verify(() => mockNetworkInfo.isConnected).called(1);
    });

    runTestsOnline(() {
      test('should return remote data when the remote call succeeds', () async {
        when(() => mockRemoteDataSource.getConcreteNumberTrivia(any()))
            .thenAnswer((_) async => tNumberTrivia);

        final result = await repository.getConcreteNumberTrivia(tNumber);

        verify(() => mockRemoteDataSource.getConcreteNumberTrivia(tNumber));
        expect(result, tNumberTrivia);
      });

      test(
        'should cache the data locally when the remote call succeeds',
        () async {
          when(() => mockRemoteDataSource.getConcreteNumberTrivia(any()))
              .thenAnswer((_) async => tNumberTrivia);

          await repository.getConcreteNumberTrivia(tNumber);

          verify(() => mockLocalDataSource.cacheNumberTrivia(tNumberTrivia))
              .called(1);
        },
      );

      test(
        'should throw ServerException and not cache when the call fails',
        () async {
          when(() => mockRemoteDataSource.getConcreteNumberTrivia(any()))
              .thenThrow(const ServerException());

          await expectLater(
            repository.getConcreteNumberTrivia(tNumber),
            throwsA(isA<ServerException>()),
          );
          verifyNever(() => mockLocalDataSource.cacheNumberTrivia(any()));
        },
      );
    });

    runTestsOffline(() {
      test('should return the last cached data when it is present', () async {
        when(() => mockLocalDataSource.getLastNumberTrivia())
            .thenAnswer((_) async => tNumberTrivia);

        final result = await repository.getConcreteNumberTrivia(tNumber);

        verifyZeroInteractions(mockRemoteDataSource);
        expect(result, tNumberTrivia);
      });

      test('should throw CacheException when no data is cached', () async {
        when(() => mockLocalDataSource.getLastNumberTrivia())
            .thenThrow(const CacheException());

        await expectLater(
          repository.getConcreteNumberTrivia(tNumber),
          throwsA(isA<CacheException>()),
        );
        verifyZeroInteractions(mockRemoteDataSource);
      });
    });
  });

  group('getRandomNumberTrivia', () {
    const tNumberTrivia = NumberTrivia(text: 'test trivia', number: 123);

    runTestsOnline(() {
      test('should return remote data and cache it', () async {
        when(() => mockRemoteDataSource.getRandomNumberTrivia())
            .thenAnswer((_) async => tNumberTrivia);

        final result = await repository.getRandomNumberTrivia();

        expect(result, tNumberTrivia);
        verify(() => mockLocalDataSource.cacheNumberTrivia(tNumberTrivia))
            .called(1);
      });

      test('should throw ServerException when the remote call fails', () async {
        when(() => mockRemoteDataSource.getRandomNumberTrivia())
            .thenThrow(const ServerException());

        await expectLater(
          repository.getRandomNumberTrivia(),
          throwsA(isA<ServerException>()),
        );
      });
    });

    runTestsOffline(() {
      test('should return the last cached data when it is present', () async {
        when(() => mockLocalDataSource.getLastNumberTrivia())
            .thenAnswer((_) async => tNumberTrivia);

        final result = await repository.getRandomNumberTrivia();

        verifyZeroInteractions(mockRemoteDataSource);
        expect(result, tNumberTrivia);
      });

      test('should throw CacheException when no data is cached', () async {
        when(() => mockLocalDataSource.getLastNumberTrivia())
            .thenThrow(const CacheException());

        await expectLater(
          repository.getRandomNumberTrivia(),
          throwsA(isA<CacheException>()),
        );
      });
    });
  });
}
