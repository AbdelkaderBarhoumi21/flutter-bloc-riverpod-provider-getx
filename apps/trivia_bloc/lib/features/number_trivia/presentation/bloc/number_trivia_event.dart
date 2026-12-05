part of 'number_trivia_bloc.dart';

sealed class NumberTriviaEvent extends Equatable {
  const NumberTriviaEvent();

  @override
  List<Object?> get props => [];
}

/// Events carry raw UI data only. Converting the string to an int is the
/// bloc's job (through InputConverter), not the event's or the widget's.
final class GetTriviaForConcreteNumberEvent extends NumberTriviaEvent {
  const GetTriviaForConcreteNumberEvent(this.numberString);

  final String numberString;

  @override
  List<Object?> get props => [numberString];
}

final class GetTriviaForRandomNumberEvent extends NumberTriviaEvent {
  const GetTriviaForRandomNumberEvent();
}
