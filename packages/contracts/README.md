# SmartRide Contracts

Single source of truth for the client-server interface (ADR-0001).

| File | Contents |
|---|---|
| `openapi.yaml` | REST API, OpenAPI 3.0.3, prototype scope (ADR-0006) |
| `realtime.md` | WebSocket messages for live trips |

Change the contract first, then the backend, then regenerate the mobile client. Version bumps: additive changes raise the minor version; breaking changes need a new path version.
