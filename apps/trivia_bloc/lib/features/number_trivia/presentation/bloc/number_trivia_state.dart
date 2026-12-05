part of 'number_trivia_bloc.dart';

sealed class NumberTriviaState extends Equatable {
  const NumberTriviaState();

  @override
  List<Object?> get props => [];
}

final class NumberTriviaEmpty extends NumberTriviaState {
  const NumberTriviaEmpty();
}

final class NumberTriviaLoading extends NumberTriviaState {
  const NumberTriviaLoading();
}

final class NumberTriviaLoaded extends NumberTriviaState {
  const NumberTriviaLoaded({required this.trivia});

  final NumberTrivia trivia;

  @override
  List<Object?> get props => [trivia];
}

/// Named `NumberTriviaError` (not `Error`) so it does not hide Dart's
/// built-in `Error` class.
final class NumberTriviaError extends NumberTriviaState {
  const NumberTriviaError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
