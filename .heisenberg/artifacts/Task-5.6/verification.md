# Task-5.6 verification

| Check | Result |
|---|---|
| `pytest tests/test_journey.py` | 1 passed |
| Full backend `pytest -q` | 63 passed |
| `scripts/dev/reset-demo.ps1` after the seed change | 16 trips, 42 seats; matched through 2026-12-07 (owner's next ride day, Monday); owner's rides: 2 assigned (Mon), 8 scheduled (Tue to Fri, open for skip) |
| Demo script button names checked against the app source ("Skip", "I'll travel after all", "Change", "Run matching now", "Switch to driver mode", "View trip", "Simulate driver (dev)") | Match |

Not verified: the on-phone rehearsal (H-9, owner). Rehearsal results go in `docs/DEMO_SCRIPT.md` section 6.

## Rehearsal (H-9), owner on the test phone, 2026-12-05
| Run | Result | Evidence |
|---|---|---|
| 1 | Clean | Server log and database: skip/undo, simulated trip completed (46 positions), owner drove own trip through all rider steps to completion |
| 2 | Clean | Same journey after `reset-demo.ps1`; Wednesday to Friday stayed scheduled (ride-lock fix holds); one 401 renewed automatically; no server errors |
Not verified: real driver GPS while moving (the phone was stationary; 3 fixes per run with the 5 m filter).
