# Task-2.7 (with Task-3.8): durable outbox, persist-before-fanout

Blueprints: ADR-0002 §2.3 (commit to PostgreSQL before any fanout), FR11-03, FR12-02, FR14-02, AIDR-0003 §2.3,
roadmap Task-2.7 ("outbox table, persist-before-fanout"). Safety incidents themselves already persist first
(`safety_events`, Task-4.7 slice and Task-5.4); this task adds the outbox that carries their fanout.

## Table `outbox` (migration, reversible)
id, user_id (recipient), kind (`confirm_reminder` | `assignment` | `safety_alert`), title, body, data JSONB,
dedup_key UNIQUE, status (`pending` | `sent` | `no_device` | `expired` | `dead`), attempts, next_attempt_at,
expires_at, last_error, created_at, sent_at. Index on (status, next_attempt_at).

## Enqueue, always in the same transaction as the cause
- `safety_alert`: Task-5.4 incident -> every rider still on that trip (AIDR-0003 §2.3 "sent to commuters").
  Expires after 30 min.
- `assignment` (22:30 notice, FR14-02): binding matching run (after the 22:00 lock only; the advisory run sends
  nothing) -> each rider of that date (driver, car, plate, pickup times, or "no driver found") and each driver
  (riders and first pickup), one message per person per date. Expires at the start of that date.
- `confirm_reminder` (20:00, FR14-02): 20:00 worker job -> each rider with a ride tomorrow, expires at the 22:00 lock.
- `dedup_key` makes enqueue idempotent (re-runs never send twice).

## Not here
SOS push recipients: emergency contacts (Task-3.5, needs a contacts feature) and the dispatcher console (Task-4.8,
reads `safety_events` directly). SOS saving is unchanged.
