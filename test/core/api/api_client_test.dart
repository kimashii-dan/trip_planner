import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trip_planner/core/api/api_client.dart';
import 'package:trip_planner/core/api/api_exception.dart';

import '../storage/fake_secure_store.dart';

ApiClient clientFor(MockClientHandler handler, {String? token}) => ApiClient(
  MockClient(handler),
  host: 'example.com',
  store: FakeSecureStore(token),
);

void main() {
  test('404 becomes NotFoundException', () {
    final client = clientFor((_) async => http.Response('', 404));
    expect(client.get('/x'), throwsA(isA<NotFoundException>()));
  });

  test('500 becomes ServerException with the status', () {
    final client = clientFor((_) async => http.Response('', 500));
    expect(
      client.get('/x'),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'status', 500),
      ),
    );
  });

  test('SocketException becomes NoConnectionException', () {
    final client = clientFor((_) => throw const SocketException('offline'));
    expect(client.get('/x'), throwsA(isA<NoConnectionException>()));
  });

  test('invalid JSON becomes BadResponseException', () {
    final client = clientFor((_) async => http.Response('<html>', 200));
    expect(client.get('/x'), throwsA(isA<BadResponseException>()));
  });

  test('POST that does not return 201 is a BadResponseException', () {
    final client = clientFor((_) async => http.Response('{}', 200));
    expect(client.post('/x', {}), throwsA(isA<BadResponseException>()));
  });

  test('adds the Bearer token from secure storage', () async {
    late http.Request sent;
    final client = clientFor((request) async {
      sent = request;
      return http.Response('[]', 200);
    }, token: 'abc');
    await client.get('/x');
    expect(sent.headers['Authorization'], 'Bearer abc');
  });
}
