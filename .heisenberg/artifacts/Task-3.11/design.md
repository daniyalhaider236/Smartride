# Task-3.11 (+3.4 prototype form) Trip state API, live positions, simulated driver

## Purpose
ADR-0006 journey steps "track" and "complete": the driver starts a trip, marks each rider's pickup and drop-off,
shares positions, and completes it; riders follow. Decisions H-6 and H-8 (owner, 2026-12-05) are drafted as
ADR-0010 (PROPOSED): positions live in PostgreSQL `trip_locations`, clients poll every 3 s, and a
development-only simulated driver lets one phone demonstrate a full trip.

## Files
- `app/services/tracking.py`: start, member actions, complete, location upload, latest position.
- `app/services/simulator.py`: dev simulated driver (asyncio task in the dev server) and trip reset.
- `app/api/v1/trips.py`: `POST /trips/{id}/start|complete`, `POST /trips/{id}/members/{mid}/{action}`,
  `POST /trips/{id}/locations`, `GET /trips/{id}/position` (contract already in 0.1.1).
- `app/api/v1/dev.py`: `POST /dev/trips/{id}/simulate` (contract 0.1.2).
- `app/api/v1/schemas.py`: `LocationSample`, `LocationBatch`.
- `packages/contracts/openapi.yaml` 0.1.2, `realtime.md` prototype note, regenerated Dart client.
- `docs/adr/ADR-0010-...` (PROPOSED) and index row.

## State rules
- Trip: planned -> in_progress -> completed, driver only. Start is allowed only on the service date, except in
  development (demo on any day).
- Member: waiting -> driver_arrived -> onboard -> dropped_off (onboard may skip arrived). Complete is refused
  while anyone is on board; members still waiting become no_show.
- Ride instance follows: onboard -> in_progress, dropped_off -> completed, no_show -> cancelled.

## Invariants and risks
- Trip and member rows are read `FOR UPDATE` (DDR-0001) so double taps cannot race.
- Samples dedupe on (trip, device, seq). Live position = newest `event_time`, so late uploads never move it back.
  Samples more than 2 min in the future are rejected.
- Only the driver uploads; only the driver and the trip's riders read the position.
- No migration: `trip_locations` and the status columns exist since Task-2.3.
- Risk: the simulator runs in the server process; a restart stops a simulation mid-trip (rerun resets it).
