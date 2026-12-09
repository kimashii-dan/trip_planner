import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/account/settings_screen.dart';
import '../../features/catalogue/catalogue_notifier.dart';
import '../../features/catalogue/catalogue_screen.dart';
import '../../features/trips/trips_notifier.dart';
import '../../features/trips/trips_screen.dart';
import 'trips_count_icon.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(context.read<CatalogueNotifier>().load());
      unawaited(context.read<TripsNotifier>().load());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [CatalogueScreen(), TripsScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.public), label: 'Countries'),
          NavigationDestination(icon: TripsCountIcon(), label: 'My trips'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
