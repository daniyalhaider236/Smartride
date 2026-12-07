# Task-5.4: deterministic 300 m corridor anomaly engine

Blueprints: documentation FR11-01..03, UC11, TC-11, NFR-02 (>= 95% simulated accuracy); AIDR-0003; ADR-0002 §2.2-2.3.

## Rules (AIDR-0003 §2.1)
- Corridor: every point within 300 m of the trip's planned route polyline. Distance is computed in metres in a local
  metric projection (equirectangular centred on the route; error well under 1 m over a city), which is the same set
  as a 300 m buffer of the polyline in a metric projection (FR11-01). No degree buffering anywhere.
- DEVIATION_ANOMALY: the GPS stays outside the corridor continuously for >= 60 s (an inside fix resets it).
  The documentation equates 60 s with 20 pings at the 3 s cadence; the rule is time-based so slower or bursty uploads
  cannot delay or fake it, and needs at least 2 fixes.
- UNSCHEDULED_STOP: speed < 3 km/h continuously for >= 300 s, with every fix of that stretch outside the scheduled
  zones. Speed is the device's `speed_mps` when sent, otherwise derived from consecutive fixes. Scheduled zones:
  200 m around the trip start, the trip end and each rider's pickup and drop-off (200 m matches the documentation's
  Smart Corner walking radius; the documentation gives no zone size).

## Hot path and persistence (FR11-03, AIDR-0003 §2.2-2.3)
- Pure engine `app/domain/safety/corridor.py`: no I/O, sub-millisecond per fix, never calls a road API.
- After each GPS upload, `services/anomalies.py` evaluates the trip's last 7 minutes of stored fixes (ordered by device
  `event_time`, so late uploads are handled), so the check is stateless and survives restarts.
- Each episode raises one incident: `client_event_id = "<TYPE>:<episode start>"` with a new partial unique index on
  (trip_id, type, client_event_id) for system-raised events (reporter_id NULL); inserts use ON CONFLICT DO NOTHING.
- Incidents go to the existing `safety_events` table (types DEVIATION_ANOMALY / UNSCHEDULED_STOP and status NEW are
  already in its schema; the documentation calls it `trip_anomalies`). They commit with the upload before any fanout.
  There is no fanout yet: the dispatcher console is Task-4.8 and push is Task-3.8.

## Evaluation (TC-11 step 5)
`python -m app.domain.safety.scenarios` runs a seeded simulated suite (normal drives with +/-15 m jitter, real
deviations, short excursions, corridor-edge driving, traffic stops, long stops at and away from zones) and writes a
confusion matrix to `docs/evaluation/anomaly-detection/`.

## Known limit
The prototype's planned route is the straight line from the driver's start to destination (trips.route_line). Real
roads bend, so a real drive can leave a 300 m corridor around a straight line without any deviation. Until trips carry
a road-following route (deferred with Task-5.5 road snapping / route planning), real-road alerts may be false; the
simulated driver follows the line and is unaffected.
