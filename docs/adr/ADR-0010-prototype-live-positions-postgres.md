# ADR-0010: Live Positions in PostgreSQL and Polling for the Prototype

- **Status:** PROPOSED
- **Archetype:** ADR
- **Date:** 2026-12-05
- **Decision Owner:** Project owner. In a working session on 2026-12-05 the owner chose this option (decisions H-6 and H-8) and asked the agent to proceed; formal acceptance of this record is pending.
- **Would supersede:** ADR-0002 section 2.3 (Redis live GPS cursor) and the WebSocket transport in `packages/contracts/realtime.md`, **for the prototype only**.

## 1. Context and Problem Statement
ADR-0002 keeps the live driver position in Redis (`GEOADD`, 30 s TTL) and the contract streams it over a WebSocket. Redis is not installed on the development computer (Windows, no Docker), and the prototype is due 2026-12-14. Only one test phone is available for the demonstration.

## 2. Decision Drivers
Deadline; nothing new to install; one phone; ADR-0002 already makes PostgreSQL the system of record for telemetry (`trip_locations`).

## 3. Considered Options
| # | Option | Outcome |
|---|---|---|
| 1 | Install Redis (Memurai) and build the WebSocket gateway | Deferred: installation and more moving parts |
| 2 | Store samples in `trip_locations`, read the latest row; clients poll `GET /trips/{id}/position` every 3 s | **Proposed** |
| 3 | Keep positions only in server memory | Rejected: lost on restart, not durable |

## 4. Decision Outcome
- Driver samples are written to `trip_locations` (unique on trip, device, seq; duplicates ignored). The live position is the sample with the latest `event_time`, so late samples never move it backwards.
- Clients poll the trip and its position every 3 s (the documented fallback in `realtime.md`). The WebSocket endpoint is not built for the prototype.
- For a one-phone demonstration a **development-only** simulated driver (`POST /api/v1/dev/trips/{id}/simulate`) drives a trip along its route line, posting positions and rider progress through the same service code a real driver uses. It is mounted only when `APP_ENV=development`.
- Rate limiting (the other Redis role) stays deferred.

## 5. Consequences
- **Positive:** tracking works with the existing database; positions survive restarts; one phone can show a full trip.
- **Negative:** at 3 s per sample one trip writes about 1,200 rows per hour, acceptable for a prototype but not for a fleet. Polling adds up to 3 s of display delay. A simulated driver is not evidence that real GPS collection works in the background.

## 6. 6-Month Reversibility Strategy
Position reads go through one service function (`latest_position`). Moving the cursor to Redis and adding the WebSocket later changes that function and adds a transport, without changing the stored samples or the app's REST calls.
