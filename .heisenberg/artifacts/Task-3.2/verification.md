# Task-3.2 Verification

| Check | Result |
|---|---|
| `pytest` (backend, local PostgreSQL 18 / PostGIS) | VERIFIED: 34 passed (5 recurrence unit, 14 commute/ride API, 15 existing) |
| Deadline maths: 22:00 PKT previous day = 17:00 UTC; local date rolls at PKT midnight | VERIFIED by unit tests |
| Create round-trips places, days and times; rides generated for today (confirmed, locked) and tomorrow (scheduled) | VERIFIED |
| Repeated listing does not duplicate rides | VERIFIED |
| Silence = confirmed at 22:00 PKT | VERIFIED (clock override) |
| Validation: outside Lahore, too close, return before outbound, past start, bad time format, no days | VERIFIED |
| Overlapping commute -> 409 CONFLICT; non-overlapping allowed | VERIFIED |
| Replace keeps locked rides, regenerates open ones; cancel cancels open rides only; cancelled commute cannot be edited | VERIFIED |
| Another user cannot read a commute (404) | VERIFIED |
| Mobile use of these endpoints | NOT YET: Task-4.4 |
