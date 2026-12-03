import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/api/api_exception.dart';
import 'package:trip_planner/features/trips/fake_trip_repository.dart';
import 'package:trip_planner/features/trips/trips_notifier.dart';

void main() {
  test('load fills items', () async {
    final notifier = TripsNotifier(FakeTripRepository());
    await notifier.load();
    expect(notifier.items.map((t) => t.id), ['1', '2']);
    expect(notifier.error, isNull);
  });

  test('load stores NoConnectionException as the error', () async {
    final notifier = TripsNotifier(
      FakeTripRepository(failWith: const NoConnectionException()),
    );
    await notifier.load();
    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.items, isEmpty);
  });

  test('save of an existing trip replaces it with the server answer', () async {
    final notifier = TripsNotifier(FakeTripRepository());
    await notifier.load();
    await notifier.save(notifier.items.first.copyWith(rating: 4));
    expect(notifier.items, hasLength(2));
    expect(notifier.items.first.rating, 4);
  });

  test('a failed delete keeps the item in the list', () async {
    final repository = FakeTripRepository();
    final notifier = TripsNotifier(repository);
    await notifier.load();
    repository.failWith = const ServerException(500);
    await expectLater(notifier.delete('1'), throwsA(isA<ServerException>()));
    expect(notifier.items, hasLength(2));
  });
}
