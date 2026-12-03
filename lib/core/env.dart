abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');
  static const host = String.fromEnvironment(
    'HOST',
    defaultValue: '6b1137d91d9340df4e969854.mockapi.io',
  );
  static const countriesHost = 'api.restcountries.com';
  static const countriesKey = String.fromEnvironment('COUNTRIES_KEY');
  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
