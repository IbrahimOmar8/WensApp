# Wens - Mobile (Flutter)

Android app for caregivers and Alzheimer's patients. See [ARCHITECTURE.md](ARCHITECTURE.md) for structure and conventions.

## Requirements

- Flutter 3.50 or newer (Dart 3.14)
- Android SDK / emulator

## Run

```
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

`10.0.2.2` is the host machine as seen from the Android emulator.

## Checks

```
flutter analyze
flutter test
```

If you edit the `.arb` files, regenerate localizations with `flutter gen-l10n`.

## Auth API contract

- `POST /api/auth/login` with `{ "email", "password" }`
- `POST /api/auth/register` with `{ "fullName", "email", "password", "phone", "role" }`
- Both return `{ "token", "user": { "id", "fullName", "email", "role" } }`, where `role` is `CAREGIVER` or `PATIENT`.

The backend implements these endpoints in Sprint 1.
