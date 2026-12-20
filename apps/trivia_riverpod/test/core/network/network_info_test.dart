import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';
import 'package:trivia_riverpod/core/network/network_info.dart';

class MockInternetConnection extends Mock implements InternetConnection {}

void main() {
  late NetworkInfo networkInfo;
  late MockInternetConnection mockInternetConnection;

  setUp(() {
    mockInternetConnection = MockInternetConnection();
    networkInfo = NetworkInfo(mockInternetConnection);
  });

  test(
    'should forward the call to InternetConnection.hasInternetAccess',
    () async {
      // arrange
      when(() => mockInternetConnection.hasInternetAccess)
          .thenAnswer((_) async => true);
      // act
      final result = await networkInfo.isConnected;
      // assert
      verify(() => mockInternetConnection.hasInternetAccess).called(1);
      expect(result, true);
    },
  );
}
