# Task-1.6 Verification

| Check | Result |
|---|---|
| `alembic upgrade head` → `downgrade base` → `upgrade head` on `Smartride` | VERIFIED |
| `alembic check`: models and database match | VERIFIED: no new operations |
| Tests: unique ride instance, seat capacity check, geography distance in metres (~6 km), GiST indexes present | VERIFIED: 7 of 7 backend tests pass |
| Warning | A harmless SQLAlchemy "transaction already deassociated" warning appears after the expected IntegrityError in tests |
