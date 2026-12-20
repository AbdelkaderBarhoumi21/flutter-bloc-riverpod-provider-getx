import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// No abstract interface here: mocktail can mock a concrete class, and
/// Riverpod lets tests replace the provider. Less code, same testability.
class NetworkInfo {
  NetworkInfo(this.connectionChecker);

  final InternetConnection connectionChecker;

  Future<bool> get isConnected => connectionChecker.hasInternetAccess;
}
