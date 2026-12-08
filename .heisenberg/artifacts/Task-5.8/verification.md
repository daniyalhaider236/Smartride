# Task-5.8 verification

| Check | Result |
|---|---|
| Migration `b8d4f0a2c6e1`: upgrade, downgrade -1, upgrade on the development database | Passed; head is `b8d4f0a2c6e1` |
| TC-08 step 1: no tier before T-45; at T-45 the primary gets `driver_check` and their trip shows `route_check: true` | Passed (`test_tc08_steps_1_to_3_...`) |
| TC-08 step 2: nothing between T-45 and T-30; at T-30 exactly 3 offers, ranked by the Task-5.3 hybrid score; a driver with a poor stored score is left out; primary never offered | Passed |
| TC-08 step 3: backup B accepts -> trip driver, vehicle, capacity and route line move to B; rider gets "New driver" with an ETA; primary told; other offers withdrawn; a later acceptor gets 409; escalation log `primary_alerted, backups_queried, reassigned`; no surge afterwards | Passed |
| TC-08 step 4: all backups decline; at T-20 surge broadcast reaches the remaining route driver and a driver about 2.8 km off the route (outside the 1.5 km backup corridor), nearest first; rider told; at T nobody accepted -> `unfilled`, offers closed, primary keeps the trip, rider told | Passed (`test_tc08_step4_surge_broadcast_then_unfilled`) |
| A surge driver can take the trip | Passed |
| UC08 alternative: primary taps "I'm on my way" after backups were asked -> `primary_resumed`, offers closed, accept refused, no surge | Passed |
| Primary confirmed before T-45 -> never alerted; another driver cannot confirm someone else's trip (404) | Passed |
| Two drivers accept at the same instant in separate transactions -> exactly one wins (row lock) | Passed |
| Worker: `reassign_tick` every 60 s; nightly schedule unchanged | Passed (`test_worker.py`) |
| Repeat runs of `test_reassignment.py` + `test_worker.py` | 4 of 4 passed (before the concurrency test was added), then included in the full suite |
| Full backend suite | 145 passed |
| Contract 0.1.9 validated by openapi-generator; Dart client regenerated | Passed |
| Mobile: `flutter analyze`; `flutter test` (3 new widget tests: route check, backup accept, surge decline) | No issues; 41 passed |

Not verified:
- On the phone: the "On your way?" card and offer cards are covered by widget tests only.
- Real push delivery of the four new kinds: they go through the existing outbox relay, which is tested separately.
- The ETA is an estimate (straight-line distance at 25 km/h), not a routed ETA.
