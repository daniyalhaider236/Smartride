# Task-5.4 verification

| Check (TC-11 step) | Result |
|---|---|
| `tests/test_corridor.py`: 299 m inside, 301 m outside (metric distance within 1 m) | Passed |
| Step 1: 200 fixes inside with +/-15 m jitter raise nothing | Passed |
| Step 2: DEVIATION_ANOMALY exactly 60 s after leaving (21st fix at 3 s cadence), once; 57 s outside raises nothing | Passed |
| Step 3: UNSCHEDULED_STOP after >= 300 s below 3 km/h outside zones; none while waiting in a pickup zone; parked jitter with no device speed still detected (30 s speed baseline) | Passed |
| Episode identity stable as more fixes arrive | Passed |
| `tests/test_anomalies.py` (real uploads through `POST /trips/{id}/locations`): deviation persisted once across 4 uploads as NEW with no reporter; 15-minute episode over 6 uploads stays one incident (look-back extends to the episode start); leaving twice gives two incidents; unscheduled stop persisted | Passed |
| Step 5: `python -m app.domain.safety.scenarios`, 275 seeded drives in 11 kinds incl. 3 borderline kinds | **98.9%** scenario accuracy; DEVIATION 75 TP / 0 FP / 0 FN; STOP 72 TP / 0 FP / 3 FN; output in `docs/evaluation/anomaly-detection/` |
| Migration `b7e2d4f1c9a3` upgrade, downgrade, upgrade on the development database | Clean |
| Full backend suite | 104 passed |

Misses: 3 of 25 stops lasting 310-340 s in drives without device speed; the 30 s speed baseline delays the start of a
stop, so a stop just over 300 s can fall short. Phones normally report speed; with it these are caught.

Not verified / not built:
- Step 4 (no fanout before commit): there is no fanout yet; incidents commit inside the upload transaction, and the
  dispatcher console (Task-4.8) and push (Task-3.8) will read committed NEW rows.
- Real driving: trips' planned route is the straight start-to-destination line, so real roads that bend more than
  300 m from it would raise false deviations. Needs road-following route geometry before real-road trials.
- The documentation's table name `trip_anomalies`: incidents use the existing `safety_events` table (same types and
  states).
