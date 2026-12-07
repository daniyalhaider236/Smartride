# Task-3.5 (+ completing Task-4.7): dual-vector SOS

Blueprints: documentation FR12-01..03, UC12, TC-12; ADR-0003 §2.3 (Delta D13, Amendment A1); ADR-0002 §2.3.
The save-only SOS (Task-4.7 slice) stays: same endpoint, idempotent on the client alert id.

## Vector 1, server (zero further rider action)
- After the SOS row commits (unchanged), fanout is queued in the same transaction through the outbox (Task-2.7):
  - push (`sos_alert`) to every emergency contact whose phone number belongs to a SmartRide account;
  - SMS (`sos_sms`, new outbox channel `sms`) to every emergency contact, text + live tracking link, expiring
    after 1 hour so a late send never goes out.
- SMS goes through a new port `ISmsProvider`. No provider is chosen yet (owner decision: accounts, billing,
  credentials), so the relay leaves SMS rows pending until a provider is configured; they expire after an hour.
  Plugging a provider in later is one adapter plus a setting.
- Escalation (TC-12 step 5): the worker's 10 s pass marks every SOS still NEW and not reported safe 30 s after it was
  saved as escalated (`evidence.escalated_at`). The dispatcher console (Task-4.8) shows escalated alerts first.
  Server-side, so it holds even when the phone is offline or taken.
- `POST /api/v1/safety/sos/{alert_id}/safe`: the reporter ends the alert (status RESOLVED, `resolution: reporter_safe`).

## Vector 2, phone (works without mobile data)
- Hold 3 s (FR12-01) with escalating haptics at 1 s and 2 s.
- On trigger, at once: send Vector 1 (retried in the background) and open the phone's SMS app to the emergency
  contacts with the message and the live tracking link `<tracking base>/t/<alert id>`. The alert id is a random
  UUID made on the phone, so the link exists before the server has heard anything.
- SOS sheet: call 15 (police), call 1122 (rescue), text contacts again, and a 30 s "I'm safe" countdown.

## Live tracking page
`GET /t/{alert_id}` (public HTML, MapLibre + OpenFreeMap like the app, ADR-0008) polling `GET /api/v1/track/{alert_id}`:
SOS time and place, the trip's latest position, the reporter's first name, status. Valid 24 h after the SOS; the
alert id is a random UUID, so the link is not guessable. Base URL from setting `PUBLIC_BASE_URL`; the app uses
`TRACKING_BASE_URL` (dart-define, default the API base). Until the backend is hosted (deployment task), a contact's
phone cannot open a laptop address: the link format and page are real, reachability comes with hosting.

## Emergency contacts
Table `emergency_contacts` (user, name, phone E.164, position), at most 3 per person (documentation gives no number;
3 keeps the SMS short). `GET`/`PUT /api/v1/me/emergency-contacts` (replace the list). Cached on the phone so the SMS
fallback works offline. Deleted with the account.
