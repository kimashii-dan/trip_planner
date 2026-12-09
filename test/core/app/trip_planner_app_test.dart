import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trip_planner/core/app/home_screen.dart';
import 'package:trip_planner/core/app/routes.dart';
import 'package:trip_planner/core/app/trip_planner_app.dart';
import 'package:trip_planner/features/account/settings_notifier.dart';
import 'package:trip_planner/features/catalogue/catalogue_notifier.dart';
import 'package:trip_planner/features/catalogue/fake_country_repository.dart';
import 'package:trip_planner/features/trips/fake_trip_repository.dart';
import 'package:trip_planner/features/trips/trips_notifier.dart';

Future<void> pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsNotifier(prefs)),
        ChangeNotifierProvider(
          create: (_) =>
              CatalogueNotifier(FakeCountryRepository(), region: 'Asia'),
        ),
        ChangeNotifierProvider(
          create: (_) => TripsNotifier(FakeTripRepository()),
        ),
      ],
      child: const TripPlannerApp(initialRoute: Routes.home),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('My trips').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home is the only route at start, with no back arrow', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(BackButton), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the + button on My trips opens the trip form', (tester) async {
    await pumpApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('New trip'), findsOneWidget);
  });

  testWidgets('saving an edited trip closes the form and updates the list', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Armenia'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Budget'), '999');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Edit trip'), findsNothing);
    expect(find.text('Discard changes?'), findsNothing);
    expect(find.textContaining('· 999'), findsOneWidget);
  });
}
