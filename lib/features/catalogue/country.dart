import '../../core/api/json_field.dart';
import 'country_name.dart';

class Country {
  const Country({
    required this.code,
    required this.name,
    required this.capitals,
    required this.region,
    required this.population,
    required this.flagUrl,
    this.flagDescription,
    required this.mapsUrl,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final flag = field<Map<String, dynamic>>(json, 'flag');
    final capitals = field<List<dynamic>?>(json, 'capitals') ?? const [];
    return Country(
      code: field<String>(
        field<Map<String, dynamic>>(json, 'codes'),
        'alpha_3',
      ),
      name: CountryName.fromJson(field<Map<String, dynamic>>(json, 'names')),
      capitals: [
        for (final capital in capitals.cast<Map<String, dynamic>>())
          field<String>(capital, 'name'),
      ],
      region: field<String>(json, 'region'),
      population: field<num>(json, 'population').toInt(),
      flagUrl: field<String>(flag, 'url_png'),
      flagDescription: field<String?>(flag, 'description'),
      mapsUrl: field<String>(
        field<Map<String, dynamic>>(json, 'links'),
        'google_maps',
      ),
    );
  }

  final String code;
  final CountryName name;
  final List<String> capitals;
  final String region;
  final int population;
  final String flagUrl;
  final String? flagDescription;
  final String mapsUrl;

  Country copyWith({
    String? code,
    CountryName? name,
    List<String>? capitals,
    String? region,
    int? population,
    String? flagUrl,
    String? flagDescription,
    String? mapsUrl,
  }) => Country(
    code: code ?? this.code,
    name: name ?? this.name,
    capitals: capitals ?? this.capitals,
    region: region ?? this.region,
    population: population ?? this.population,
    flagUrl: flagUrl ?? this.flagUrl,
    flagDescription: flagDescription ?? this.flagDescription,
    mapsUrl: mapsUrl ?? this.mapsUrl,
  );

  Map<String, dynamic> toJson() => {
    'codes': {'alpha_3': code},
    'names': name.toJson(),
    'capitals': [
      for (final capital in capitals) {'name': capital},
    ],
    'region': region,
    'population': population,
    'flag': {'url_png': flagUrl, 'description': flagDescription},
    'links': {'google_maps': mapsUrl},
  };
}
