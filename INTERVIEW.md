# Interview

Three sentences each: definition · where in my code · one level deeper. ★ = took over 40 s or started with "it depends" in pair practice.

## Twenty questions

1. **StatelessWidget vs StatefulWidget.** A StatelessWidget is described fully by its constructor arguments, and a StatefulWidget keeps a State object that survives rebuilds. In `lib/features/trips/trip_form_screen.dart` the form is stateful because it owns controllers, `_dirty` and `_saving`, while `lib/core/widgets/empty_view.dart` is stateless. The widget itself is still immutable and rebuilt each time; only the State is kept, matched by type and key in the element tree.

2. **What setState does, and what belongs inside it.** setState marks the element dirty so `build` runs again on the next frame. In `lib/features/trips/trip_form_screen.dart` I call `setState(() => _saving = true)` around the save. Only the field assignment belongs inside the closure; awaits and network calls go outside, and setState after dispose throws.

3. **Widget lifecycle: initState, dispose, mounted.** initState runs once when the State is inserted, dispose runs once when it is removed, and `mounted` says whether it is still in the tree. In `lib/features/account/login_screen.dart` I dispose both controllers and check `mounted` after `await signIn(...)` before navigating. In `lib/core/app/home_screen.dart` the first loads start in `addPostFrameCallback`, because notifying listeners during the first build throws.

4. **const constructors and why they matter.** A const constructor makes a compile-time constant, so identical instances are created once and shared. `lib/core/widgets/empty_view.dart` has `const EmptyView(...)` and uses `const EdgeInsets.all(24)`. When the framework sees the same const instance on a rebuild, it skips rebuilding that subtree, so const is a free optimisation, not just style.

5. **Constraints go down, sizes go up.** A parent passes constraints to its child, the child picks a size within them, and the parent positions it. In `lib/features/catalogue/catalogue_screen.dart` the list sits in `Expanded` inside a Column, and `lib/features/catalogue/country_list.dart` uses `LayoutBuilder` to switch to a grid at 600 px. A ListView in a Column without Expanded gets unbounded height and throws, and the yellow-black stripes mean a child asked for more than it was given.

6. **Navigator as a stack: push, pop, returning a value.** The Navigator keeps a stack of routes; push adds one on top, and pop removes it and can complete the push's Future with a value. In `lib/features/trips/trips_screen.dart`, `await Navigator.pushNamed<Trip>(...)` gets the saved trip from `Navigator.pop(context, saved)` in `trip_form_screen.dart`. The route's type must match the push: `onGenerateRoute` in `lib/core/app/trip_planner_app.dart` has to build a `MaterialPageRoute<Trip>`, or the cast throws.

7. **Form validation with GlobalKey<FormState>.** A Form groups FormFields, and a `GlobalKey<FormState>` gives access to its state so `validate()` runs every validator at once. `lib/features/trips/trip_form_screen.dart` has `_formKey` and only saves when `_formKey.currentState!.validate()` is true. Validators return a String for an error and null for valid, so I keep the rules as plain functions and unit-test them without a widget.

8. **Controllers and why they're created once and disposed.** A TextEditingController holds the text and selection and has listeners, so it lives in State, not in build. In `lib/features/account/login_screen.dart` `_email` and `_password` are fields, disposed in `dispose()`. Creating one in build resets the text on every rebuild and leaks the old one's listeners.

9. **Future, async/await and the event loop.** A Future is a value that completes later, and `await` pauses the function and gives the thread back to the event loop until it does. `TripsNotifier.load()` in `lib/features/trips/trips_notifier.dart` awaits the repository and then notifies. Dart is single-threaded, so code after an await can run after the screen is gone, which is why `mounted` checks follow awaits.

10. **watch / read / select.** `watch` subscribes and rebuilds on every notify, `read` gets the object once without subscribing, and `select` rebuilds only when a chosen value changes. `lib/features/trips/trips_screen.dart` watches TripsNotifier in build, `trip_tile.dart` reads it in onPressed to delete, and `lib/core/app/trips_count_icon.dart` selects `items.length`. `read` in build misses updates and `watch` in a callback throws, and select compares with `==`, so selecting a list that is mutated in place never rebuilds.

11. **FutureBuilder: why the Future is stored in a field.** FutureBuilder shows a snapshot of a Future: waiting, error or data. `lib/features/account/about_screen.dart` creates `PackageInfo.fromPlatform()` once in State and passes that to FutureBuilder. If the Future is created inside build, every rebuild starts it again and the screen flickers back to loading.

12. **Streams and cancelling a subscription.** A Stream delivers many values over time, and `listen` returns a StreamSubscription that keeps running until it is cancelled. trip_planner has no streams; in `flutter_data_arrives_later/lib/countdown_screen.dart` the countdown subscription is created in initState and cancelled in dispose. Without cancel the listener calls setState after dispose, which throws, and the stream keeps the State alive.

