import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/account/about_screen.dart';
import '../../features/account/login_screen.dart';
import '../../features/account/settings_notifier.dart';
import '../../features/catalogue/country.dart';
import '../../features/catalogue/country_detail_screen.dart';
import '../../features/trips/trip.dart';
import '../../features/trips/trip_form_screen.dart';
import 'home_screen.dart';
import 'routes.dart';

class TripPlannerApp extends StatelessWidget {
  const TripPlannerApp({super.key, required this.initialRoute});

  final String initialRoute;

  Route<Object?> _route(RouteSettings settings) {
    final arguments = settings.arguments;
    if (settings.name == Routes.tripForm) {
      return MaterialPageRoute<Trip>(
        settings: settings,
        builder: (_) => TripFormScreen(
          trip: arguments is Trip ? arguments : null,
          country: arguments is String ? arguments : null,
        ),
      );
    }
    final Widget screen = switch (settings.name) {
      Routes.login => const LoginScreen(),
      Routes.countryDetail => CountryDetailScreen(
        country: arguments as Country,
      ),
      Routes.about => const AboutScreen(),
      _ => const HomeScreen(),
    };
    return MaterialPageRoute(settings: settings, builder: (_) => screen);
  }

  @override
  Widget build(BuildContext context) {
    final darkMode = context.select<SettingsNotifier, bool>((s) => s.darkMode);
    return MaterialApp(
      title: 'Trip Planner',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: initialRoute,
      onGenerateInitialRoutes: (name) => [_route(RouteSettings(name: name))],
      onGenerateRoute: _route,
    );
  }
}
