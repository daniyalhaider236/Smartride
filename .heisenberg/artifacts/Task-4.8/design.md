# Task-4.8: dispatcher console (web admin)

Blueprints: documentation FR13-01..03, UC13, TC-13; ADR-0004 (Vite + React + MapLibre + Tailwind, react-query,
Zustand); DDR-0001 §2.3 (sensitive_access_log, append-only); ADR-0010 (polling instead of WebSocket, proposed).

## Backend (`/api/v1/admin/...`)
- `staff_users`: email, scrypt password hash (Python standard library, no new package), role in
  (super_admin, dispatcher, safety_officer), active, failed_logins, locked_until (5 failures -> 15 min lock).
  Staff are created only from the command line, `python -m app.admin_cli create-staff --email --role`, which asks for
  the password with a hidden prompt: the agent never sets or sees a real staff password.
- Login sets an HTTP-only, SameSite=Strict cookie holding a JWT with `role` and `typ: staff` (8 h); Secure in
  production. Rider/driver tokens are never accepted on admin routes and staff cookies never on app routes.
- Alert queue: SOS and anomaly rows from `safety_events`, newest first, filter by status; escalated SOS first.
  Transitions only forward: NEW -> ACKNOWLEDGED -> INVESTIGATING -> RESOLVED; RESOLVED needs a note. Each transition
  is appended to `evidence.history` (who, from, to, when, note). Resolving notifies the commuter through the outbox
  (reporter of an SOS; riders of an anomaly's trip).
- Reveal (FR13-03): `POST /admin/alerts/{id}/reveal` returns the reporter's phone number and first writes a
  `sensitive_access_log` row (actor, target, resource_type PHONE_NUMBER, reason, alert id). Allowed for
  safety_officer and super_admin; a dispatcher gets 403 with the standard envelope (TC-13 step 4). Decision: the
  documentation names three roles and an unauthorised one; least privilege gives phone numbers to safety officers.
  The table is append-only: a trigger rejects UPDATE and DELETE (DDR-0001 "permanently revoked").
  CNIC and photo reveals come with driver verification (FR02); not built here.
- Fleet: trips in progress with the latest position, driver first name, riders on board, open alerts.

## Web app `apps/web-admin`
Vite + React + TypeScript, Tailwind with the FDR-0002 token colours, @tanstack/react-query (polls every 5 s),
Zustand (selected alert, filter), react-map-gl/maplibre with OpenFreeMap tiles, @tanstack/react-virtual for the alert
table. Screens: login; console = map (fleet + alert pins) beside the alert queue; alert panel with history, transition
buttons, note, reveal. Dev server proxies `/api` to the backend so the cookie is same-origin.

## Tests
pytest for auth, roles, transitions, reveal audit, append-only log, notifications; Vitest + Testing Library for the
queue and transitions. TC-13 step 5 (Playwright golden path) is done by hand in the built-in browser: Playwright needs a
separate browser download, not added here.
