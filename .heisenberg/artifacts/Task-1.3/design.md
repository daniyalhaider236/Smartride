# Task-1.3 / 1.5 Design: Backend Skeleton and Adapter Ports

- **Files:** `services/backend/` (`pyproject.toml`, `app/main.py`, `app/core/{config,envelope,db}.py`, `app/api/v1/router.py`, `app/adapters/ports.py`, tests), `docs/DEPENDENCIES.md`.
- **Settings:** read from the repository-root `.env`; secrets held as `SecretStr` so they never print.
- **Envelopes:** all responses and errors follow ADR-0001; `X-Request-ID` / `X-Correlation-ID` echoed, otherwise generated.
- **Errors:** `AppError(code, message)` from any layer; validation, HTTP and unhandled errors are converted to the envelope. Unhandled errors log the trace and return a generic message.
- **Ports:** identity, geocoding, storage, notifications, SMS as `Protocol`s; vendor SDKs only in adapters (PROFILE §12, LAW of the domain).
- **Database:** one async engine per process, session per request, `SELECT 1` health check.
- **Worker (Task-1.3 part):** deferred to Task-3.6, which creates `services/worker/`.
