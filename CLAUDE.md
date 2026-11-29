# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Ýolugra: the Flutter mobile app (Android first) of an intercity carpool service in Turkmenistan. It talks to the
Go backend in `../carpool-backend` (contract: its `docs/API_DOCUMENTATION.md`). Languages: Turkmen (default),
Russian, English. Product and design docs are in `docs/` (ARCHITECTURE, BUSINESS_RULES, DEVELOPMENT_SETUP,
LOCALIZATION, TESTING). The admin panel is `../admin_yolugra`.

## Commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # after changing routes (app_router.gr.dart)
flutter gen-l10n                                          # after changing lib/app/localization/arb/*.arb
flutter analyze
flutter test test/unit test/bloc test/widget              # test/integration needs RUN_CONTRACT and a backend
flutter build appbundle --release --dart-define=API_BASE_URL=https://api.yolugra.tech --dart-define=WEBSITE_URL=https://yolugra.tech
```

The build number (after `+` in `pubspec.yaml`) is the Android versionCode and the number the backend's update
policy compares (`X-App-Build`); raise it for every store upload. Without `API_BASE_URL` the app points at
`127.0.0.1:8081`.

Gradle downloads from `plugins.gradle.org`, Maven Central and Google Maven. On a network where they resolve to
`127.0.0.1` or time out, the build fails while resolving plugins; fix the VPN first and stop old daemons
(`android/gradlew --stop`), because a running daemon keeps its DNS answers.

## Architecture

The layering, folders and decisions are in `docs/ARCHITECTURE.md`; the rules below are binding and win over it.
Every user-visible string is in the three ARB files; push texts the backend sends mirror the `note*` keys (see
the backend's `internal/push/text.go`).

## Clean Architecture and Clean Code (strict)

These rules are binding for every change. New code must not add a violation; code that is
touched is brought in line. Existing violations are listed under "Known violations" and are
fixed as separate tasks.

### Layers of a feature

```
lib/features/<feature>/
  domain/
    entities/ or <name>.dart   entities and value objects: plain Dart, immutable, Equatable
    <name>_repository.dart     abstract interface class XRepository
    usecases/<verb_noun>.dart  only for logic beyond one repository call (see below)
  data/
    <name>_repository_impl.dart  implements the domain interface with ApiClient/storage
    <name>_mapper.dart           JSON ⇄ entity: top-level functions xFromJson / xToJson
  presentation/
    bloc/<name>_cubit.dart       Cubit or Bloc; its state in <name>_state.dart
    pages/<name>_page.dart       one @RoutePage per file
    widgets/<name>.dart          one public widget per file
