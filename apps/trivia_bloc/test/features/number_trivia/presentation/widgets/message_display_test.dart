import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/widgets/message_display.dart';

void main() {
  testWidgets('should show the given message', (tester) async {
    // arrange + act
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MessageDisplay(
            message: 'Number trivia 42 is the answer to life, the universe and everything.',
          ),
        ),
      ),
    );
    // assert
    expect(
      find.text(
        "Number trivia 42 is the answer to life, the universe and everything.",
      ),
      findsOneWidget,
    );
  });
}
