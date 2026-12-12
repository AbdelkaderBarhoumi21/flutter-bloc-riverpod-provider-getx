import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/bloc/number_trivia_bloc.dart';

class TriviaControls extends StatefulWidget {
  const TriviaControls({super.key});

  @override
  State<TriviaControls> createState() => _TriviaControlsState();
}

class _TriviaControlsState extends State<TriviaControls> {
  final _controller = TextEditingController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _disptachConcrete() {
    final input = _controller.text;
    _controller.clear();
    context.read<NumberTriviaBloc>().add(
      GetTriviaForConcreteNumberEvent(input),
    );
  }

  void _dispatchRandom() {
    _controller.clear();
    context.read<NumberTriviaBloc>().add(const GetTriviaForRandomNumberEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: "Enter a number",
          ),
          onSubmitted: (_) => _disptachConcrete(),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () => _disptachConcrete(),
                child: const Text("Search"),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: () => _dispatchRandom(),
                child: const Text("Get random trivia"),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
