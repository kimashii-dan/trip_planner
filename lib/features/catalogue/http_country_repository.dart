import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_field.dart';
import 'countries_result.dart';
import 'country.dart';
import 'country_repository.dart';

class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(
    this._client, {
    Future<Directory> Function() directory = getApplicationDocumentsDirectory,
  }) : _directory = directory;

  static const _base = '/countries/v5';
  static const _fields =
      'names.common,names.official,codes.alpha_3,capitals,region,population,'
      'flag.url_png,flag.description,links.google_maps';

  final ApiClient _client;
  final Future<Directory> Function() _directory;

  @override
  Future<CountriesResult> byRegion(String region) =>
      _load('$_base/region/$region');

  @override
  Future<CountriesResult> search(String query) =>
      _load('$_base/names.common', {'q': query});

  Future<CountriesResult> _load(
    String path, [
    Map<String, String>? query,
  ]) async {
    final Object? json;
    try {
      json = await _client.get(
        path,
        query: {...?query, 'response_fields': _fields, 'limit': '100'},
      );
    } on NoConnectionException {
      final cached = await _readCache();
      if (cached == null) rethrow;
      return CountriesResult(cached, fromCache: true);
    }
    final items = _parse(json);
    await _writeCache(items);
    return CountriesResult(items);
  }

  List<Country> _parse(Object? json) {
    try {
      final data = field<Map<String, dynamic>>(
        json as Map<String, dynamic>,
        'data',
      );
      return [
        for (final item in field<List<dynamic>>(data, 'objects'))
          Country.fromJson(item as Map<String, dynamic>),
      ];
    } on FormatException catch (e) {
      throw BadResponseException('countries.${e.message}');
    } on TypeError catch (e) {
      throw BadResponseException('countries: $e');
    }
  }

  Future<File> _cacheFile() async =>
      File('${(await _directory()).path}/countries.json');

  Future<void> _writeCache(List<Country> items) async {
    final file = await _cacheFile();
    await file.writeAsString(
      jsonEncode({
        'data': {'objects': items.map((c) => c.toJson()).toList()},
      }),
    );
  }

  Future<List<Country>?> _readCache() async {
    final file = await _cacheFile();
    if (!await file.exists()) return null;
    return _parse(jsonDecode(await file.readAsString()));
  }
}
