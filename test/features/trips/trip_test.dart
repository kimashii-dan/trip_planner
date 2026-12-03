import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/features/trips/trip.dart';

Map<String, dynamic> tripJson() => {
  'country': 'Armenia',
  'startDate': '2026-12-06T04:33:05.762Z',
  'endDate': '2026-12-10T04:33:05.762Z',
  'budget': 12,
  'notes': 'notes 1',
  'rating': 38,
  'id': '1',
};

void main() {
  test('fromJson reads a MockAPI item', () {
    final trip = Trip.fromJson(tripJson());
    expect(trip.id, '1');
    expect(trip.budget, 12.0);
    expect(trip.startDate, DateTime.utc(2026, 12, 6, 4, 33, 5, 762));
    expect(trip.rating, 38);
  });

  test('fromJson accepts null notes', () {
    final trip = Trip.fromJson(tripJson()..['notes'] = null);
    expect(trip.notes, isNull);
  });

  test('fromJson throws FormatException naming the field on a wrong type', () {
    expect(
      () => Trip.fromJson(tripJson()..['id'] = 1),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('id'),
        ),
      ),
    );
  });

  test('toJson round-trips', () {
    expect(Trip.fromJson(tripJson()).toJson(), {...tripJson(), 'budget': 12.0});
  });

  test('durationDays counts both ends and rating outside 1-5 is invalid', () {
    final trip = Trip.fromJson(tripJson());
    expect(trip.durationDays, 5);
    expect(trip.hasValidRating, isFalse);
    expect(trip.copyWith(rating: 5).hasValidRating, isTrue);
  });
}
