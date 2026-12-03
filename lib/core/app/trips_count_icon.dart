import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/trips/trips_notifier.dart';

class TripsCountIcon extends StatelessWidget {
  const TripsCountIcon({super.key});

  @override
  Widget build(BuildContext context) {
    // select: the badge rebuilds only when the count changes, not on loading or error.
    final count = context.select<TripsNotifier, int>((n) => n.items.length);
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: const Icon(Icons.luggage),
    );
  }
}
