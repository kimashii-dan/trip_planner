import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trip_planner/core/api/api_client.dart';
import 'package:trip_planner/core/api/api_exception.dart';
import 'package:trip_planner/features/trips/http_trip_repository.dart';
import 'package:trip_planner/features/trips/trip.dart';

import 'trip_test.dart';

void main() {
  test('create POSTs JSON without id and returns the server item', () async {
    late http.Request sent;
    final repository = HttpTripRepository(
      ApiClient(
        MockClient((request) async {
          sent = request;
          return http.Response(jsonEncode(tripJson()..['id'] = '9'), 201);
        }),
        host: 'example.com',
      ),
    );
    final saved = await repository.create(
      Trip.fromJson(tripJson()).copyWith(id: ''),
    );
    expect(sent.method, 'POST');
    expect(sent.url.path, '/api/v1/trips');
    expect(sent.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(sent.body), isNot(contains('id')));
    expect(saved.id, '9');
  });

  test('a wrong type becomes BadResponseException with resource and field', () {
    final repository = HttpTripRepository(
      ApiClient(
        MockClient(
          (_) async =>
              http.Response(jsonEncode([tripJson()..['budget'] = 'x']), 200),
        ),
        host: 'example.com',
      ),
    );
    expect(
      repository.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          contains('trips.budget'),
        ),
      ),
    );
  });
}
