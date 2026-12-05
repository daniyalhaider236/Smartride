# Task-3.10 Verification

| Check | Result |
|---|---|
| `pytest` (backend) | VERIFIED: 55 passed (4 unit, 5 integration new) |
| Greedy never exceeds seats; hardest rider first; smallest detour preferred | VERIFIED (unit) |
| On-route rider matched; 1-seat driver takes one rider; off-route (7 km) rider not matched; advisory run leaves others open | VERIFIED |
| Rider view: driver first name and vehicle, co-rider count, own entry only; outsider gets 403 on the trip; no phone in payload | VERIFIED |
| Ride becomes `assigned` with `trip_id` | VERIFIED |
| Re-run creates nothing new | VERIFIED |
| After 22:00 lock: unplaced rider `unassigned`; two riders ordered by position along the route | VERIFIED |
| Skipped rider and wrong-direction rider not matched | VERIFIED |
| Return leg uses reversed route; return member shows pickup/drop-off swapped | VERIFIED |
| Past date rejected (422) | VERIFIED |
| Real dev data untouched by tests (0 trips, owner rides unchanged, no test users left) | VERIFIED |
| Concurrent runs racing for the same seat | NOT TESTED under parallel load; relies on row locks + DB CHECK |
