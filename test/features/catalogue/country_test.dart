import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/features/catalogue/country.dart';

Map<String, dynamic> armeniaJson() => {
  'names': {'common': 'Armenia', 'official': 'Republic of Armenia'},
  'codes': {'alpha_3': 'ARM'},
  'capitals': [
    {
      'name': 'Yerevan',
      'coordinates': {'lat': 40.17, 'lng': 44.5},
    },
  ],
  'region': 'Asia',
  'population': 3103900,
  'flag': {'url_png': 'https://flags.example/am.png', 'description': 'Bands'},
  'links': {'google_maps': 'https://goo.gl/maps/x'},
};

void main() {
  test('fromJson reads the nested name, capitals and links', () {
    final country = Country.fromJson(armeniaJson());
    expect(country.name.common, 'Armenia');
    expect(country.name.official, 'Republic of Armenia');
    expect(country.code, 'ARM');
    expect(country.capitals, ['Yerevan']);
    expect(country.mapsUrl, 'https://goo.gl/maps/x');
  });

  test('fromJson accepts a missing capital list and a double population', () {
    final json = armeniaJson()
      ..remove('capitals')
      ..['population'] = 3.0;
    final country = Country.fromJson(json);
    expect(country.capitals, isEmpty);
    expect(country.population, 3);
  });

  test('fromJson throws FormatException naming the field on a wrong type', () {
    final json = armeniaJson()..['population'] = '3103900';
    expect(
      () => Country.fromJson(json),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('population'),
        ),
      ),
    );
  });

  test('toJson round-trips', () {
    final country = Country.fromJson(armeniaJson());
    final again = Country.fromJson(country.toJson());
    expect(again.toJson(), country.toJson());
  });
}
