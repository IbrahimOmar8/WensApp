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

## Sprint 3: reminders, alerts and appointments

| Screen | Who | Endpoints |
|---|---|---|
| Reminder screen (`/patient/reminder/:doseId`): I took it, remind me in 10 minutes, skip | patient | `POST /api/doses/{id}/action` |
| Today list: tap a pending dose to open the reminder screen | patient | `GET /api/patients/{id}/doses` |
| Doses today, "Mark as taken" for a pending or missed dose | caregiver | `POST /api/doses/{id}/action` |
| Alerts inbox with acknowledge | caregiver | `GET /api/patients/{id}/alerts`, `POST /api/alerts/{id}/ack` |
| Appointments: list, add, delete | caregiver | `/api/patients/{id}/appointments`, `/api/appointments/{id}` |

How reminders work (`lib/features/reminders`):

- `ReminderScheduler` keeps one local alarm for every pending dose of today. `LocalNotificationsScheduler` uses exact alarms, so they ring without internet. The list is synchronised every time Today loads.
- `DoseActionService` sends the answer to the server. If the phone is offline the answer is saved in `PendingActionsStore` with the time it was given, and sent the next time the patient opens the app. The server accepts that time (it is never later than now).
- A snooze schedules a new alarm after 10 minutes; the server allows 3 snoozes.
- Android: the manifest has the notification, exact alarm and boot permissions, and `build.gradle.kts` enables core library desugaring. Debug builds allow plain HTTP to the local backend.

Not covered by the automated tests: the real alarm on a phone (battery saving, reboot, vendor task killers). Check it manually on at least two devices. Push messages (FCM) need a Firebase project and are not connected yet.

## Run against the local backend

1. Start MySQL and the backend (see the root README).
2. Emulator: `flutter run`. The app uses `http://10.0.2.2:8080` by default.
3. Real phone on the same Wi-Fi: `flutter run --dart-define=API_BASE_URL=http://<computer-ip>:8080`.

## Sprint 4: location, SOS and report

| Screen | Who | Endpoints |
|---|---|---|
| Consent dialog, then the position is sent every 5 minutes while the app is open | patient | `POST /api/patients/{id}/location` |
| SOS button: hold for 3 seconds | patient | `POST /api/patients/{id}/sos` |
| Last known location, open in maps | caregiver | `GET /api/patients/{id}/location/latest` |
| Adherence report for 7 or 30 days, share as PDF | caregiver | `GET /api/patients/{id}/reports/adherence` |

- The consent answer is saved on the phone (`LocationConsentStore`). Without consent nothing is sent. The SOS still works: it sends the position if there is one and the alert in any case.
- `PatientSafetyPanel` sends the position only while the app is open. Tracking in the background needs a foreground service; it is left out of this version.
- The server removes location records older than 7 days (BR-07).
- Maps are opened in the Google Maps app or the browser, so no map key is needed. The web dashboard shows an OpenStreetMap frame.
- The PDF is built with the `pdf` package and shared with `printing`. The text is English because the default PDF font has no Arabic letters.

## Push messages

`features/push/` registers the phone with the server and handles incoming messages. It stays off until `android/app/google-services.json` exists. See `docs/FCM_SETUP.md`.
