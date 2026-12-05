# Task-3.3 Verification

| Check | Result |
|---|---|
| `pytest` (backend) | VERIFIED: 46 passed (5 new) |
| Skip, repeat skip, then confirm with an Idempotency-Key before the deadline | VERIFIED |
| Today's ride (already past deadline) -> 409 CONFIRMATION_LOCKED | VERIFIED |
| At 22:00:01 PKT, skipping tomorrow's untouched ride -> 409, ride reads back confirmed | VERIFIED |
| A skip made before 22:00 stays skipped after the lock | VERIFIED |
| Ride of a cancelled commute -> 409 INVALID_STATE_TRANSITION | VERIFIED |
| Another rider -> 404 | VERIFIED |
| Concurrency (`FOR UPDATE`) | NOT TESTED under parallel load; relies on PostgreSQL row locking |
| Mobile screen | NOT YET: Task-4.12 |
