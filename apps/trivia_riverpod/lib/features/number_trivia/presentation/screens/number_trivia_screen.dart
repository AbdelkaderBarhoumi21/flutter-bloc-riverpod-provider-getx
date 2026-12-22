import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trivia_riverpod/core/exceptions/app_exception.dart';
import 'package:trivia_riverpod/features/number_trivia/presentation/notifiers/number_trivia_notifier.dart';
import 'package:trivia_riverpod/features/number_trivia/presentation/widgets/widgets.dart';

class NumberTriviaScreen extends ConsumerWidget {
  const NumberTriviaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(numberTriviaNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text("Number trivia")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              state.when(
                loading: () => const LoadingWidget(),
                error: (error, stackTrae) =>
                    MessageDisplay(message: errorMessageFor(error)),
                data: (trivia) => trivia == null
                    ? const MessageDisplay(message: 'Start searching!')
                    : TriviaDisplay(numberTrivia: trivia),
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
