# Trip Planner

A travel planner. You browse countries from REST Countries, open one to see its flag, capital and map link, and add it to your trips. Your trips (dates, budget, notes and a rating) are stored on a MockAPI backend, and you can create, edit and delete them.

| Countries | My trips |
|---|---|
| ![Countries](docs/screenshots/catalogue.png) | ![My trips](docs/screenshots/trips.png) |

## Run

```sh
# offline, against the Fake… repositories (the defence setup)
flutter run --dart-define=USE_FAKES=true

# against the real APIs (env/keys.json is gitignored and holds COUNTRIES_KEY)
flutter run --dart-define-from-file=env/keys.json

# release
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=symbols/1.0.2 \
  --dart-define-from-file=env/prod.json --dart-define-from-file=env/keys.json

flutter test
tool/check_layers.sh
```

## Architecture

1. `lib/core/api`: one `ApiClient` that owns the wire (`Uri.https`, a 10 s timeout, the Bearer header, status mapping and decoding into a sealed `ApiException`).
2. `lib/features/<catalogue|trips|account>`: each has its models, an abstract repository with an `Http…` and a `Fake…` implementation, one `ChangeNotifier`, and its screens.
3. The screens `watch` their notifier and show loading, error with Retry, empty, or data through the shared views in `lib/core/widgets`.
4. Storage: the token is in `flutter_secure_storage`, settings in `shared_preferences`, and the catalogue cache and profile photo in the documents directory.
5. `main.dart` is the composition root. It is the only place that picks `Http…` or `Fake…` (through `USE_FAKES`), and `Env` is the only reader of `--dart-define`.

## Tests

35 tests, all offline, about 7 s: `flutter test` → `00:07 +35: All tests passed!`

## Team

| Area | Owner |
|---|---|
| core (api, storage, widgets, app, env) | Daniyar Munsyzbayev |
| features/catalogue | Daniyar Munsyzbayev |
| features/trips | Daniyar Munsyzbayev |
| features/account | Daniyar Munsyzbayev |
| test/, release | Daniyar Munsyzbayev |

Solo project; see [TEAM.md](TEAM.md).

## Decisions

1. The catalogue uses REST Countries v5, because v3.1 was shut down; the key is passed with `--dart-define-from-file` and read only in `Env`. (Daniyar Munsyzbayev)
2. Trips live on MockAPI.io over `https://`, so there is no local server and no cleartext exception. (Daniyar Munsyzbayev)
3. ApiClient picks the Bearer value by host: the countries key for REST Countries and the stored login token for MockAPI, so no repository or screen sees either. (Daniyar Munsyzbayev)
4. Sign-in is fake: any password of 8 or more characters gets a token after one second, and a shorter one fails as a 401. (Daniyar Munsyzbayev)
5. Every `fromJson` reads fields through `field<T>`, so a wrong type becomes a `BadResponseException` that names the resource and the field. (Daniyar Munsyzbayev)
6. Numbers are read as `num` and converted, because MockAPI sends whole budgets as ints. (Daniyar Munsyzbayev)
7. Search goes through the API's own `names.common?q=` query and runs when the user presses Done, not on every keystroke. (Daniyar Munsyzbayev)
8. The last good country list is saved in the documents directory and shown with an offline banner only when the network fails. (Daniyar Munsyzbayev)
9. The trips list shows the server's answer: a saved item replaces the old one, and a delete removes it only after the server confirms. (Daniyar Munsyzbayev)
10. Rating is validated as 1–5 in the form, but the list shows any value the server sends, so the random seed data (38) does not crash it. (Daniyar Munsyzbayev)

## Analyzer and format

```
$ flutter analyze
No issues found! (ran in 2.7s)

$ dart format .
Formatted 56 files (0 changed) in 0.20 seconds.
```

## Pre-release checklist

- [x] 1. `flutter analyze`: 0 issues (above).
- [x] 2. `dart format .`: no changes (above).
- [x] 3. `flutter test`: 35 passing, offline.
- [x] 4. `tool/check_layers.sh` prints nothing.
- [x] 5. applicationId is `kz.daniyar.trips` (`android/app/build.gradle.kts`).
- [x] 6. `version: 1.0.2+3`; the APK reports `versionName='1.0.2'` (aapt2 dump badging).
- [x] 7. Signed with my own keystore; `key.properties` and `*.jks` are gitignored ([docs/signing.md](docs/signing.md)).
- [x] 8. Built with `--release --split-per-abi --obfuscate --split-debug-info=symbols/<version>`; symbols kept per version.
- [x] 9. `env/prod.json` is used for the release, and About shows the version, mode, `Env.name` and `Env.host`.
- [x] 10. Own adaptive icon, Android 12 splash and app name "Trip Planner".
- [x] 11. Main manifest has only INTERNET and CAMERA; iOS has `NSCameraUsageDescription`.
- [x] 12. Every package has a verdict in [docs/packages.md](docs/packages.md), and `pubspec.lock` is committed.
- [ ] 13. Release APK installed from the file on a real phone over mobile data.
- [ ] 14. GitHub Releases v1.0.0, v1.0.1 and v1.0.2 with the arm64 APK attached, matching [CHANGELOG.md](CHANGELOG.md).
