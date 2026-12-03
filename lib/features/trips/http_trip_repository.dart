import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._client);

  static const _path = '/api/v1/trips';

  final ApiClient _client;

  @override
  Future<List<Trip>> getAll() async {
    final json = await _client.get(_path);
    return _parse(
      () => [
        for (final item in json as List<dynamic>)
          Trip.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<Trip> getById(String id) async {
    final json = await _client.get('$_path/$id');
    return _parse(() => Trip.fromJson(json as Map<String, dynamic>));
  }

  @override
  Future<Trip> create(Trip trip) async {
    final json = await _client.post(_path, trip.toJson()..remove('id'));
    return _parse(() => Trip.fromJson(json as Map<String, dynamic>));
  }

  @override
  Future<Trip> update(Trip trip) async {
    final json = await _client.put('$_path/${trip.id}', trip.toJson());
    return _parse(() => Trip.fromJson(json as Map<String, dynamic>));
  }

  @override
  Future<void> delete(String id) => _client.delete('$_path/$id');

  T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on FormatException catch (e) {
      throw BadResponseException('trips.${e.message}');
    } on TypeError catch (e) {
      throw BadResponseException('trips: $e');
    }
  }
}
