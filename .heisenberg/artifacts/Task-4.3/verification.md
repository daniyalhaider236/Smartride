# Task-4.3 + 4.10 Verification

| Check | Result |
|---|---|
| `flutter analyze` | VERIFIED: no issues |
| App tests (14): routing for every session state, phone normalisation, signed-out start on welcome, button states, network refresh | VERIFIED: 14 passed |
| Debug build with Firebase and the Google Services plugin | VERIFIED: built in 8.6 min (first Firebase download) |
| Backend running locally, health OK | VERIFIED |
| Real phone OTP sign-in on the device, profile setup, role switch | PENDING: needs the phone connected and a Firebase test number entered by the owner |
