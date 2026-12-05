# Task-2.8 (early, minimal) Demo seed around real accounts

## Purpose
One person testing alone cannot match with themselves. The seed adds demo counterparts so the matching step of
the journey (ADR-0006) can be seen on the phone.

## Files
- `services/backend/app/dev_seed.py` (`python -m app.dev_seed`), `scripts/dev/seed-demo.ps1`.

## Behaviour
- For each real active commute: one demo driver (vehicle, 3 seats) whose route is the commute's pickup to
  drop-off, same weekdays, windows ±30 min around the commute's times.
- For each real driver route: two demo riders at 25% and 60% along it, dropping near the end, pickup 10–15 min
  into the driver's windows, same weekdays.
- Demo users: `firebase_uid` `demo-<hash>`, Pakistani names, no phone number, so they cannot sign in.
- Re-running updates the same demo users (deterministic ids). Refuses to run unless `APP_ENV=development`.

## Later (Phase F)
A fuller fixture set of Lahore commuters for the rehearsal (Task-2.8 proper, Task-5.6).

## Phase F1 addition (2026-12-05): one-command demo state
- `scripts/dev/reset-demo.ps1` runs `alembic upgrade head` then `python -m app.dev_seed --reset --match`.
- City fixture: three fixed Lahore corridors (DHA Phase 5 -> Liberty, Johar Town -> GPO Mall Road,
  Model Town -> UET), one demo driver (3 seats) and three riders along each, Monday to Saturday. Sundays stay
  free so the matcher tests keep running.
- `--reset`: deletes all trips from today on (any account) and every demo account with its data; real riders'
  upcoming rides go back to scheduled/confirmed by their deadline, and a skip stays a skip. Real accounts,
  commutes, driver routes and past trips are kept.
- `--match`: creates rides for the next 7 days, applies the 22:00 lock, and runs matching for each day.
- Development only (`APP_ENV=development` check).
