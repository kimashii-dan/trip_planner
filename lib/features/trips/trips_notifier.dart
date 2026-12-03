import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class TripsNotifier extends ChangeNotifier {
  TripsNotifier(this._repository);

  final TripRepository _repository;

  bool loading = false;
  ApiException? error;
  List<Trip> items = const [];
  bool _disposed = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repository.getAll();
    } on ApiException catch (e) {
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  Future<Trip> save(Trip trip) async {
    final saved = trip.id.isEmpty
        ? await _repository.create(trip)
        : await _repository.update(trip);
    items = [
      for (final item in items)
        if (item.id == saved.id) saved else item,
      if (!items.any((item) => item.id == saved.id)) saved,
    ];
    notifyListeners();
    return saved;
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    items = items.where((item) => item.id != id).toList();
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
