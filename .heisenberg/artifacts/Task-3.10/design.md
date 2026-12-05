# Task-3.10 (+2.5) Prototype proximity matcher and trip read API

## Purpose
Turn confirmed rides into shared vehicle trips (ADR-0006 journey step 5), and let riders and drivers read the
result.

## Files
- `app/domain/matching/proximity.py`: pure greedy assignment (engine `proximity_v0`).
- `app/services/matching.py`: candidate query (PostGIS), trip creation, seat locking, pickup ordering, job_runs.
- `app/services/trips.py`, `app/api/v1/trips.py`: `GET /trips?date=`, `GET /trips/{id}` (contract 0.1.1).
- `app/api/v1/dev.py`: `POST /dev/matching/run`, mounted only when `APP_ENV=development` (H-5, see below).

## Matching rule (proximity_v0)
A rider ride and a driver are candidates when, for that weekday and leg:
- the driver's availability is active, runs that weekday and has a window for the leg;
- both rider ends lie within 2 km of the driver's straight route (origin→destination outbound, reversed on
  return), measured with `ST_DWithin(...::geography, 2000)`;
- the pickup lies before the drop-off along the route (`ST_LineLocatePoint`);
- the rider's pickup time is inside the driver's window ±15 min;
- the rider is not the driver.
On the return leg the rider travels from the commute's drop-off back to its pickup.
Greedy: riders with fewest candidates first, then earliest pickup; each takes the smallest-detour driver with a
free seat. Pickup order on a trip follows position along the route.

## Invariants
- Seats: the trip row is locked `SELECT ... FOR UPDATE` before `active_seats` is incremented; the ride row is
  locked and re-checked; the DB CHECK `0 <= active_seats <= capacity` backs this (Task-2.5).
- Idempotent: rides already on a trip are skipped; the trip for (driver, date, leg) is reused (unique).
- Before the 22:00 lock a run is advisory: unplaced riders stay open. After the lock (binding run) unplaced
  riders become `unassigned`. ADR-0005 "no rider left unassigned" vs AIDR-0001 remains an open conflict; the
  prototype reports unassigned riders honestly.
- Privacy: riders see the driver's first name and vehicle and a co-rider count; drivers see riders' first
  names and places; phone numbers never leave the server.
- Each run writes a `job_runs` row with its summary.

## H-5 (demo trigger)
Settled by the owner's instruction to use the suggested prototype answers: a development-only "run matching now"
endpoint plus the 22:15 schedule (Task-3.6).

## Test isolation
The role cannot create databases, so matcher tests use Sunday-only data and skip themselves if any real account
commutes or drives on Sundays.
