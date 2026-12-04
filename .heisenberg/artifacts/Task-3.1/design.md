# Task-3.1 (+2.1) Design: Phone Login and Profile API

- **Endpoints:** `POST /auth/exchange-firebase-token`, `/auth/refresh`, `/auth/logout`; `GET/PATCH /me`; `GET/PUT /me/driver-profile` (contract Task-1.4).
- **Identity:** `FirebaseIdentityProvider` adapter verifies the ID token with the service-account key (path in `.env`), accepts only `sign_in_provider == phone`. Blocking SDK call runs in a thread.
- **Tokens:** HS256 access JWT, 15 min, claims `sub`, `role`, `typ=access`. Refresh token is an opaque random string stored as SHA-256 hash in `refresh_tokens`, 30 days, **single use with rotation**; reuse of a rotated token revokes all of that user's sessions.
- **Accounts:** upsert by Firebase UID; phone number kept in sync. New users are riders; `is_new` until a display name is set.
- **Roles:** `PUT /me/driver-profile` creates the driver profile and active vehicle and adds the `driver` role; switching `active_role` to driver without a profile returns `DRIVER_PROFILE_REQUIRED`. Drivers start `unverified` (verification deferred by ADR-0006).
- **Privacy:** phone number is never returned by the API; only `phone_verified`.
- **Secrets:** `JWT_SECRET` generated into `.env`; neither secret is logged or committed.
