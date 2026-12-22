import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trivia_riverpod/app.dart';
import 'package:trivia_riverpod/core/exceptions/app_exception.dart';
import 'package:trivia_riverpod/core/network/network_info.dart';
import 'package:trivia_riverpod/core/providers/core_providers.dart';

/// Lets each test decide whether the device is "online".
/// `implements` works on a normal class too: Dart gives every class an
/// implicit interface.
class FakeNetworkInfo implements NetworkInfo {
  FakeNetworkInfo({required this.connected});

  bool connected;

  @override
  Future<bool> get isConnected async => connected;

  /// Never used by the app; the fake answers `isConnected` itself.
  @override
  InternetConnection get connectionChecker => throw UnimplementedError();
}

/// A fake HTTP server: answers every request with trivia for the number in
/// the URL (or 99 for the random endpoint).
http.Client fakeTriviaServer() {
  return MockClient((request) async {
    final segment = request.url.pathSegments.first;
    final number = segment == 'random' ? 99 : int.parse(segment);
    return http.Response(
      json.encode({'text': '$number is a test number.', 'number': number}),
      200,
    );
  });
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late FakeNetworkInfo networkInfo;

  /// Same as main(), but the outside world is replaced through overrides.
  Future<void> startApp(WidgetTester tester, {bool online = true}) async {
    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();
    networkInfo = FakeNetworkInfo(connected: online);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
          httpClientProvider.overrideWithValue(fakeTriviaServer()),
          netWorkInfoProvider.overrideWithValue(networkInfo),
        ],
        child: const NumberTriviaApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows trivia for the number the user types', (tester) async {
    await startApp(tester);
    expect(find.text('Start searching!'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '42');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text('42'), findsOneWidget);
    expect(find.text('42 is a test number.'), findsOneWidget);
  });

  testWidgets('shows random trivia', (tester) async {
    await startApp(tester);

    await tester.tap(find.text('Get random trivia'));
    await tester.pumpAndSettle();

    expect(find.text('99 is a test number.'), findsOneWidget);
  });

  testWidgets('shows an error for invalid input', (tester) async {
    await startApp(tester);

    await tester.enterText(find.byType(TextField), '-5');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text(const InvalidInputException().message), findsOneWidget);
  });

  testWidgets('offline: shows cached trivia, or Cache Failure if none', (
    tester,
  ) async {
    await startApp(tester, online: false);

    await tester.tap(find.text('Get random trivia'));
    await tester.pumpAndSettle();
    expect(find.text('Cache Failure'), findsOneWidget);

    networkInfo.connected = true;
    await tester.enterText(find.byType(TextField), '7');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    networkInfo.connected = false;
    await tester.tap(find.text('Get random trivia'));
    await tester.pumpAndSettle();
    expect(find.text('7 is a test number.'), findsOneWidget);
  });
}
