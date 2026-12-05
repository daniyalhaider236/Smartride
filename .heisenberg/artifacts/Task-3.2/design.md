# Task-3.2 (+2.3) Commutes API and daily ride generation

## Purpose
Riders save a weekly commute (pickup, drop-off, weekdays, outbound and optional return time, validity dates).
The backend turns it into daily ride instances, one per service date and leg, that the confirm/skip and
matching steps work on (ADR-0006 journey steps 3–4).

## Files
- `app/domain/commutes/recurrence.py`: pure rules: weekday mask (bit 0 = Monday), PKT dates, 22:00 PKT
  confirm deadline for the previous day, service dates, validation distance, Lahore service area.
- `app/services/commutes.py`: create, replace, cancel, list; `ensure_rides` (idempotent generation) and
  `lock_due_rides` (silence = confirmed), reused later by the scheduler and matcher.
- `app/api/v1/commutes.py`, `app/api/v1/rides.py` (GET /rides), schemas, router.
- `app/api/deps.py`: `get_now` clock dependency so tests can move time across the lock.

## Contract
Already defined in openapi.yaml 0.1.1: `/commutes`, `/commutes/{id}`, `/commutes/{id}/cancel`, `GET /rides`.
No contract change.

## Invariants
- Generation is idempotent: unique (subscription, date, leg) + `ON CONFLICT DO NOTHING`.
- Rides are never generated for past dates; a ride generated after its deadline is created `confirmed`.
- Locked rides (deadline passed) are never changed by replace or cancel; only open rides are regenerated
  (replace) or cancelled (cancel).
- Both ends inside greater Lahore (`OUTSIDE_SERVICE_AREA`), at least 300 m apart; return after outbound.
- A rider cannot hold two active commutes sharing a weekday over overlapping dates (`CONFLICT`); a rider
  cannot be in two cars on the same leg.
- Coordinates stored as EPSG:4326 points; the distance check here is input validation only (haversine), not
  matching geometry. Matching will use `::geography` (ADR-0002).

## Generation trigger (prototype)
Rides for today and tomorrow are generated when a commute is created or changed, and lazily for the requested
range on `GET /rides` (max 14 days). The nightly worker (Task-3.6) will call the same `ensure_rides` and
`lock_due_rides`.

## Risks
- Lazy locking means a ride's status flips to confirmed when someone next reads it or the scheduler runs;
  the matcher must call `lock_due_rides` first (Task-3.10).
