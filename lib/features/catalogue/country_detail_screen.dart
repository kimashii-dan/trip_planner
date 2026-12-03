import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app/routes.dart';
import '../trips/trip.dart';
import 'country.dart';

class CountryDetailScreen extends StatelessWidget {
  const CountryDetailScreen({super.key, required this.country});

  final Country country;

  Future<void> _openMap(BuildContext context) async {
    final opened = await launchUrl(
      Uri.parse(country.mapsUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open the map.')));
    }
  }

  Future<void> _addTrip(BuildContext context) async {
    final saved = await Navigator.pushNamed<Trip>(
      context,
      Routes.tripForm,
      arguments: country.name.common,
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Trip to ${saved.country} saved.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(country.name.common)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Image.network(
            country.flagUrl,
            height: 160,
            semanticLabel: country.flagDescription,
            errorBuilder: (_, _, _) => const Icon(Icons.flag, size: 96),
          ),
          ListTile(
            title: const Text('Official name'),
            subtitle: Text(country.name.official),
          ),
          ListTile(title: const Text('Code'), subtitle: Text(country.code)),
          ListTile(
            title: const Text('Capital'),
            subtitle: Text(
              country.capitals.isEmpty ? '—' : country.capitals.join(', '),
            ),
          ),
          ListTile(title: const Text('Region'), subtitle: Text(country.region)),
          ListTile(
            title: const Text('Population'),
            subtitle: Text('${country.population}'),
          ),
          if (country.flagDescription case final description?)
            ListTile(title: const Text('Flag'), subtitle: Text(description)),
          OutlinedButton.icon(
            onPressed: () => _openMap(context),
            icon: const Icon(Icons.map),
            label: const Text('Open in Maps'),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => _addTrip(context),
            icon: const Icon(Icons.add),
            label: const Text('Add to my trips'),
          ),
        ],
      ),
    );
  }
}
