# ADR-0001: Core Technology Stack & Monorepo Topology

- **Status:** ACCEPTED
- **Date:** 2026-10-12
- **Authors:** Daniyal Haider, Umer Khalid
- **Supervisor:** Dr. Tahir Maqsood
- **Deciders:** Architecture Review Board (Daniyal Haider, Umer Khalid)
- **Supersedes:** N/A

---

## 1. Context and Problem Statement
SmartRide requires an intelligent, multi-surface platform supporting real-time GPS telemetry, recurring carpool scheduling with mathematical multi-objective optimization, mobile applications for commuters and drivers, and an administrative dispatch console. 

The system must satisfy:
1. Low-latency non-blocking I/O for 3-second driver GPS telemetry and WebSocket fanout.
2. Direct, zero-IPC access to Python scientific libraries (DEAP, NumPy, SciPy, Shapely, Scikit-Learn) for route optimization and risk classification.
3. Strict contract alignment between backend APIs, mobile clients, and web dispatchers.
4. Minimal operational complexity for a two-person engineering team.

## 2. Decision Outcome
**Chosen Architecture: Contract-First Modular Monolith in a Monorepo Topology**

### 2.1 Core Stack Specification
- **Backend API:** Python 3.12 + FastAPI running on Uvicorn with `uvloop`.
- **Worker Execution:** Dedicated Worker container running APScheduler 3.x + `ProcessPoolExecutor` (see `ADR-0005`).
- **Database:** PostgreSQL 16 with PostGIS 3.4 spatial extension (see `ADR-0002`).
- **Cache & Telemetry:** Redis 7.x (ephemeral GPS cursor via `GEOADD` and rate limiting via `slowapi`).
- **Mobile Client:** Flutter 3.24+ (Dart) with Riverpod 2.x Clean Architecture (see `ADR-0003`).
- **Web Admin Portal:** Vite + React 18/19 SPA + MapLibre GL JS (see `ADR-0004`).
- **Contracts Layer:** `packages/contracts/` holding OpenAPI 3.0 specs and automated client codegen (`openapi-generator-cli`).

### 2.2 Monorepo Directory Topology
```text
/
├── apps/
│   ├── mobile/         # Flutter application
│   └── web-admin/      # React MapLibre admin portal
├── services/
│   ├── backend/        # FastAPI async API modular monolith
│   └── worker/         # Dedicated APScheduler compute worker
├── packages/
│   └── contracts/      # OpenAPI schemas, Pydantic DTOs, generated Dart/TS clients
└── docker-compose.yml  # Local dev orchestration
```

### 2.3 Contract & Protocol Standardizations
1. **Unified Error Envelope:**
   All HTTP 4xx/5xx responses MUST strictly adhere to the following envelope:
   ```json
   {
     "success": false,
     "error": {
       "code": "STRING_ENUM_CODE",
       "message": "Human-readable message",
       "details": {}
     },
     "meta": {
       "request_id": "req_01j9x...",
       "timestamp": "2026-10-12T16:00:00Z"
     }
   }
   ```
2. **Request Correlation ID:**
   Clients may supply `X-Request-ID` or `X-Correlation-ID`. The ASGI middleware standardizes the value internally as `meta.request_id` across logs, error envelopes, and outgoing headers.
3. **Authentication Interface (Firebase to Backend JWT):**
   - Mobile client completes OTP phone verification via Firebase Auth.
   - Client sends Firebase ID Token to `POST /api/v1/auth/exchange-firebase-token`.
   - FastAPI verifies token with Firebase Admin SDK, extracts phone number, ensures user record in PostgreSQL, and returns SmartRide signed JWT (`access_token`, `refresh_token`).

## 3. Rationale and Justification
- **FastAPI Modular Monolith vs. Microservices:** Microservices introduce distributed transactions, network latency hops, and container orchestration overhead incompatible with a two-person team. A modular monolith provides logical boundary encapsulation with in-process ACID guarantees.
- **Python vs. Java/Node:** Python is non-negotiable due to DEAP (Genetic Algorithm) and Shapely (Geospatial math). Hosting API and algorithms in the same language eliminates polyglot cross-service RPC overhead.

## 4. Consequences
- **Positive:** Single unified language for backend and AI; single pull-request cross-layer verification; sub-10ms query execution via PostGIS.
- **Negative:** Async Python event loop must never execute blocking CPU code. Addressed by isolating compute into `services/worker/` per `ADR-0005`.
