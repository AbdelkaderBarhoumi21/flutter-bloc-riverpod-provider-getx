import 'package:dartz/dartz.dart';
import 'package:trivia_bloc/core/error/exceptions.dart';
import 'package:trivia_bloc/core/error/failure.dart';
import 'package:trivia_bloc/core/network/network_info.dart';
import 'package:trivia_bloc/features/number_trivia/data/datasources/number_trivia_local_data_source.dart';
import 'package:trivia_bloc/features/number_trivia/data/datasources/number_trivia_remote_data_source.dart';
import 'package:trivia_bloc/features/number_trivia/data/models/number_trivia_model.dart';
import 'package:trivia_bloc/features/number_trivia/domain/entities/number_trivia.dart';
import 'package:trivia_bloc/features/number_trivia/domain/repositories/number_trivia_repository.dart';

/// The leading `_` keeps this type private to this file.
typedef _ConcreteOrRandomChooser = Future<NumberTriviaModel> Function();

class NumberTriviaRepositoryImpl implements NumberTriviaRepository {
  const NumberTriviaRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });
  final NumberTriviaRemoteDataSource remoteDataSource;
  final NumberTriviaLocalDataSource localDataSource;
  final NetworkInfo networkInfo;
  @override
  Future<Either<Failure, NumberTrivia>> getConcreteNumberTrivia(int number) =>
      _getTrivia(() => remoteDataSource.getConcreteNumberTrivia(number));
  @override
  Future<Either<Failure, NumberTrivia>> getRandomNumberTrivia() =>
      _getTrivia(remoteDataSource.getRandomNumberTrivia);

  /// Online: fetch from the API and cache the result.
  /// Offline: return the last cached trivia.
  Future<Either<Failure, NumberTrivia>> _getTrivia(
    _ConcreteOrRandomChooser getConcreteOrRandom,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteTrivia = await getConcreteOrRandom();
        await localDataSource.cacheNumberTrivia(remoteTrivia);
        return Right(remoteTrivia);
      } on ServerException {
        return const Left(ServerFailure());
      }
    }

    try {
      final localTrivia = await localDataSource.getLastNumberTrivia();
      return Right(localTrivia);
    } on CacheException {
      return const Left(CacheFailure());
    }
  }
}
