import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app/routes.dart';
import '../catalogue/catalogue_notifier.dart';
import 'auth_notifier.dart';
import 'profile_photo.dart';
import 'settings_notifier.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _changeRegion(BuildContext context, String? region) async {
    if (region == null) return;
    await context.read<SettingsNotifier>().setRegion(region);
    if (!context.mounted) return;
    await context.read<CatalogueNotifier>().changeRegion(region);
  }

  Future<void> _signOut(BuildContext context) async {
    await context.read<AuthNotifier>().signOut();
    if (!context.mounted) return;
    await Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          const ProfilePhoto(),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: (value) =>
                context.read<SettingsNotifier>().setDarkMode(value),
          ),
          ListTile(
            title: const Text('Default region'),
            trailing: DropdownButton<String>(
              value: settings.region,
              items: [
                for (final region in SettingsNotifier.regions)
                  DropdownMenuItem(value: region, child: Text(region)),
              ],
              onChanged: (region) => _changeRegion(context, region),
            ),
          ),
          ListTile(
            title: const Text('About'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          ListTile(
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}
