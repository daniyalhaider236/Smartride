# Task-2.8 Verification

| Check | Result |
|---|---|
| Seed run against the dev database | VERIFIED: `{'demo_drivers': 1, 'demo_riders': 2}` (one real commute, one real driver route) |
| Matching would place the owner with the demo data | VERIFIED by a rolled-back dry run for Monday 2026-12-07: 4 trips, 6 rider seats, 0 unassigned |
| Automated test | NONE: the seed works on the real dev accounts by design; covered by the dry run above |
