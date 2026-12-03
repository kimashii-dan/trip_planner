# Packages

Data from pub.dev on 2026-12-03 for the version locked in `pubspec.lock`. Points are pub points (out of 160).

| Package | Version | Publisher | Released | Platforms | Points | Dependencies | Verdict |
|---|---|---|---|---|---|---|---|
| http | 1.6.0 | dart.dev | 2025-11-10 | all six | 160 | 4 (web, meta, async, http_parser) | The Dart team's own client, small and testable with MockClient, so ApiClient is built on it. |
| provider | 6.1.5+1 | dash-overflow.net | 2025-08-19 | all six | 150 | 3 (nested, flutter, collection) | The course's state tool; stable, tiny, gives watch/read/select. |
| shared_preferences | 2.5.6 | flutter.dev | 2026-10-05 | all six | 160 | Flutter plus federated platform packages | First-party key-value store, right for non-secret settings (dark mode, region, photo path). |
| flutter_secure_storage | 11.2.0 | steenbakker.dev | 2026-09-16 | all six | 160 | Flutter, meta plus federated platform packages | Keystore/Keychain-backed, the only place the token lives; verified publisher and actively maintained. |
| path_provider | 2.1.6 | flutter.dev | 2026-06-15 | Android, iOS, Windows, Linux, macOS | 160 | Flutter plus federated platform packages | First-party; gives the documents directory for the catalogue cache and the profile photo. |
| image_picker | 1.2.4 | flutter.dev | 2026-10-06 | all six | 160 | Flutter plus federated platform packages | First-party camera access for the profile photo. |
| permission_handler | 13.0.2 | baseflow.com | 2026-09-04 | Android, iOS, Windows, web | 160 | Flutter, meta plus federated platform packages | De facto standard for runtime permissions including permanentlyDenied and openAppSettings; needs compileSdk 37 on Android. |
| url_launcher | 6.3.3 | flutter.dev | 2026-10-02 | all six | 160 | Flutter plus federated platform packages | First-party, opens the Google Maps link and returns a bool we check. |
| package_info_plus | 10.2.2 | fluttercommunity.dev | 2026-10-01 | all six | 150 | 10 (ffi, web, http, meta, path, clock, win32, flutter, flutter_web_plugins, platform interface) | Flutter Community standard for version and build number on the About screen. |
| flutter_lints (dev) | 6.0.0 | flutter.dev | 2025-05-27 | all six | 160 | 1 (lints) | The official lint set; we add unawaited_futures and avoid_print on top. |
| flutter_launcher_icons (dev) | 0.14.4 | fluttercommunity.dev | 2025-06-10 | build-time tool | 150 | 7 (args, path, yaml, image, cli_util, checked_yaml, json_annotation) | Build-time only; generates the adaptive Android icon and iOS icons from one PNG. |
| flutter_native_splash (dev) | 2.4.8 | jonhanson.net | 2026-05-29 | build-time tool | 150 | 11 (xml, args, html, meta, path, yaml, image, flutter, ansicolor, universal_io, flutter_web_plugins) | Build-time only; generates the Android 12 splash so we don't hand-edit styles. |
| flutter / flutter_test | SDK | flutter.dev | with Flutter 3.47.2 | — | — | — | The SDK itself and its test framework. |
