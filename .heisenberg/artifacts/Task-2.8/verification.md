# Task-2.8 Verification

| Check | Result |
|---|---|
| Seed run against the dev database | VERIFIED: `{'demo_drivers': 1, 'demo_riders': 2}` (one real commute, one real driver route) |
| Matching would place the owner with the demo data | VERIFIED by a rolled-back dry run for Monday 2026-12-07: 4 trips, 6 rider seats, 0 unassigned |
| Automated test | NONE: the seed works on the real dev accounts by design; covered by the dry run above |

## Phase F1 (2026-12-05)
| Check | Result |
|---|---|
| Counts before reset on the dev database | 1 real user, 1 commute, 1 route, 0 skips, 20 upcoming trips, 3 demo users |
| `scripts/dev/reset-demo.ps1`, first run | 3 city drivers, 9 city riders, 1+2 demo around real accounts, 62 trips, 156 seats filled over 8 days; real user, commute and route kept |
| Second run | Identical output and counts (repeatable) |
| Backend `pytest -q` after seeding | 62 passed (matcher tests not skipped: Sunday free) |
Not verified: a run against a brand-new empty database (only `alembic upgrade head` on the existing one).
