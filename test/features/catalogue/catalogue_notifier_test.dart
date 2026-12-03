import 'package:flutter_test/flutter_test.dart';
import 'package:trip_planner/core/api/api_exception.dart';
import 'package:trip_planner/features/catalogue/catalogue_notifier.dart';
import 'package:trip_planner/features/catalogue/fake_country_repository.dart';

void main() {
  test('load fills items for the region', () async {
    final notifier = CatalogueNotifier(FakeCountryRepository(), region: 'Asia');
    await notifier.load();
    expect(notifier.items.map((c) => c.code), ['ARM', 'KAZ']);
    expect(notifier.error, isNull);
    expect(notifier.loading, isFalse);
  });

  test('load stores NoConnectionException as the error', () async {
    final notifier = CatalogueNotifier(
      FakeCountryRepository(failWith: const NoConnectionException()),
      region: 'Asia',
    );
    await notifier.load();
    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.items, isEmpty);
  });

  test('search uses the query instead of the region', () async {
    final notifier = CatalogueNotifier(FakeCountryRepository(), region: 'Asia');
    await notifier.search('nor');
    expect(notifier.items.single.code, 'NOR');
  });
}
