# Task-3.3 Confirm or skip a ride (22:00 PKT lock)

## Purpose
Each evening the rider says whether they travel tomorrow. Until 22:00 PKT the day before, they may confirm or
skip, and change their mind. After the deadline the choice is final; a rider who said nothing is confirmed
(ADR-0006, DDR-0001).

## Files
- `app/services/commutes.py`: `set_ride_choice` (row locked `FOR UPDATE`).
- `app/api/v1/rides.py`: `POST /rides/{id}/confirm`, `POST /rides/{id}/skip` (contract 0.1.1, unchanged).
- Tests: shared `at` (clock) and `rider` fixtures moved to `conftest.py`.

## Rules
- Only the ride's own rider (`404` otherwise).
- Allowed from `scheduled`, `confirmed`, `skipped`; anything else is `INVALID_STATE_TRANSITION`.
- At or after the deadline: `409 CONFIRMATION_LOCKED` with the final status in details; a still-`scheduled`
  ride is confirmed at that moment (silence means confirmed).
- Repeating a choice returns the same state, so retries are safe. The `Idempotency-Key` header is accepted;
  state-based idempotency makes stored keys unnecessary for these two calls.

## Out of scope
Seat allocation with `SELECT ... FOR UPDATE` on trips (Task-2.5) belongs to the matcher (Task-3.10), where
seats are actually taken.
