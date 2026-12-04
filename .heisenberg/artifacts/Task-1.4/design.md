# Task-1.4 Design: Prototype API Contract

- **Scope:** ADR-0006 journey only. Files: `packages/contracts/openapi.yaml`, `packages/contracts/realtime.md`, `packages/contracts/README.md`.
- **Sources:** ADR-0001 (envelopes, request ID, Firebase exchange), PROFILE §5, DDR-0001, ADR-0006, AIDR-0003 (event vs received time), FDR/Genesis privacy rules (first name only, no phone).

## Decisions made here (internal design)

| Topic | Choice |
|---|---|
| Base path | `/api/v1`; WebSocket under `/ws/v1` |
| Auth | Bearer access token (15 min) + refresh token (30 days) per Genesis Q5.11 |
| Envelopes | Every JSON response wrapped; `meta.request_id` echoes `X-Request-ID` or is generated |
| Coordinates | `{lat, lng}` in WGS 84 decimal degrees on the wire; server stores EPSG:4326 |
| Times | Instants in UTC ISO 8601; commute clock times as `HH:MM` local `Asia/Karachi`; dates `YYYY-MM-DD` |
| Roles | One account, `roles` list and `active_role`; becoming a driver needs a driver profile |
| Ride vs trip | `RideInstance` = one rider, one date, one leg. `Trip` = one vehicle run carrying several riders (ADR-0006 shared vehicle-trip) |
| Matching trigger | `POST /dev/matching/run` exists only when the server runs in development mode; final demo trigger is human decision H-5 |
| Location upload | WebSocket for live pings, HTTP batch for offline flush; both idempotent by `(device_id, seq)` |
| Privacy | Counterparts see first name, vehicle and plate (riders) or first name and pickup (drivers); no phone, gender or CNIC |

## Invariants
- Error responses always use the ADR-0001 envelope and a code from the `ErrorCode` enum.
- Confirm/skip after the 22:00 PKT lock returns `CONFIRMATION_LOCKED`.
- Trip state changes are server-validated; illegal transitions return `INVALID_STATE_TRANSITION`.

## Risks
- Contract will grow; changes after mobile codegen must regenerate clients.
- Live-position store (H-6) is not fixed; the contract hides it behind `GET /trips/{id}/position` and the WebSocket.