```

A feature that only shows other features' data (a screen) may have `presentation/` alone; its
cubits use the owning feature's domain interfaces.

### Dependency rule

`presentation → domain ← data`. Nothing points outwards.

- `domain/` imports only `dart:*`, `package:equatable`, `package:meta`, other features'
  `domain/`, and `core/` types that are themselves pure (errors, `PageResult`). Never Flutter,
  Dio, storage, JSON, `get_it`, `data/` or `presentation/`.
- `data/` imports `domain/` and `core/` (network, storage). Never `presentation/`.
- `presentation/` imports `domain/`, `core/` and `app/`. **Never `data/`.** Cubits depend on
  repository interfaces and use cases, not on implementations.
- `core/` never imports `features/`. `init/dependency_injection.dart` is the only place that
  names an implementation (`XRepositoryImpl`) and binds it to its interface.
- JSON field names exist only in `data/`. Entities have no `fromJson`, `toJson` or wire
  names; mappers do.

### Use cases

Repository interfaces in `domain/` are mandatory. A use case (`class LaunchBroadcast` with a
single `call` method, in `domain/usecases/`) is added only when there is logic beyond one
repository call: combining repositories, a business rule, a decision. A use case that only
forwards to the repository is not written; the cubit calls the repository interface.

### Presentation

- **Pages** compose: they create their `BlocProvider` (reading dependencies from `sl` in
  `create:` only), lay out widgets and route. No business logic, no repository or ApiClient
  call, no `sl` outside `create:`. A dialog or bottom sheet with its own state is a route too:
  the top-level function that shows it may read `sl` to build its cubit or pass a dependency
  in, and nothing inside its widgets does.
- **Widgets** render state and forward user intent to a cubit. A widget never calls a
  repository, ApiClient, storage or `sl`. A reusable or public widget lives in `widgets/`, one per
  file. A page file holds the page and private widgets of at most ~40 lines each; anything
  larger moves to `widgets/`.
- **Cubits/Blocs** hold screen logic. They import `flutter_bloc`, `equatable` and `domain/`, never
  `package:flutter/material.dart` or `widgets.dart` (no `BuildContext`, no `Color`, no text in a
  language: they expose state, the widget picks the words). State classes are immutable,
  `Equatable`, with `copyWith`.
- Dialogs and pickers live in `widgets/` as functions or widgets returning a value; the page or
  widget passes the value to the cubit.

### Size and shape limits

| What | Limit |
| --- | --- |
| Any file (generated code excluded) | 300 lines |
| Page file | 250 lines |
| `build` method | 80 lines |
| Any other function or method | 40 lines |
| Nesting of `if`/loops inside a function | 3 levels |
| Positional parameters | 3; more become named |

Split by responsibility, not by line count: a section of a form is a widget, a calculation is a
function in `domain/`.

### Clean code

- Names say what a thing is or does (`launchBroadcast`, `freeSeats`), no abbreviations except
  established ones (`id`, `url`, `l10n`). Booleans read as questions (`isAdmin`, `hasMore`).
- No magic numbers or strings: limits, durations, keys and routes are named constants next to
  their owner.
- One reason to change per class. A file that needs "and" to describe it is split.
- Early returns instead of nested `else`. No commented-out code. No `print`; `debugPrint` only in
  `data/` and `core/` for failures that are deliberately swallowed, with a comment saying why.
- Errors are `AppException` with the backend code; the UI shows `errorText(...)`. A `catch` that
  swallows says why in a comment.
- Comments state the reason or the invariant, never repeat the code. Every public class and
  function has a doc comment.
- No duplicated logic: the second copy becomes a shared function or widget in the owning feature
  or `core/`.

### Tests

Every cubit/bloc, mapper and use case has unit tests; a bug fix comes with a test that fails
without it. Repositories are mocked through their domain interface.

### Checks before finishing

All must pass, and the grep checks must print nothing:

```bash
dart format -l 120 --set-exit-if-changed lib test
flutter analyze
flutter test
grep -rnE "^import '.*/(data|presentation)/" lib/features/*/domain
grep -rnE "^import 'package:(flutter|dio|get_it|shared_preferences)" lib/features/*/domain
grep -rnE "^import '.*/data/" lib/features/*/presentation
grep -rnE "fromJson|toJson" lib/features/*/domain
grep -rnE "sl<|sl\(\)" lib/features/*/presentation/widgets
grep -rnE "^import 'package:flutter/(material|widgets)\.dart'" lib/features/*/presentation/bloc
find lib -name '*.dart' ! -name '*.g.dart' ! -name '*.gr.dart' ! -path '*/generated/*' | xargs wc -l | awk '$1>300 && $2!="total"'
```

### Known violations (2026-11-29 audit)

Fix as separate tasks; do not copy these patterns. The layer imports are clean (no `data/` import in
presentation, no Flutter or JSON in domain).

- **Repositories called from pages and widgets, outside a cubit:** `profile/presentation/pages/profile_page.dart`
  (`me()` on refresh), `settings/presentation/pages/settings_page.dart` (locale update; the news switch
  `_NewsSwitch` reads and writes the profile itself), `my_trips/presentation/pages/my_trips_page.dart` (check
  the loaders built at lines ~45 and ~82), `profile/presentation/pages/public_profile_page.dart` (a cubit
  created outside `create:`).
- **`sl` in widgets:** `settings/presentation/widgets/server_address_dialog.dart`,
  `trip_details/presentation/widgets/booking_sheet.dart`.
- **Flutter in a cubit:** `trip_publication/presentation/bloc/publish_trip_cubit.dart` imports
  `material.dart`.
- **Oversized:** `trips/domain/trip.dart` (363 lines; split entities, enums and search query),
  `app/localization/tk_localizations.dart` (341).
- **Screens with several private widgets** worth moving to `widgets/`: `my_trips/.../trip_manage_page.dart` (4),
  `trip_details_page.dart`, `public_profile_page.dart`, `my_trips_page.dart` (3 each).
- **Presentation-only features** `home`, `my_trips`, `trip_details`, `trip_publication`, `trip_search` use the
  `trips` and `bookings` domains; that is allowed by the rules above.
