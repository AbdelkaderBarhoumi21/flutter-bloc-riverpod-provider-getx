import '../../../core/network/network_info.dart';
import '../domain/number_trivia.dart';
import 'number_trivia_local_data_source.dart';
import 'number_trivia_remote_data_source.dart';

// TODO(riverpod): write `numberTriviaRepositoryProvider` here by hand
// (docs/state_management_guides/02_riverpod_architecture.md, Step 10).

/// Online: fetch from the API and cache the result.
/// Offline: return the last cached trivia.
///
/// Errors are not wrapped in Either: the repository lets the typed
/// [AppException]s through, and the controller turns them into AsyncError.
class NumberTriviaRepository {
  const NumberTriviaRepository({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  final NumberTriviaRemoteDataSource remoteDataSource;
  final NumberTriviaLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  Future<NumberTrivia> getConcreteNumberTrivia(int number) {
    return _getTrivia(() => remoteDataSource.getConcreteNumberTrivia(number));
  }

  Future<NumberTrivia> getRandomNumberTrivia() {
    return _getTrivia(remoteDataSource.getRandomNumberTrivia);
  }

  Future<NumberTrivia> _getTrivia(
    Future<NumberTrivia> Function() getConcreteOrRandom,
  ) async {
    if (await networkInfo.isConnected) {
      final remoteTrivia = await getConcreteOrRandom();
      await localDataSource.cacheNumberTrivia(remoteTrivia);
      return remoteTrivia;
    }
    return localDataSource.getLastNumberTrivia();
  }
}
