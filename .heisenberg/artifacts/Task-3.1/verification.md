# Task-3.1 Verification

| Check | Result |
|---|---|
| Backend tests (15): login creates rider, same Firebase user same account, forged token rejected, `/me` needs a valid token, name and driver-switch rules, seat validation, refresh rotation with reuse detection, logout revokes | VERIFIED: 15 passed |
| Real Firebase adapter: service-account key loads for project `smartride-6d699`; a fake token is rejected with `InvalidIdTokenError` | VERIFIED |
| A real phone OTP token end to end | NOT YET: needs the mobile login screen (Task-4.3) |
| Tests clean up their users | VERIFIED by fixture |
