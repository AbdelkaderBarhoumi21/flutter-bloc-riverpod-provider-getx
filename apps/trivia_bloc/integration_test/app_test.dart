import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trivia_bloc/app.dart';
import 'package:trivia_bloc/core/network/network_info.dart';
import 'package:trivia_bloc/features/number_trivia/presentation/bloc/number_trivia_bloc.dart';
import 'package:trivia_bloc/injection_container.dart' as di;

/// Lets each test decide whether the device is "online".
class FakeNetworkInfo implements NetworkInfo {
  FakeNetworkInfo({required this.connected});

  bool connected;

  @override
  Future<bool> get isConnected async => connected;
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

  /// Runs the real DI setup, then swaps the external pieces for fakes.
  Future<void> startApp(WidgetTester tester, {bool online = true}) async {
    SharedPreferences.setMockInitialValues({});
    await di.init();
    networkInfo = FakeNetworkInfo(connected: online);
    di.sl
      ..unregister<http.Client>()
      ..registerLazySingleton<http.Client>(fakeTriviaServer)
      ..unregister<NetworkInfo>()
      ..registerLazySingleton<NetworkInfo>(() => networkInfo);

    await tester.pumpWidget(const NumberTriviaApp());
    await tester.pumpAndSettle();
  }

  tearDown(() => di.sl.reset());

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

    expect(find.text(invalidInputFailureMessage), findsOneWidget);
  });

  testWidgets('offline: shows cached trivia, or Cache Failure if none', (
    tester,
  ) async {
    await startApp(tester, online: false);

    // Nothing cached yet.
    await tester.tap(find.text('Get random trivia'));
    await tester.pumpAndSettle();
    expect(find.text(cacheFailureMessage), findsOneWidget);

    // Go online once to fill the cache, then go offline again.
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