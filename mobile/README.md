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

## Sprint 1 API (implemented in the backend)

| Method | Endpoint | Role |
| --- | --- | --- |
| POST | `/api/auth/register`, `/api/auth/login` | public |
| POST / GET | `/api/patients` | caregiver |
| GET | `/api/me/patient` | patient (404 until the device is linked) |
| POST | `/api/patients/{id}/invite-code` | caregiver |
| POST | `/api/link` with `{ "code" }` | patient or caregiver |
| GET / PUT | `/api/patients/{id}/profile` | linked user / caregiver |
| GET / POST / DELETE | `/api/patients/{id}/contacts[/{contactId}]` | linked user / caregiver |

Auth responses are `{ "token", "user": { "id", "fullName", "email", "role" } }`, where `role` is `CAREGIVER` or `PATIENT`.
A patient registers a patient account on the device, then links it with the 6-digit code (valid 24 hours, works once).
A second caregiver can join a patient with a new code through the same `/api/link` call.
Errors have the form `{ "message" }`; validation errors add `"fields"`.
