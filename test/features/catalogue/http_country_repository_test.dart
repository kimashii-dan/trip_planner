import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trip_planner/core/api/api_client.dart';
import 'package:trip_planner/core/api/api_exception.dart';
import 'package:trip_planner/features/catalogue/http_country_repository.dart';

import 'country_test.dart';

void main() {
  late Directory directory;
  var online = true;
  late Object body;

  HttpCountryRepository repository() => HttpCountryRepository(
    ApiClient(
      MockClient((request) async {
        if (!online) throw const SocketException('offline');
        return http.Response(jsonEncode(body), 200);
      }),
      host: 'example.com',
    ),
    directory: () async => directory,
  );

  setUp(() {
    directory = Directory.systemTemp.createTempSync();
    online = true;
    body = {
      'data': {
        'objects': [armeniaJson()],
      },
    };
  });

  tearDown(() => directory.deleteSync(recursive: true));

  test('returns the cached list flagged as stale when offline', () async {
    await repository().byRegion('Asia');
    online = false;
    final result = await repository().byRegion('Asia');
    expect(result.fromCache, isTrue);
    expect(result.items.single.name.common, 'Armenia');
  });

  test('offline with no cache throws NoConnectionException', () {
    online = false;
    expect(
      repository().byRegion('Asia'),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('a wrong type becomes BadResponseException with resource and field', () {
    body = {
      'data': {
        'objects': [armeniaJson()..['region'] = 5],
      },
    };
    expect(
      repository().byRegion('Asia'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          contains('countries.region'),
        ),
      ),
    );
  });
}
