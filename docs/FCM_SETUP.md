# Push messages with Firebase (FCM)

The backend already sends push messages through `FcmPushService`. It is used when `WENS_FCM_CREDENTIALS` points to a service account file; otherwise messages are only written to the log (`LoggingPushService`).

## Backend

1. Create a Firebase project and add an Android app with the package name `com.wens.wens_mobile`.
2. Project settings, Service accounts, "Generate new private key". Keep the JSON file out of the repository.
3. Start the backend with `WENS_FCM_CREDENTIALS=/path/to/service-account.json`.
4. Tokens that FCM reports as unregistered are deleted from `device_token`.

Messages sent: missed dose (normal priority), appointment reminders (normal), SOS (high priority).

## Mobile

The code is in `mobile/lib/features/push/` and is already part of the app:

- `PushListener` (wrapped around the whole app) starts Firebase after login, asks for the notification permission, sends the token with `POST /api/devices`, and sends it again when it refreshes.
- A message that arrives while the app is open is shown as a snack bar. For a caregiver it has an "Open alerts" button. A tap on a notification (app in background or closed) opens the alerts of that patient.
- On logout the token is removed with `DELETE /api/devices/{token}`, so the next person on the phone does not receive these alerts.
- Without `google-services.json` the app builds and runs normally; push is just off (`FirebasePushMessaging.start()` returns false). The Gradle plugin `com.google.gms.google-services` is applied only when the file exists.

What you do once the Firebase project exists:

1. In the Firebase console add an Android app with the package name `com.wens.wens_mobile` and download `google-services.json` into `mobile/android/app/` (the file is in `.gitignore`).
2. `flutter run` or `flutter build apk`. Log in on the phone, then check `select * from device_token` on the server for the new row.
3. Start the backend with `WENS_FCM_CREDENTIALS` and trigger an SOS from a patient phone; the caregiver phone should show the notification, also with the app closed.

Not verified yet: this part could not be built or run in the development container (no Android SDK, no Firebase project). It passes the Flutter analyzer and widget tests with a fake push service.
