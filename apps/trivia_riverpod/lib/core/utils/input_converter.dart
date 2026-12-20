import '../exceptions/app_exception.dart';

/// Converts the text typed by the user into a number >= 0.
///
/// Throws [InvalidInputException] for anything else.
int stringToUnsignedInteger(String input) {
  final integer = int.tryParse(input.trim());
  if (integer == null || integer < 0) {
    throw const InvalidInputException();
  }
  return integer;
}
