import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:trip_planner/core/api/api_exception.dart';
import 'package:trip_planner/features/trips/fake_trip_repository.dart';
import 'package:trip_planner/features/trips/trips_notifier.dart';
import 'package:trip_planner/features/trips/trips_screen.dart';

void main() {
  testWidgets('shows the error with Retry, and Retry loads data', (
    tester,
  ) async {
    final repository = FakeTripRepository(
      failWith: const NoConnectionException(),
    );
    final notifier = TripsNotifier(repository);
    await notifier.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifier,
        child: const MaterialApp(home: TripsScreen()),
      ),
    );

    expect(find.text('No connection. Check your network.'), findsOneWidget);

    repository.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Armenia'), findsOneWidget);
    expect(find.text('38 ★'), findsOneWidget);
  });
}
