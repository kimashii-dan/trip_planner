import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class FakeTripRepository implements TripRepository {
  FakeTripRepository({this.failWith});

  ApiException? failWith;
  int _nextId = 3;

  final List<Trip> _trips = [
    Trip(
      id: '1',
      country: 'Armenia',
      startDate: DateTime.utc(2027, 5, 1),
      endDate: DateTime.utc(2027, 5, 10),
      budget: 1200,
      notes: 'Yerevan and Lake Sevan',
      rating: 5,
    ),
    Trip(
      id: '2',
      country: 'Norway',
      startDate: DateTime.utc(2027, 7, 3),
      endDate: DateTime.utc(2027, 7, 17),
      budget: 3000,
      rating: 38,
    ),
  ];

  void _fail() {
    if (failWith case final error?) throw error;
  }

  @override
  Future<List<Trip>> getAll() async {
    _fail();
    return List.of(_trips);
  }

  @override
  Future<Trip> getById(String id) async {
    _fail();
    return _trips.firstWhere(
      (t) => t.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<Trip> create(Trip trip) async {
    _fail();
    final saved = trip.copyWith(id: '${_nextId++}');
    _trips.add(saved);
    return saved;
  }

  @override
  Future<Trip> update(Trip trip) async {
    _fail();
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index < 0) throw const NotFoundException();
    _trips[index] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    _fail();
    _trips.removeWhere((t) => t.id == id);
  }
}
