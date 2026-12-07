# Task-3.7 verification

| Check | Result |
|---|---|
| `tests/test_watchdog.py` (real spawned processes): GA in a spawned process returns the same plan as in-process (seed 42) | Passed |
| Same file: GA raising -> `error`; `MemoryError` -> `error` with MemoryError in the detail; process killed (`os._exit(137)`, as an OOM kill) -> `crash` | Passed |
| Same file: hung GA stopped at a 3 s watchdog -> `timeout`, returned in under 20 s (process terminated, not waited out) | Passed |
| Same file (TC-06 step 3): matching run whose GA hangs commits the roster through `greedy_baseline` (2 of 2 riders seated), leg detail `reason: timeout`, job run SEV-2 | Passed |
| `tests/test_matching.py` fallback test now expects `greedy_baseline` (the documented fallback) instead of `proximity_v0` | Passed |
| Full backend suite | 87 passed |
| Dry run on the development database (Thu 10 Dec, both legs, spawned GA, transaction rolled back) | `deap_ga_v1`, 50 generations, 24 riders placed, 0 unassigned, 4.7 s including two process starts |

Not verified: a real out-of-memory kill by the operating system (simulated with `os._exit(137)`); the scheduled
22:15 job running inside `python -m app.worker` (same code path as the dry run; the worker was not left running).
Not built here, by design (see design.md): dispatcher alert screen (Task-4.8), commuter push before 22:30 (Task-3.8),
20:00 provisional advisory GA (FR06-03).
