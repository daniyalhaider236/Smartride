# Task-4.3 + 4.10 Design: Phone Login, Profile Setup and Role Shells

- **Flow:** splash restores the saved session (`GET /me`) → signed out: welcome → phone → 6-digit code → Firebase sign-in → `exchange-firebase-token` → tokens saved → new users: first name and role choice → drivers: vehicle form (`PUT /me/driver-profile`, then `active_role=driver`) → home shell.
- **Routing:** one pure function `sessionRedirect(state, location)` decides allowed paths; GoRouter re-runs it on every session change.
- **Session state:** loading, signed out (with optional notice after expiry), signed in, server unreachable (splash shows a retry).
- **Phone input:** Pakistani numbers normalised to E.164 (`0300…`, `300…`, `+92…`); other countries accepted with a `+` prefix.
- **Firebase:** `firebase_core` and `firebase_auth` (ADR-0007), Google Services Gradle plugin 4.6.0; Android auto-verification is used when available. Friendly messages for common Firebase errors.
- **Shells:** bottom tabs Home, Rides/Trips, Account. Rider uses the light theme; driver uses the night theme. Account tab switches role (vehicle required first) and signs out (server logout attempted, local sign-out always succeeds).
- **Privacy:** phone number never shown to others; only first name collected.
- **Deferred:** Home and Rides content (Tasks 4.4, 4.11–4.14).
