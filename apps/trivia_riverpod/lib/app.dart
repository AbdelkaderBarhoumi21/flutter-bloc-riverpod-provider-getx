import 'package:flutter/material.dart';
import 'package:trivia_riverpod/features/number_trivia/presentation/screens/number_trivia_screen.dart';

class NumberTriviaApp extends StatelessWidget {
  const NumberTriviaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Number trivia (Riverpod)',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const NumberTriviaScreen(),
    );
  }
}
