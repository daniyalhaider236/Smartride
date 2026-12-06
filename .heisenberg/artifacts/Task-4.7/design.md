# Task-4.7 (prototype slice, Phase F3) Save SOS alert

## Purpose
ADR-0006 allows "a basic save SOS alert action only if time remains"; the rehearsal (F2) was clean, so F3 runs.
Delivery to contacts, operators and the dual-vector trigger stay deferred.

## Files
- Backend: `app/services/safety.py`, `app/api/v1/safety.py` (`POST /api/v1/safety/sos`), router, tests
  `tests/test_safety.py`, conftest cleanup; migration `a1f3c9e2b7d4` makes `safety_events.location` nullable.
- Contract 0.1.3: `raiseSos`, `SosRequest`, `SosAlert`, `SosResponse`; Dart client regenerated.
- App: `features/safety/data/sos_repository.dart`, `features/safety/presentation/sos_button.dart`, wired into
  the live trip screen while a trip is in progress (rider and driver); tests in `test/features/safety/`.

## Rules and invariants
- Persist-before-fanout (ADR-0002): the alert is committed first; there is no fanout yet, `notified` is false.
- Idempotent: the phone makes one `client_event_id` per alert and reuses it on retry; the unique
  (reporter, client_event_id) returns the saved alert (200) instead of a second one (201 when created).
- Saved even without location or trip: an emergency must never be rejected for missing GPS (hence the migration).
- A trip may be attached only by its driver or riders (403 otherwise).
- Hold for 2 s to send (prevents pocket presses); solid red per FDR-0002; the confirmation states plainly that
  nobody is notified in the prototype and gives Pakistan's emergency numbers (15 police, 1122 rescue).
