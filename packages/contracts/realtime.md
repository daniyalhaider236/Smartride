# SmartRide Real-Time Contract (prototype)

> **Prototype status (ADR-0010, proposed):** the WebSocket below is not built for the prototype. Clients poll `GET /api/v1/trips/{id}` and `GET /api/v1/trips/{id}/position` every 3 s; drivers upload samples with `POST /api/v1/trips/{id}/locations`.

WebSocket endpoint: `GET /ws/v1/trips/{tripId}?token=<access token>`

The token is passed as a query parameter because mobile WebSocket clients cannot always set headers. The server closes with code `4401` if the token is invalid or expired, and `4403` if the caller is not the trip's driver or one of its riders.

All messages are JSON objects with a `type` field.

## Client to server (driver only)

```json
{"type": "location", "device_id": "d-123", "seq": 42,
 "event_time": "2026-12-11T03:05:12Z", "lat": 31.5204, "lng": 74.3587,
 "accuracy_m": 8.0, "speed_mps": 9.4, "heading_deg": 120}
```

Same fields as `LocationSample` in `openapi.yaml`. Duplicates by `(device_id, seq)` are ignored. Riders sending this message are ignored.

## Server to client

| `type` | Payload | When |
|---|---|---|
| `position` | `VehiclePosition` fields | After each accepted driver location |
| `trip` | Full `Trip` as the receiver may see it | After any trip or member state change |
| `ack` | `{"seq": 42}` | To the driver, after a location is stored |
| `error` | `{"code": ErrorCode, "message": string}` | Rejected message; connection stays open |
| `ping` | `{}` | Every 15 s; client replies `{"type": "pong"}` (ADR-0003) |

## Rules

- On connect the server sends the current `trip` and the latest `position` if one exists, so a reconnecting client never depends on missed messages.
- Clients reconnect with exponential backoff and fall back to `GET /api/v1/trips/{id}/position` polling.
- `event_time` is the device fix time; `received_at` is server time (DDR-0001). Late samples are stored but never move the live position backwards.
- Positions older than 60 s are shown as a stale signal by the client.
