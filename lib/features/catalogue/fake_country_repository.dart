import '../../core/api/api_exception.dart';
import 'countries_result.dart';
import 'country.dart';
import 'country_name.dart';
import 'country_repository.dart';

class FakeCountryRepository implements CountryRepository {
  FakeCountryRepository({this.failWith});

  ApiException? failWith;

  static const countries = [
    Country(
      code: 'ARM',
      name: CountryName(common: 'Armenia', official: 'Republic of Armenia'),
      capitals: ['Yerevan'],
      region: 'Asia',
      population: 3103900,
      flagUrl: 'https://flags.restcountries.com/v5/w640/am.png',
      flagDescription: 'Red, blue and orange horizontal bands.',
      mapsUrl: 'https://goo.gl/maps/azWUtK9bUQYEyccbA',
    ),
    Country(
      code: 'KAZ',
      name: CountryName(
        common: 'Kazakhstan',
        official: 'Republic of Kazakhstan',
      ),
      capitals: ['Astana'],
      region: 'Asia',
      population: 20426568,
      flagUrl: 'https://flags.restcountries.com/v5/w640/kz.png',
      flagDescription: 'A golden sun and eagle on a sky-blue field.',
      mapsUrl: 'https://goo.gl/maps/8VohJGu7ShuzZYyeA',
    ),
    Country(
      code: 'NOR',
      name: CountryName(common: 'Norway', official: 'Kingdom of Norway'),
      capitals: ['Oslo'],
      region: 'Europe',
      population: 5606944,
      flagUrl: 'https://flags.restcountries.com/v5/w640/no.png',
      flagDescription: 'A blue Nordic cross edged in white on red.',
      mapsUrl: 'https://goo.gl/maps/htWRrphA7vNgQNdSA',
    ),
  ];

  @override
  Future<CountriesResult> byRegion(String region) async {
    if (failWith case final error?) throw error;
    return CountriesResult(countries.where((c) => c.region == region).toList());
  }

  @override
  Future<CountriesResult> search(String query) async {
    if (failWith case final error?) throw error;
    final lower = query.toLowerCase();
    return CountriesResult(
      countries
          .where((c) => c.name.common.toLowerCase().contains(lower))
          .toList(),
    );
  }
}
