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
