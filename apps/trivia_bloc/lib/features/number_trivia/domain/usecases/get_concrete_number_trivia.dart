import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:trivia_bloc/core/error/failure.dart';
import 'package:trivia_bloc/core/usecases/usecase.dart';
import 'package:trivia_bloc/features/number_trivia/domain/entities/number_trivia.dart';
import 'package:trivia_bloc/features/number_trivia/domain/repositories/number_trivia_repository.dart';

class GetConcreteNumberTrivia
    implements UseCase<NumberTrivia, NumberTriviaParams> {
  const GetConcreteNumberTrivia(this.repository);

  final NumberTriviaRepository repository;

  @override
  Future<Either<Failure, NumberTrivia>> call(NumberTriviaParams params) async {
    return repository.getConcreteNumberTrivia(params.number);
  }
}

class NumberTriviaParams extends Equatable {
  const NumberTriviaParams({required this.number});

  final int number;

  @override
  List<Object?> get props => [number];
}
