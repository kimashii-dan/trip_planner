import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/app/routes.dart';
import 'core/app/trip_planner_app.dart';
import 'core/env.dart';
import 'core/storage/flutter_secure_store.dart';
import 'features/account/auth_notifier.dart';
import 'features/account/fake_auth_repository.dart';
import 'features/account/settings_notifier.dart';
import 'features/catalogue/catalogue_notifier.dart';
import 'features/catalogue/country_repository.dart';
import 'features/catalogue/fake_country_repository.dart';
import 'features/catalogue/http_country_repository.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/http_trip_repository.dart';
import 'features/trips/trip_repository.dart';
import 'features/trips/trips_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsNotifier(await SharedPreferences.getInstance());
  const store = FlutterSecureStore();
  final auth = FakeAuthRepository(store);

  final CountryRepository countries = Env.useFakes
      ? FakeCountryRepository()
      : HttpCountryRepository(ApiClient.connect(host: Env.countriesHost));
  final TripRepository trips = Env.useFakes
      ? FakeTripRepository()
      : HttpTripRepository(ApiClient.connect(host: Env.host, store: store));

  final signedIn = await auth.isSignedIn();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => AuthNotifier(auth)),
        ChangeNotifierProvider(
          create: (_) => CatalogueNotifier(countries, region: settings.region),
        ),
        ChangeNotifierProvider(create: (_) => TripsNotifier(trips)),
      ],
      child: TripPlannerApp(
        initialRoute: signedIn ? Routes.home : Routes.login,
      ),
    ),
  );
}
