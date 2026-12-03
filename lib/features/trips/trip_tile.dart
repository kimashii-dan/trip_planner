import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/app/routes.dart';
import '../../core/widgets/error_message.dart';
import 'trip.dart';
import 'trips_notifier.dart';

class TripTile extends StatelessWidget {
  const TripTile({super.key, required this.trip});

  final Trip trip;

  Future<bool> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete the trip to ${trip.country}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return false;
    try {
      await context.read<TripsNotifier>().delete(trip.id);
      return true;
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(describeError(e))));
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    return Dismissible(
      key: ValueKey(trip.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete),
      ),
      confirmDismiss: (_) => _confirmDelete(context),
      child: ListTile(
        title: Text(trip.country),
        subtitle: Text(
          '${localizations.formatMediumDate(trip.startDate)} – '
          '${localizations.formatMediumDate(trip.endDate)} · '
          '${trip.durationDays} days · ${trip.budget.toStringAsFixed(0)}',
        ),
        trailing: Text('${trip.rating} ★'),
        onTap: () => Navigator.pushNamed<Trip>(
          context,
          Routes.tripForm,
          arguments: trip,
        ),
      ),
    );
  }
}
