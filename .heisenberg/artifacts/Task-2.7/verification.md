# Task-2.7 verification

| Check | Result |
|---|---|
| Migration `c3d9a7e5f2b1` (outbox, push_tokens) upgrade, downgrade, upgrade on the development database | Clean |
| `tests/test_relay.py`: route deviation uploaded -> incident and a `safety_alert` outbox row for the trip's rider, written in the same transaction (pending until the relay runs) | Passed |
| Same file: an enqueue whose transaction rolls back leaves nothing to send (persist-before-fanout) | Passed |
| Same file: binding run after the 22:00 lock queues one `assignment` notice per person; the advisory run before the lock queues none; re-running queues nothing new (dedup_key) | Passed |
| Same file: `confirm_reminder` for tomorrow's open rides, expiring at the 22:00 lock, once per rider | Passed |
| Full backend suite | 111 passed |

Not built here: SOS recipients (emergency contacts, Task-3.5; dispatcher console, Task-4.8).
