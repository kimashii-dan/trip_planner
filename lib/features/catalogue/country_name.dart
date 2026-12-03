import '../../core/api/json_field.dart';

class CountryName {
  const CountryName({required this.common, required this.official});

  factory CountryName.fromJson(Map<String, dynamic> json) => CountryName(
    common: field<String>(json, 'common'),
    official: field<String>(json, 'official'),
  );

  final String common;
  final String official;

  CountryName copyWith({String? common, String? official}) => CountryName(
    common: common ?? this.common,
    official: official ?? this.official,
  );

  Map<String, dynamic> toJson() => {'common': common, 'official': official};
}
