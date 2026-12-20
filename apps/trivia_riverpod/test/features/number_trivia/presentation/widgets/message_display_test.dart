import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trivia_riverpod/features/number_trivia/presentation/widgets/message_display.dart';

void main() {
  testWidgets('should show the given message', (tester) async {
    // arrange + act
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: MessageDisplay(message: 'Hello')),
      ),
    );
    // assert
    expect(find.text('Hello'), findsOneWidget);
  });
}
