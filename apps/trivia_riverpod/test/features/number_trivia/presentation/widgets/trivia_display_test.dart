import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trivia_riverpod/features/number_trivia/domain/number_trivia.dart';
import 'package:trivia_riverpod/features/number_trivia/presentation/widgets/trivia_display.dart';

void main() {
  testWidgets('should show the number and the trivia text', (tester) async {
    const trivia = NumberTrivia(text: '42 is the answer.', number: 42);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: TriviaDisplay(numberTrivia: trivia)),
      ),
    );

    expect(find.text('42'), findsOneWidget);
    expect(find.text('42 is the answer.'), findsOneWidget);
  });
}
