# Mobile app (Flutter, Android)

Offline-first merchant app. Riverpod for state, go_router for navigation, Drift (SQLite) as the
local source of truth, and synclane for sync (slice 2).

```sh
flutter pub get
flutter gen-l10n      # regenerate lib/l10n/app_localizations*.dart after editing ARB files
flutter analyze
flutter test
flutter run
```

## Localization

- Strings live in `lib/l10n/app_{en,am,om}.arb`. English is the template; `test/arb_parity_test.dart`
  fails if a language is missing a key or a placeholder.
- Flutter has no built-in Material strings for Afaan Oromoo; `lib/app/localization/oromo_fallback.dart`
  supplies English ones for built-in widgets.
- Amharic and Afaan Oromoo strings are first drafts and need review by native-speaking merchants.

## Dates and money

- `core/utils/ethiopian_date.dart` converts Gregorian ⇄ Ethiopian (Amete Mihret) via Julian Day Number.
- `core/utils/money.dart` formats and parses integer santim — no floating point (ADR 0002).
