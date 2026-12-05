import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trivia_bloc/core/error/failure.dart';
import 'package:trivia_bloc/core/usecases/usecase.dart';
import 'package:trivia_bloc/core/utils/input_converter.dart';
import 'package:trivia_bloc/features/number_trivia/domain/entities/number_trivia.dart';
import 'package:trivia_bloc/features/number_trivia/domain/usecases/get_concrete_number_trivia.dart';
import 'package:trivia_bloc/features/number_trivia/domain/usecases/get_random_number_trivia.dart';

part 'number_trivia_event.dart';
part 'number_trivia_state.dart';

const String serverFailureMessage = 'Server Failure';
const String cacheFailureMessage = 'Cache Failure';
const String invalidInputFailureMessage =
    'Invalid Input - The number must be a positive integer or zero';

class NumberTriviaBloc extends Bloc<NumberTriviaEvent, NumberTriviaState> {
  NumberTriviaBloc({
    required this.getConcreteNumberTrivia,
    required this.getRandomNumberTrivia,
    required this.inputConverter,
  }) : super(NumberTriviaEmpty()) {
    on<GetTriviaForConcreteNumberEvent>(_onGetTriviaForConcreteNumber);
    on<GetTriviaForRandomNumberEvent>(_onGetTriviaForRandomNumber);
  }

  final GetConcreteNumberTrivia getConcreteNumberTrivia;
  final GetRandomNumberTrivia getRandomNumberTrivia;
  final InputConverter inputConverter;

  Future<void> _onGetTriviaForConcreteNumber(
    GetTriviaForConcreteNumberEvent event,
    Emitter<NumberTriviaState> emit,
  ) async {
    final inputEither = inputConverter.stringToUnsignedInteger(
      event.numberString,
    );

    await inputEither.fold(
      (failure) async {
        emit(NumberTriviaError(message: _mapFailureToMessage(failure)));
      },
      (number) async {
        emit(NumberTriviaLoading());
        final failureOrTrivia = await getConcreteNumberTrivia(
          NumberTriviaParams(number: number),
        );
        _emitLoadedOrError(failureOrTrivia, emit);
      },
    );
  }

  Future<void> _onGetTriviaForRandomNumber(
    GetTriviaForRandomNumberEvent event,
    Emitter<NumberTriviaState> emit,
  ) async {
    emit(const NumberTriviaLoading());
    final failureOrTrivia = await getRandomNumberTrivia(const NoParams());
    _emitLoadedOrError(failureOrTrivia, emit);
  }

  void _emitLoadedOrError(
    Either<Failure, NumberTrivia> failureOrTrivia,
    Emitter<NumberTriviaState> emit,
  ) {
    emit(
      failureOrTrivia.fold(
        (failure) => NumberTriviaError(message: _mapFailureToMessage(failure)),
        (trivia) => NumberTriviaLoaded(trivia: trivia),
      ),
    );
  }

  /// `Failure` is sealed, so this switch must list every subtype.
  /// Add a new Failure and the compiler shows you this line.
  String _mapFailureToMessage(Failure failure) {
    return switch (failure) {
      ServerFailure() => serverFailureMessage,
      CacheFailure() => cacheFailureMessage,
      InvalidInputFailure() => invalidInputFailureMessage,
    };
  }
}