13. **Null safety: ?, !, ??.** `T?` allows null, `!` asserts non-null and throws if wrong, and `??` gives a default. `lib/features/account/settings_notifier.dart` reads `_prefs.getBool('darkMode') ?? false`. Flow analysis promotes a local after a null check but not a field, which is why I copy a field to a local or use `case final x?` patterns.

14. **JSON int vs double.** `jsonDecode` returns an int for `100` and a double for `100.5`, and neither can be cast to the other. In `lib/features/trips/trip.dart` the budget is read as `field<num>(json, 'budget').toDouble()`, because MockAPI sends whole budgets as ints. `json['budget'] as double` works in tests with `1500.0` and crashes on the real server's `1500`, and on the web int and double are the same JS number, so the bug only shows on Android.

15. **Repository pattern and why screens never see http.** A repository is an interface that hands the app models and hides where they come from. `lib/features/trips/trip_repository.dart` is abstract, with `HttpTripRepository` and `FakeTripRepository`, and only `main.dart` picks one through `USE_FAKES`. Screens and notifiers then never handle status codes or JSON, and the tests and the demo run offline against the fake.

16. **Sealed classes and exhaustive switch.** A sealed class can only be subclassed in its own library, so the compiler knows every subtype. `lib/core/api/api_exception.dart` is `sealed class ApiException`, and `describeError` in `lib/core/widgets/error_message.dart` switches over it with no default. Adding a new subtype breaks the build at every switch, so a new error can't be missed silently, and that is also why all the subclasses live in one file.

17. **Storage: shared_preferences vs secure storage vs files.** shared_preferences is plain key-value for small settings, secure storage puts secrets in the Keychain/Keystore, and files are for larger data. Settings are in `lib/features/account/settings_notifier.dart`, the token goes through `lib/core/storage/flutter_secure_store.dart`, and the country cache is a file in the documents directory in `http_country_repository.dart`. shared_preferences is a readable XML file on Android, so a token there can be read on a rooted phone or from a backup.

18. **Runtime permissions and permanentlyDenied.** On Android 6+ dangerous permissions like the camera are asked at runtime, and the user can grant, deny or deny for good. `lib/features/account/profile_photo.dart` switches on the PermissionStatus and handles `permanentlyDenied` with a dialog that opens app settings. After permanentlyDenied, `request()` returns at once without showing anything, so the only way back is the settings page.

19. **Unit tests vs widget tests, fakes vs mocks.** A unit test runs plain Dart, and a widget test pumps widgets in a test environment without a device. `test/features/trips/trip_test.dart` is a unit test and `test/features/trips/trips_screen_test.dart` is a widget test, both on `FakeTripRepository`. A fake is a small working implementation I wrote; a mock records calls and needs set-up per test, and I use fakes because they check behaviour, not which methods were called.

20. **Release signing, versioning, --dart-define.** A release APK is signed with my own keystore, `version: 1.0.2+3` is versionName+versionCode, and `--dart-define` passes compile-time constants. `android/app/build.gradle.kts` reads the gitignored `key.properties`, and `lib/core/env.dart` is the only reader of `String.fromEnvironment`. Updates must be signed with the same key and have a higher versionCode, and `--dart-define` values are compiled into the APK, so they are config, not secrets.

## A bug

- **Symptom:** after v1.0.1, the + on My trips and "Add to my trips" did nothing; the form never opened.
- **Wrong first guess:** the button handlers, because the screen just stayed put.
- **What found it:** the debug console, which showed a type error: the trip form was pushed with `pushNamed<Trip>`, but `onGenerateRoute` built a `MaterialPageRoute<Object?>`, and the cast to `Route<Trip?>` threw.
- **The fix:** `lib/core/app/trip_planner_app.dart` builds a `MaterialPageRoute<Trip>` for the trip form, and `test/core/app/trip_planner_app_test.dart` taps + and "Add to my trips" and expects the form (commit `c8e4eda`).
- **The habit:** every route that returns a value gets a widget test that taps through it, and I read the console before guessing.

## A design decision

Every repository takes `ApiClient` and sits behind an interface (`lib/features/trips/trip_repository.dart`), and only `main.dart` chooses `Http…` or `Fake…`. The alternative was calling `http.get` from the notifiers or screens, which is fewer files on day one. It would have cost the `USE_FAKES` demo mode and the 35 offline tests, and every screen would have had to handle status codes and JSON itself.

## One thing I would do differently in Lab 2

Before writing a model, I would call the API once by hand and check it is alive and versioned. REST Countries v3.1 was shut down in the middle of the lab, so the catalogue models, the URL and the auth all had to be redone for v5 with a key. With a Postman request saved first (`docs/postman/`) and the fake built from it, the switch would have been one repository class instead of a day.
