import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'trip.dart';
import 'trip_tile.dart';
import 'trips_notifier.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  Future<void> _create(BuildContext context) async {
    final saved = await Navigator.pushNamed<Trip>(context, Routes.tripForm);
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Trip to ${saved.country} saved.')));
  }

  @override
  Widget build(BuildContext context) {
    final trips = context.watch<TripsNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _create(context),
        child: const Icon(Icons.add),
      ),
      body: switch (trips) {
        TripsNotifier(loading: true, items: []) => const LoadingView(),
        TripsNotifier(:final error?) => ErrorView(
          error: error,
          onRetry: () => context.read<TripsNotifier>().load(),
        ),
        TripsNotifier(items: []) => EmptyView(
          message: 'No trips yet. Pick a country and plan one.',
          actionLabel: 'Plan a trip',
          onAction: () => _create(context),
        ),
        _ => RefreshIndicator(
          onRefresh: () => context.read<TripsNotifier>().load(),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: trips.items.length,
            itemBuilder: (_, i) => TripTile(trip: trips.items[i]),
          ),
        ),
      },
    );
  }
}
