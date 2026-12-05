# Task-5.6 Golden-path smoke test and demo script (Phase F2)

## Purpose
Prove the ADR-0006 journey end to end and give the owner a rehearsable demo (decision H-9 stays with the owner).

## Files
- `services/backend/tests/test_journey.py`: one API test over the whole path on Sunday data: log in, role,
  commute, confirm one leg and skip the other, 22:00 lock blocks changes, binding match after the lock, rider sees
  driver, simulated driver drives the trip, trip and ride end completed on both sides.
- `docs/DEMO_SCRIPT.md`: setup commands, the eight on-phone steps mapped to ADR-0006, recovery table, honest
  limits, rehearsal record.
- `services/backend/app/dev_seed.py` (Task-2.8 follow-up): `--match` now matches only through the real
  accounts' next ride day, as the nightly run would, so later days stay open for the skip/confirm step.

## Risks
- The phone part of the rehearsal can only be done by the owner (H-9); two clean runs in a row are required.
