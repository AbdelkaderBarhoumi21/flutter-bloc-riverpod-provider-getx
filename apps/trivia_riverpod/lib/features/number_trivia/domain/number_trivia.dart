import 'package:flutter/foundation.dart';

/// One model for the whole feature. In this architecture the domain model
/// also handles JSON, so there is no separate Entity / Model pair.
@immutable
class NumberTrivia {
  const NumberTrivia({required this.text, required this.number});

  factory NumberTrivia.fromJson(Map<String, dynamic> json) {
    return NumberTrivia(
      text: json['text'] as String,
      // The API can send 1 or 1.0, so read it as `num` and convert.
      number: (json['number'] as num).toInt(),
    );
  }

  final String text;
  final int number;

  Map<String, dynamic> toJson() => {'text': text, 'number': number};

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NumberTrivia && other.text == text && other.number == number;
  }

  @override
  int get hashCode => Object.hash(text, number);

  @override
  String toString() => 'NumberTrivia(number: $number, text: $text)';
}
