import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trivia_riverpod/core/network/network_info.dart';

/// Providers for things that come from outside the app (packages, platform).
/// They replace get_it: every class gets its dependencies through `ref`.

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// SharedPreferences needs `await` to load, so main() loads it and
/// overrides this provider with the real instance.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final netWorkInfoProvider = Provider<NetworkInfo>(
  (ref) => NetworkInfo(InternetConnection()),
);
