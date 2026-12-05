# Task-4.6 (+4.14, +4.5 foreground form) Live trip screen, completion, driver GPS sharing

## Purpose
Mobile side of ADR-0006 journey steps "track" and "complete", on the Task-3.11 API (contract 0.1.2) and the
ADR-0010 proposal (PostgreSQL positions, 3 s polling, dev simulated driver for a one-phone demo).

## Files
- `lib/features/trips/application/trip_progress.dart`: pure rules: next driver step per rider, rider and driver
  headlines, can-complete, completion summary, duration, stale signal (> 60 s).
- `lib/features/trips/presentation/live_trip_screen.dart`: MapLibre map with pickup (primary) and drop-off
  (success) circles and the car circle; polls trip + position every 3 s; driver panel (start, per-rider step
  buttons, complete with a missed-rider warning); rider panel; completion summary; debug-only "Simulate driver".
- `lib/features/trips/presentation/trip_cards.dart`: `OpenTripButton` on rider and driver trip cards.
- `lib/features/trips/data/trip_repository.dart`: get, position, start, complete, markMember, uploadLocations,
  simulate.
- `pubspec.yaml`: `location` ^10.2.0 (ADR-0007's named location package; MIT).

## Driver GPS (Task-4.5, prototype form)
While the live screen is open and the trip is in progress, the driver's phone streams fixes (high accuracy,
3 s, 5 m) into a queue that is flushed with each poll; failed uploads stay queued (max 500) and retry, with
monotonic `seq` per device id so the server dedupes. Not done: background foreground-service sharing when the
app is closed, and OEM battery-optimisation guidance; these remain for Task-4.5 proper.

## Invariants and risks
- The car never moves backwards: the server returns the newest fix by event time.
- GPS sharing stops while the simulated driver runs, so a real and a simulated position never mix.
- Riders see only the driver's first name, car, plate and their own stops (ADR-0006 privacy).
- Risk: polling every 3 s costs battery and data; acceptable for the prototype (ADR-0010 proposal).
