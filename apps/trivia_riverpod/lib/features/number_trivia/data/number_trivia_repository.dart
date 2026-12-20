import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trivia_riverpod/core/providers/core_providers.dart';

import '../../../core/network/network_info.dart';
import '../domain/number_trivia.dart';
import 'number_trivia_local_data_source.dart';
import 'number_trivia_remote_data_source.dart';




final numberTriviaRepoistoryProvider = Provider<NumberTriviaRepository>((ref) {
  final remoteDataSource = ref.watch(numberTriviaRemoteDataSourceProvider);
  final localDataSource = ref.watch(numberTriviaLocalDataSourceProvider);
  final networkInfo = ref.watch(netWorkInfoProvider);
  return NumberTriviaRepository(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
    networkInfo: networkInfo,
  );
});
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
