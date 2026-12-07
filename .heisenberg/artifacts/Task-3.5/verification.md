# Task-3.5 verification (also completes Task-4.7)

| Check (TC-12 step) | Result |
|---|---|
| Migration `d4e8b2c6a1f7` (emergency_contacts, outbox SMS channel) upgrade, downgrade, upgrade | Clean |
| `tests/test_sos_fanout.py`: contacts replaced as an ordered list; not-in-full numbers, duplicates and more than 3 rejected | Passed |
| Step 2-3: SOS queues, in its own transaction, a push to the contact who has an account and an SMS to every contact, carrying the live link `/t/<alert id>`, expiring after 1 h; replay queues nothing; relay sends the push now and keeps texts waiting while no SMS provider exists; with a provider they go out | Passed (fake push and SMS providers) |
| "I'm safe": alert RESOLVED, unsent texts stopped, tracking page shows safe; another person cannot mark it | Passed |
| Step 5: escalation 30 s after the SOS, once, never for a resolved alert | Passed |
| Public tracking API: no sign-in, shows name, SOS spot and the car's latest position; unknown id and links older than 24 h give 404; page rejects ids with markup | Passed |
| Account deletion removes emergency contacts | Passed |
| Full backend suite | 117 passed (test_app's throwaway routes moved off `/t`, now the public page) |
| Mobile `tests/features/safety/sos_button_test.dart`: 2 s hold does nothing; 3 s hold saves one alert with trip and location, opens the SMS app to both contacts with the live link, offers tel:15; "I'm safe" calls the server and closes; no tap for 30 s shows the escalation message; offline: SMS still opens, the server alert retries with the same id; +92 number normalising | Passed |
| Mobile `flutter analyze` / `flutter test` | Clean / 37 passed |
| Tracking page in the built-in browser at phone size (temporary preview user, removed afterwards) | Red SOS banner with name and time, SOS spot on the OpenFreeMap map (Johar Town), call 15 / 1122 buttons; after "I'm safe" a green "reported they are safe" banner; a layout gap under the banner found and fixed |

Not verified:
- On the phone: the phone was disconnected from USB during this task. The Samsung Messages app with two recipients,
  the 3 s hold and haptics on the device, and the SOS screen are covered by widget tests only.
- Server-side SMS to contacts: no SMS provider chosen (owner decision); texts wait in the outbox and expire after 1 h.
- A contact's phone opening the link: needs the backend hosted at a public address (deployment task).
- Dispatcher console banner and map focus (TC-12 step 2): Task-4.8.
