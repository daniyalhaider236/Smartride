# Task-3.9 Verification

| Check | Result |
|---|---|
| `pytest` (backend) | VERIFIED: 41 passed (7 new) |
| Rider without a vehicle gets 403 DRIVER_PROFILE_REQUIRED on GET and PUT | VERIFIED |
| PUT creates, second PUT updates the same row (same id), GET returns what PUT returned; pause with is_active=false | VERIFIED |
| Seats above vehicle seats, reversed windows, return window overlapping outbound, too-close ends -> 422 with field details | VERIFIED |
| Origin outside Lahore -> OUTSIDE_SERVICE_AREA | VERIFIED |
| Mobile screen | NOT YET: Task-4.11 |
