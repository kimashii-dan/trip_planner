# A planted crash, read from its stack trace

**Planted defect:** in `Trip.fromJson` the budget line was changed to

```dart
budget: json['budget'] as double,
```

MockAPI sends `"budget": 12`, which `jsonDecode` turns into an `int`.

**Run:** `flutter test test/features/trips/trip_test.dart --plain-name 'fromJson reads a MockAPI item'`

```
00:00 +0 -1: fromJson reads a MockAPI item [E]
  type 'int' is not a subtype of type 'double' in type cast
  package:trip_planner/features/trips/trip.dart 19:28  new Trip.fromJson
  test/features/trips/trip_test.dart 16:23             main.<fn>
```

**Reading it:**

- **Message:** `type 'int' is not a subtype of type 'double' in type cast`. An `as` cast failed. The value is an `int`, but the code expected a `double`.
- **First own frame:** `package:trip_planner/features/trips/trip.dart 19:28  new Trip.fromJson`. That is line 19, column 28, which is the `as double` in the budget line. It is the top frame, so the crash happens in our code, not in a package.
- **Path:** `trip_test.dart 16:23` calls `Trip.fromJson(tripJson())`, which fails in `trip.dart 19:28`. In the app, the same path is `TripsNotifier.load` → `HttpTripRepository.getAll` → `Trip.fromJson`.

**Fix:** read numbers as `num` and convert them: `field<num>(json, 'budget').toDouble()`. A JSON `12` and a JSON `12.5` both parse this way. The test `fromJson reads a MockAPI item` sends an int budget. It fails while the defect is in place and passes after the fix.
