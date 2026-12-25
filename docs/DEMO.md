# Demo script (about 10 minutes)

Setup before the session: backend running on the laptop (`docker compose up -d`, `cd backend && mvn spring-boot:run`), web dashboard open at http://localhost:5173, one Android phone with the app (patient mode) on the same Wi-Fi, an emulator or a second phone for the caregiver. Use a clean database so the ids and the invitation code are fresh.

| Step | Who | Action | What to point out |
|---|---|---|---|
| 1 | Caregiver (web) | Register, add patient "Hassan Ali" | Roles, validation, English and Arabic switch |
| 2 | Caregiver (web) | Fill the medical profile, add two emergency contacts | Limit of 5 contacts |
| 3 | Caregiver (web) | Add Donepezil 5 mg with a time two minutes from now, and a second time later | One medicine, many times |
| 4 | Caregiver (web) | Press "Generate code" | 6 digits, valid 24 hours |
| 5 | Patient phone | Register as patient, enter the code | Linking (UC-10), the Today list appears with large text |
| 6 | Patient phone | Wait for the alarm. Press "I took it" | Reminder works, status becomes Taken on the web Today tab |
| 7 | Patient phone | Airplane mode on, answer the second reminder with "Skip", airplane mode off, reopen the app | Offline queue: the answer reaches the server with its real time |
| 8 | Patient phone | Do not answer the next reminder | After 30 minutes the dose is Missed and an alert appears in the web Alerts tab (shorten the wait by editing the grace period in `MissedDoseService` for the demo only, or show the recorded run) |
| 9 | Caregiver (web) | Acknowledge the alert, record the missed dose as taken | UC-06, UC-09 |
| 10 | Patient phone | Accept the location question. Hold the SOS button for 3 seconds | Alert with the position in the web inbox, Location tab shows the map |
| 11 | Caregiver (web) | Open Report, print or save the PDF | Adherence per medicine and per day |
| 12 | Anyone | Show Swagger UI at /swagger-ui.html and the test results | 37 backend, 42 mobile and 16 web tests, CI, MySQL job |

Fallback if the phone or network fails: run the same flow in the emulator, and show the recorded video.
