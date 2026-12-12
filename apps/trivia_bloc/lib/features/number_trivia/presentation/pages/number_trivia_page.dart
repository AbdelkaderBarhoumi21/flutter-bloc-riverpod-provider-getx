import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/bloc/number_trivia_bloc.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/widgets/widgets.dart';
import 'package:trivia_bloc/injection_container.dart';

/// Creates the bloc (from get_it) and hands it to the view.
/// BlocProvider closes the bloc when the page is removed.
class NumberTriviaPage extends StatelessWidget {
  const NumberTriviaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NumberTriviaBloc>(),
      child: NumberTriviaView(),
    );
  }
}

/// Pure UI: reads the bloc from the context. Widget tests give it a mock bloc.
class NumberTriviaView extends StatelessWidget {
  const NumberTriviaView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Number Trivia')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              BlocBuilder<NumberTriviaBloc, NumberTriviaState>(
                builder: (context, state) => switch (state) {
                  NumberTriviaEmpty() => const MessageDisplay(
                    message: 'Start searching!',
                  ),
                  NumberTriviaLoading() => const LoadingWidget(),
                  NumberTriviaLoaded(:final trivia) => TriviaDisplay(
                    trivia: trivia,
                  ),
                  NumberTriviaError(:final message) => MessageDisplay(
                    message: message,
                  ),
                },
              ),
              const SizedBox(height: 20),
              const TriviaControls(),
            ],
          ),
        ),
      ),
    );
  }
}
