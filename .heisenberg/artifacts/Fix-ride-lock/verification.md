# Verification

| Check | Result |
|---|---|
| New test `test_a_request_never_locks_other_riders_rides` | Passes (fails before the fix by construction: the other user's far-future request would confirm the rider's ride) |
| Full backend `pytest -q` | 64 passed |
| All 156 non-test ride rows snapshotted before and after a full test run | Unchanged |
| Repair of rows wrongly confirmed earlier | Not needed: the owner ran "Run matching now" on the phone, which assigned those days |
