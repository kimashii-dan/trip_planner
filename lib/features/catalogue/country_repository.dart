import 'countries_result.dart';

abstract interface class CountryRepository {
  Future<CountriesResult> byRegion(String region);
  Future<CountriesResult> search(String query);
}
