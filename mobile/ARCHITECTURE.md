# Wens Mobile - Architecture

## Decision

Feature-first, pragmatic Clean Architecture.

Each feature has three layers: `domain`, `data`, `presentation`. Dependencies point inward only:

```
presentation  ->  domain  <-  data
```

- `domain`: plain Dart entities and repository interfaces. No Flutter, no Dio, no JSON.
- `data`: DTO models (JSON), remote/local data sources, repository implementations. Maps every exception to a `Failure`.
- `presentation`: screens, widgets and Riverpod controllers. Talks to repository interfaces only.

We do not add a use case class per action. A use case is added only when logic is shared by several screens or is non-trivial (for example, missed-dose rules). Otherwise the controller calls the repository directly. This keeps the code small for a 14-week project while keeping the layers testable.

## Folder layout

```
lib/
  main.dart
  app/            MaterialApp, router (go_router), themes
  core/           config, error model, network (Dio), secure storage, session events, shared providers
  features/
    auth/         domain / data / presentation
    caregiver/    presentation (home, later: medicines, reports)
    patient/      presentation (home, later: reminders, SOS)
  shared/         validators, reusable widgets, failure -> localized text
  l10n/           app_en.arb, app_ar.arb (generated localizations)
test/
  support/        fakes
  features/       tests mirroring lib/features
```

## Conventions

- State: Riverpod (`AsyncNotifier`). Dependencies are provided in `core/providers.dart` and overridden in tests.
- Errors: repositories return `Result<T>` (`Ok` / `Err`) holding a sealed `Failure` (Network, Unauthorized, Forbidden, Validation, Conflict, Server). Screens never see `DioException`.
- Session: the token is kept in secure storage. A 401 clears it and emits a `SessionEvents` event; the auth controller listens, so the network layer does not depend on the auth feature.
- Navigation: go_router with a role-based redirect (caregiver / patient) driven by the auth state.
- Localization: English and Arabic (RTL) through gen-l10n. No hard-coded user-facing strings.
- Themes: a standard caregiver theme and a larger-text patient theme (NFR-03).
- Config: `API_BASE_URL` through `--dart-define`.

## Adding a feature

1. `domain/`: entity and repository interface.
2. `data/`: model, remote data source, repository implementation (map errors to `Failure`).
3. Provide the data source and repository in the feature's providers file.
4. `presentation/`: controller and screens; add strings to both `.arb` files.
5. Add routes in `app/router.dart`.
6. Tests: repository test with a fake Dio adapter, widget test with a fake repository.

## Testing

- Repository tests check JSON mapping and error mapping.
- Widget tests override `authRepositoryProvider` with `FakeAuthRepository` from `test/support/fakes.dart`.
- CI runs `flutter analyze` and `flutter test`.
