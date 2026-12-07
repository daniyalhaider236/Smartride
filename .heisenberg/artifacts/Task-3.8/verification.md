# Task-3.8 verification

| Check | Result |
|---|---|
| `tests/test_relay.py` (fake provider, scoped to test users): sends to every registered device of the recipient, never twice; data carries kind and outbox_id | Passed |
| Same file: transient failure retried at 15 s, 1 min, 5 min, 15 min, then `dead` with the last error; invalid token deleted and row `no_device`; expired row dropped unsent | Passed |
| Same file: logout removes that device's push token | Passed |
| `tests/test_worker.py`: relay job scheduled every 10 s next to the 20:00/22:00/22:15 jobs | Passed |
| Tests never run the relay over development data (autouse guard in conftest) | In place |
| Backend 111 passed; mobile `flutter analyze` clean, `flutter test` 34 passed | Passed |
| On the phone (Galaxy A52, 2026-12-08 00:25-00:29): notification permission granted; app registered its token (`PUT /me/push-token` 200, 142-char token stored) | Checked |
| Real FCM send through `relay_once` + `FcmPushProvider` to the owner's own phone: app in foreground -> in-app banner; app in background -> Android heads-up notification with the SmartRide icon | Both delivered (`sent`); screenshots checked; the two test rows were removed afterwards |
| Foreground banner text in dark mode was white on a light banner | Found on the phone and fixed (theme colours; red only for safety alerts) |

Not verified: a real 20:00 or 22:30 push from the scheduled worker (the worker was not left running; the same
relay code sent the test pushes); push to a second account's phone; the UC05 next-morning banner (not built).
