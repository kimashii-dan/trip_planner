# Team

Working alone after the pair split, so partner reviews, the second owner/reviewer and the 35 % commit split do not apply.

## Backend

- Catalogue: REST Countries v5, `https://api.restcountries.com/countries/v5` (API key, sent as `Authorization: Bearer`).
- Collection: MockAPI.io, `https://6b1137d91d9340df4e969854.mockapi.io/api/v1/trips` (host from `--dart-define=HOST`, this one by default).

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| lib/core/api, lib/core/env.dart | Daniyar Munsyzbayev | — |
| lib/core/storage | Daniyar Munsyzbayev | — |
| lib/core/widgets, lib/core/app | Daniyar Munsyzbayev | — |
| lib/features/catalogue | Daniyar Munsyzbayev | — |
| lib/features/trips | Daniyar Munsyzbayev | — |
| lib/features/account | Daniyar Munsyzbayev | — |
| test/ | Daniyar Munsyzbayev | — |
| release (android/, ios/, env/, docs/) | Daniyar Munsyzbayev | — |

## Workflow

Every change is made on a `feature/<name>` branch and merged into `main` with `--no-ff`, so each merge commit is one pull request in the history. I merge my own branches.

## Contributions

```
$ git shortlog -sn
(paste on the day of the defence)
```

## Decisions

- Catalogue is REST Countries v5 because v3.1 was shut down; the key comes from a gitignored `env/keys.json` through `--dart-define-from-file` and is read only in `Env`. — Daniyar Munsyzbayev
- Trips live on MockAPI.io, so there is no local server and no cleartext config; the app talks `https://` everywhere. — Daniyar Munsyzbayev
- ApiClient picks the Bearer value by host: the countries key for REST Countries, the login token from secure storage for MockAPI. — Daniyar Munsyzbayev
- Sign-in is fake: `FakeAuthRepository` is the only auth repository, and a password under 8 characters fails as a 401. — Daniyar Munsyzbayev
- `fromJson` reads every field through `field<T>`, so a wrong type names the field, and the repository rethrows it as `BadResponseException('trips.budget: …')`. — Daniyar Munsyzbayev
- Rating is validated as 1–5 only in the form; the list shows whatever the server sends (the seed data has 38). — Daniyar Munsyzbayev
- The list follows the server: save puts the returned item in the list, and delete removes it only after the server says yes. — Daniyar Munsyzbayev
- The sealed `ApiException` and its subclasses share one file, because sealed subclasses must be in the same library. — Daniyar Munsyzbayev
- compileSdk is 37 because `permission_handler_android` requires it; min/target SDK and versions still come from `flutter.*`. — Daniyar Munsyzbayev
