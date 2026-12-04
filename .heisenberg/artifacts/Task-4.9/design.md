# Task-4.9 Design: Mobile Network and Session Core

- **Generated client:** `packages/contracts/clients/dart` (`smartride_api`) from `openapi.yaml` with openapi-generator 7.28.0 `dart-dio` + built_value; regenerate with `packages/contracts/generate_dart_client.ps1`. Used by the app as a path dependency.
- **Contract change (0.1.1):** `SuccessEnvelope` no longer declares an untyped `data`; each operation's response declares its own. Fixes broken generated code; wire format unchanged.
- **Session:** tokens and a per-install device ID in `flutter_secure_storage` (Keystore). Nothing else persists tokens.
- **Interceptor:** adds `X-Request-ID` and bearer token; on `401 TOKEN_EXPIRED` refreshes once (queued requests reuse the new token) and retries the call once; a failed refresh clears the session and signals the app to return to login.
- **Errors:** `ApiFailure` reads the error envelope code; connection errors become a friendly offline message.
- **Config:** `API_BASE_URL` via `--dart-define`, default `http://localhost:8000` reached over `adb reverse`; cleartext HTTP allowed only in the debug manifest. INTERNET permission added to the main manifest.
