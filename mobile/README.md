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

## Sprint 2 API (implemented in the backend)

| Method | Endpoint | Role |
| --- | --- | --- |
| GET / POST | `/api/patients/{id}/medications` | linked user / caregiver |
| PUT / DELETE | `/api/medications/{id}` | caregiver |
| POST | `/api/medications/{id}/schedules` | caregiver |
| DELETE | `/api/schedules/{id}` | caregiver |
| GET | `/api/patients/{id}/doses?date=yyyy-MM-dd` | linked user |

A schedule is a time (`HH:mm`) and optional `daysOfWeek` (`MONDAY`...); no days means every day.
Dose rows of today and later days are created on the first request for that day, in the time zone `WENS_TIMEZONE` (default `Africa/Cairo`).
Deleting a medicine or a schedule removes only future pending doses; past doses stay in the history.

Auth responses are `{ "token", "user": { "id", "fullName", "email", "role" } }`, where `role` is `CAREGIVER` or `PATIENT`.
A patient registers a patient account on the device, then links it with the 6-digit code (valid 24 hours, works once).
A second caregiver can join a patient with a new code through the same `/api/link` call.
Errors have the form `{ "message" }`; validation errors add `"fields"`.
