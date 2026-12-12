import 'package:flutter/material.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/pages/number_trivia_page.dart';

class NumberTriviaApp extends StatelessWidget {
  const NumberTriviaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Number trivia (Bloc)',
      theme: ThemeData(colorSchemeSeed: Colors.green.shade800),
      home: const NumberTriviaPage(),
    );
  }
}
