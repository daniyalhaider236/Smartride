# Task-3.12 Per-day commute and driver schedules (FR03-01)

## Purpose
Students' timetables differ by day. A rider (and a driver) can now give each weekday its own times, or leave
it off, instead of one time pair for all chosen days. Matching then uses that day's times. Example: Mon 08:00
return 14:00, Tue 11:00 no return, Wed off, Thu 09:30 return 17:00.

## Data
- `commute_day_times(subscription_id, weekday 0-6, outbound_time, return_time?)`, PK (subscription, weekday),
  cascade on delete, check return > outbound.
- `availability_day_windows(availability_id, weekday 0-6, outbound_start/end, return_start/end?)`, PK
  (availability, weekday), same checks as `driver_availability`.
- No rows = the old behaviour: every day in `days_mask` uses the times on the parent row. With rows, each
  running day has exactly one row. `days_mask` and the parent's time columns are still written (mask from the
  days; times from the first day) so the other readers (no-show standby, dev seed, overlap check) keep working.
- Migration `a4c0e6f8b2d3`, reversible (drop tables).

## API (contract 0.2.3)
- `CommuteInput` / `AvailabilityInput`: either `weekdays` + times (unchanged) or `schedule: [{day, ...}]`;
  both or neither is a 422. Duplicate days and bad per-day times are 422 with a day-prefixed message.
- `Commute` / `Availability` responses always carry `schedule` (effective times for every day), plus
  `weekdays` and the first day's times for older clients.

## Behaviour
- `ensure_rides` takes each ride's pickup time from that weekday's row. Replacing a commute rewrites the rows
  and regenerates unlocked rides (as before).
- Matching `_DRIVERS` and reassignment `drv` LEFT JOIN the driver's row for the service date's weekday
  (`ISODOW - 1`); the row's windows replace the defaults. A row with no return window means no return leg
  that day, even when the default has one.
- Rider ride instances already carry their own pickup time, so the candidate filter is unchanged.

## App
- Commute form and route form get "Same every day / Different each day". Per-day mode shows seven rows, each
  with an on/off switch ("Off") and that day's times (commute: pickup, optional return; driver: leave
  earliest/latest, optional return earliest/latest). Validation per day mirrors the server's.
- Home cards show one line when all days match, otherwise a line per day.
- Pausing a driver keeps their per-day windows (the draft carries the schedule).

## Risks
- Overlap check is still by day mask (one active commute per day) — unchanged rule.
- A per-day commute with a single day stored identically to a uniform one shows as "same every day" in the
  form; saving it in that mode drops the rows with no change in behaviour.
