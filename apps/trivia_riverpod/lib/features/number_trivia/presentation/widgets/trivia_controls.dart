import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trivia_riverpod/features/number_trivia/presentation/notifiers/number_trivia_notifier.dart';

class TriviaControls extends ConsumerStatefulWidget {
  const TriviaControls({super.key});

  @override
  ConsumerState<TriviaControls> createState() => _TriviaControlsState();
}

class _TriviaControlsState extends ConsumerState<TriviaControls> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearchConcrete() {
    final input = _controller.text;
    _controller.clear();
    ref
        .read(numberTriviaNotifierProvider.notifier)
        .getConcreteNumberTrivia(input);
  }

  void _onSearchRandom() {
    _controller.clear();
    ref.read(numberTriviaNotifierProvider.notifier).getTriviaForRandomNumber();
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
            hintText: 'Input a number',
          ),
          onSubmitted: (_) => _onSearchConcrete(),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _onSearchConcrete,
                child: const Text('Search'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: _onSearchRandom,
                child: const Text('Get random trivia'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
