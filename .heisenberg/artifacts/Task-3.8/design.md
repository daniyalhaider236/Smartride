# Task-3.8: outbox relay and FCM push

Blueprints: roadmap Task-3.8 ("outbox relay + FCM integration adapter"), FR14-02 (high-priority FCM), ADR-0005
(worker jobs), project profile §12 (vendor SDKs behind adapters), UC05 exception (push failure tolerated).

## Pieces
- Port `INotificationProvider.send(token, title, body, data)`; raises `PushTokenInvalid` (token gone) or
  `PushFailed` (retry). Adapter `adapters/fcm_push.py` is the only module touching `firebase_admin.messaging`;
  high priority, Android channel `smartride_alerts`. Uses the existing service account (no new secret); FCM must be
  enabled in the Firebase project (owner checks if sending fails).
- Table `push_tokens` (user_id, device_id, token, platform, updated_at; unique user+device). API
  `PUT /api/v1/me/push-token`; tokens for a device are deleted on logout; all of a user's on account deletion.
- Relay `services/relay.py` `relay_once`: claims due `pending` rows with `FOR UPDATE SKIP LOCKED` (worker and API
  never send the same row twice), drops expired rows, sends to every token of the recipient, deletes invalid tokens,
  retries failures with backoff 15 s, 1 min, 5 min, 15 min, then `dead`. No token -> `no_device`.
- Runs: worker interval job every 10 s (guaranteed path), plus a nudge after the upload / matching endpoints commit
  (fast path for safety alerts). Both are after commit: persist-before-fanout holds.
- Mobile: `firebase_messaging`; after sign-in ask notification permission (Android 13+, a person taps Allow),
  register the token, refresh on rotation; foreground messages show as an in-app banner; background ones are shown by
  Android on the high-importance `smartride_alerts` channel created at app start.

## Not here
Next-morning in-app banner for missed pushes (UC05 exception), SMS to emergency contacts (Task-3.5).
