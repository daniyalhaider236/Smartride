# Fix: scope the 22:00 ride lock to the request

## Problem (found while checking rehearsal run 1, 2026-12-05)
`lock_due_rides` confirmed every scheduled ride past its deadline, for all riders and all dates. It runs inside
`GET /rides` and every matching run. Tests that move the clock forward therefore confirmed the owner's real
Wednesday to Friday rides (all changed at the moment of a test run). In production a request with a correct clock
would only lock what is due anyway, but a request should not change other riders' rows.

## Change
- `lock_due_rides(session, now, rider_id=None, service_date=None)`: optional scope.
- `list_rides` locks only the caller's rides; `run_matching` locks only the date it matches.
- The nightly worker and the demo seed still lock everything due (real clock).

## Invariant
Silence still means confirmed: any ride is locked before it is read or matched.
