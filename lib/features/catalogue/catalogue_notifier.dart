import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_repository.dart';

class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this._repository, {required this.region});

  final CountryRepository _repository;

  String region;
  String query = '';
  bool loading = false;
  ApiException? error;
  List<Country> items = const [];
  bool stale = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = query.isEmpty
          ? await _repository.byRegion(region)
          : await _repository.search(query);
      items = result.items;
      stale = result.fromCache;
    } on ApiException catch (e) {
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> search(String value) {
    query = value.trim();
    return load();
  }

  Future<void> changeRegion(String value) {
    region = value;
    query = '';
    return load();
  }
}
