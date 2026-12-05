# Task-3.6 Verification

| Check | Result |
|---|---|
| `pytest` (backend) | VERIFIED: 58 passed (3 new) |
| Schedule: generate 20:00, lock 22:00, matching 22:15, timezone Asia/Karachi | VERIFIED (test inspects triggers) |
| A failing job writes `job_runs` failed / SEV-1 with traceback | VERIFIED |
| Lock job runs end to end against the database | VERIFIED |
| Worker starts and logs next run times | VERIFIED: next lock 2026-12-05 22:00+05:00, matching 22:15+05:00, generate 2026-12-06 20:00+05:00 |
| A real night's run | NOT YET observed |
