# Manual test on real phones

The automated tests do not cover the phone itself. Run this list on two different Android phones (for example one Samsung or Xiaomi with battery saving, and one near-stock) and write the result of each line.

Install: `flutter run --release --dart-define=API_BASE_URL=http://<computer-ip>:8080` with the phone on the same network. Release mode matters, battery rules apply to it.

| # | Test | Expected | Phone A | Phone B |
|---|---|---|---|---|
| 1 | Add a dose two minutes ahead, lock the screen, wait | Alarm sound and notification within 1 minute of the time | | |
| 2 | Same with the app swiped away from recents | Alarm still rings | | |
| 3 | Same with battery saver on | Alarm still rings | | |
| 4 | Same after a phone restart | Alarm still rings (boot receiver) | | |
| 5 | Tap the notification | Reminder screen opens for that dose | | |
| 6 | Airplane mode, press Taken, airplane mode off, open app | Dose is Taken on the web with the time of the press | | |
| 7 | Snooze three times, then a fourth | Fourth is refused, message shown | | |
| 8 | Do not answer for 30 minutes | Dose Missed, alert in the inbox | | |
| 9 | Location consent: refuse | Nothing is sent | | |
| 10 | Location consent: agree, move around | Web Location tab updates within 5 minutes | | |
| 11 | Hold SOS 3 seconds | Alert with position. A short press does nothing | | |
| 12 | Text size set to Largest in Android settings | Patient screens stay usable | | |
| 13 | Arabic language | Right to left layout, no cut text | | |

If an alarm test fails on a phone, note the model and the Android version. Typical fixes: ask the user to allow "Alarms and reminders" and to remove battery optimization for the app, then document it in the user guide.
