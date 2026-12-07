# Task-3.7: GA failure watchdog and greedy baseline fallback

Blueprints: documentation FR06-04, UC06 alternative path, TC-06 step 3, Appendix A.1 "assignment guarantee";
ADR-0005 §2.3 (spawn-context process, 120 s watchdog).

## Purpose
The GA (Task-5.1) runs inside the API/worker process today; a hang or a memory blow-up would take the nightly run
with it. Run it in a separate spawned process under a 120-second watchdog. On a crash, timeout or out-of-memory, the
deterministic `greedy_baseline_matcher` plans instead, the run is logged SEV-2 with the reason, and the roster still
commits, so every commuter who can be seated is seated in both paths.

## Files and contracts
- `app/services/optimiser_runner.py`: `run_isolated(pairs, seats_left, seed, timeout_s=120, target=...)` starts one
  `multiprocessing` process with the **spawn** start method (ADR-0005; no fork of the event loop or DB pool), sends
  the result back over a pipe, waits in a thread so the event loop stays free. Outcomes: `ok`, `timeout` (process
  terminated, then killed if needed), `crash` (non-zero exit code, e.g. killed for memory), `error` (exception in the
  GA, including `MemoryError`). Returns a GA `Result` or raises `OptimiserFailed(reason)`.
- `ga.greedy` is renamed in role to the documented `greedy_baseline_matcher` (alias kept); it replaces `proximity_v0`
  as the fallback because the documentation names it. Engine label `greedy_baseline`.
- `matching._plan`: GA via `run_isolated`; on `OptimiserFailed` or any other error, greedy baseline,
  `details = {"fallback": true, "reason": ...}`, job run severity SEV-2.
- Tests and the dev "Run matching now" path: `ISOLATE` switch. Tests run the GA in-process (spawn costs ~1-2 s per
  call on Windows) except the watchdog tests, which force isolation.

## Not in this task (recorded gaps)
- "Dispatcher alert": no dispatcher console exists yet (Task-4.8). The SEV-2 `job_runs` row with its reason is the
  record the console will read; a warning is logged now.
- "Notify every commuter before 22:30": push notifications are Task-3.8.
- 20:00 provisional advisory GA (FR06-03) into a separate provisional table: not built; today the 20:00 job only
  generates rides. To be added with the notification work.

## Risks
- The matching transaction stays open while the GA runs (up to 120 s). Rides are already locked after 22:00, so
  riders cannot change them anyway; no user request waits on these rows in that window.
