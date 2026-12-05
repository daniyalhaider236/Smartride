# Task-3.11 verification

| Check | Result |
|---|---|
| `pytest tests/test_tracking.py` (4 tests: full driver flow with 403/409 guards, late sample does not move position back, no_show on complete, outsider 403/404, simulated driver drives trip to completion) | 4 passed |
| Full backend suite `pytest -q` | 62 passed |
| `import app.main` | OK |
| Dart client regenerated from contract 0.1.2 (`simulateTrip` present) | OK |

Not verified here: the simulator's real-time pacing in the running server and on the phone (checked with the
mobile task, Task-4.6/4.14). Start-only-on-service-date is not exercised by tests because tests run with
`APP_ENV=development`.
