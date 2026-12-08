# Task-3.12 verification (2026-12-09)

| Check | Result |
|---|---|
| Migration `a4c0e6f8b2d3` upgrade, downgrade, upgrade (each run separately) | OK; `alembic current` = head |
| `tests/test_schedules.py` (7): per-day ride generation (Mon two legs, Tue outbound only at 11:00, Wed off, Thu own times); switching back to same times drops the rows and regenerates; both/neither forms, duplicate day and return-before-pickup rejected (422); driver schedule round-trip and validation; matching on Sunday assigns the 11:00 rider to a driver whose Sunday window is 10:30-11:30 and leaves the 07:45 rider unassigned although the driver's Monday window covers 07:45 | 7 passed |
| Full backend suite | 171 passed |
| Contract 0.2.3 `openapi-generator validate` | No issues |
| Dart client regenerated | OK |
| `flutter analyze` | No issues |
| `flutter test` (new `schedule_per_day_test.dart`: per-day read, schedule serialisation, driver draft keeps per-day windows, editor turns days on/off) | 61 passed |
| Backend restarted; `/health` ok; `/openapi.json` has `CommuteDay`, `AvailabilityDay`, `schedule` | OK |

Not verified: the new editors on the phone (needs a build and a hand check).
