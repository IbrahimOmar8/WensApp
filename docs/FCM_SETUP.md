# Push messages with Firebase (FCM)

The backend already sends push messages through `FcmPushService`. It is used when `WENS_FCM_CREDENTIALS` points to a service account file; otherwise messages are only written to the log (`LoggingPushService`).

## Backend

1. Create a Firebase project and add an Android app with the package name `com.wens.wens_mobile`.
2. Project settings, Service accounts, "Generate new private key". Keep the JSON file out of the repository.
3. Start the backend with `WENS_FCM_CREDENTIALS=/path/to/service-account.json`.
4. Tokens that FCM reports as unregistered are deleted from `device_token`.

Messages sent: missed dose (normal priority), appointment reminders (normal), SOS (high priority).

## Mobile (not done yet)

1. Download `google-services.json` from the Firebase console into `mobile/android/app/`.
2. `flutter pub add firebase_core firebase_messaging`, then add the Google services Gradle plugin as in the FlutterFire guide.
3. After login, get the token with `FirebaseMessaging.instance.getToken()` and send it with `POST /api/devices` `{ "fcmToken": "...", "platform": "ANDROID" }`. Send it again when `onTokenRefresh` fires.
4. Handle a tap on a push of type `SOS` or `MISSED_DOSE` by opening the alerts screen of `data.patientId`.

Step 1 to 4 need the Firebase project, so they are left until it exists.
