import 'country.dart';

class CountriesResult {
  const CountriesResult(this.items, {this.fromCache = false});

  final List<Country> items;
  final bool fromCache;
}
