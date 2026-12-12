import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trivia_bloc/core/network/network_info.dart';
import 'package:trivia_bloc/core/utils/input_converter.dart';
import 'package:trivia_bloc/features/number_trivia/data/datasources/number_trivia_local_data_source.dart';
import 'package:trivia_bloc/features/number_trivia/data/datasources/number_trivia_remote_data_source.dart';
import 'package:trivia_bloc/features/number_trivia/data/repositories/number_trivia_repository_impl.dart';
import 'package:trivia_bloc/features/number_trivia/domain/repositories/number_trivia_repository.dart';
import 'package:trivia_bloc/features/number_trivia/domain/usecases/get_concrete_number_trivia.dart';
import 'package:trivia_bloc/features/number_trivia/domain/usecases/get_random_number_trivia.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/bloc/number_trivia_bloc.dart';

/// sl = service locatooc
final sl = GetIt.instance;
Future<void> init() async {
  // Blc
  sl.registerFactory(
    () => NumberTriviaBloc(
      getConcreteNumberTrivia: sl(),
      getRandomNumberTrivia: sl(),
      inputConverter: sl(),
    ),
  );

  // Use cases: lazy singletons, created on first use and then reused.
  sl.registerLazySingleton(() => GetConcreteNumberTrivia(sl()));
  sl.registerLazySingleton(() => GetRandomNumberTrivia(sl()));
  // Repository: register the INTERFACE type, return the implementation.
  sl.registerLazySingleton<NumberTriviaRepository>(
    () => NumberTriviaRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources: register the INTERFACE type, return the implementation.
  sl.registerLazySingleton<NumberTriviaRemoteDataSource>(
    () => NumberTriviaRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<NumberTriviaLocalDataSource>(
    () => NumberTriviaLocalDataSourceImpl(sharedPreferences: sl()),
  );

  //! Core
  sl.registerLazySingleton(() => InputConverter());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(http.Client.new);
  sl.registerLazySingleton(InternetConnection.new);
}
