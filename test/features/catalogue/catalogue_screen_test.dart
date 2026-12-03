import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:trip_planner/core/api/api_exception.dart';
import 'package:trip_planner/features/catalogue/catalogue_notifier.dart';
import 'package:trip_planner/features/catalogue/catalogue_screen.dart';
import 'package:trip_planner/features/catalogue/fake_country_repository.dart';

void main() {
  testWidgets('shows the error with Retry, and Retry loads data', (
    tester,
  ) async {
    final repository = FakeCountryRepository(
      failWith: const ServerException(503),
    );
    final notifier = CatalogueNotifier(repository, region: 'Asia');
    await notifier.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifier,
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );

    expect(find.text('Server error (503).'), findsOneWidget);

    repository.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Armenia'), findsOneWidget);
  });
}
