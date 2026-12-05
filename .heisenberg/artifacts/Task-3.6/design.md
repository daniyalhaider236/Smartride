# Task-3.6 (minimal) Nightly worker and schedule

## Purpose
Run the daily timeline without a person (ADR-0005, ADR-0006): 20:00 generate tomorrow's rides, 22:00 lock
tomorrow's choices (silence means confirmed), 22:15 binding matching run for both legs. All times Asia/Karachi.

## Files
- `app/worker/jobs.py`: the three jobs; each opens its own session and commits; failures are written to
  `job_runs` as `failed`, `SEV-1`, with the traceback.
- `app/worker/__main__.py`: APScheduler 3.x `AsyncIOScheduler`, cron triggers in PKT, `coalesce`,
  `max_instances=1`, 15-minute misfire grace. Run with `python -m app.worker` (separate process from the API).
- `scripts/dev/worker.ps1`: start it on the laptop.
- Dependency: `apscheduler` 3.11.3 (MIT), named by ADR-0001/ADR-0005.

## Prototype simplifications (within ADR-0006)
- The worker lives in the backend package (`app/worker`) and shares its services, instead of a separate
  `services/worker` container. No Docker on this machine.
- No 20:00 advisory GA run, no DEAP GA and no process pool; `proximity_v0` is the prototype engine.
  The GA, its watchdog and greedy fallback (Task-3.7) stay deferred.
- Demo trigger (H-5): `POST /dev/matching/run` from Task-3.10, plus this schedule.
