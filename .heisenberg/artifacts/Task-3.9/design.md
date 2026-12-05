# Task-3.9 Driver availability API

## Purpose
A driver states once where they drive from and to, on which weekdays, inside which outbound and return time
windows, and how many seats they offer. The proximity matcher (Task-3.10) matches confirmed rides against it.

## Files
- `app/services/availability.py`: get and upsert, validation.
- `app/api/v1/availability.py`: `GET`/`PUT /api/v1/driver/availability` (contract 0.1.1, unchanged).
- `app/services/commutes.py`: `validate_route` now takes field names so both features share it.

## Invariants
- One availability row per driver (unique `driver_id`), written by `INSERT ... ON CONFLICT DO UPDATE`.
- Needs a driver profile with an active vehicle (`DRIVER_PROFILE_REQUIRED`).
- Seats offered never exceed the vehicle's seats; the database also checks 1–4.
- Windows: start before end; the return window starts after the outbound window ends.
- Both ends inside Lahore and at least 300 m apart, same rules as rider commutes.
- `is_active=false` pauses the driver without losing the details.
