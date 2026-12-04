# ADR-0003: Mobile Framework, State Architecture & Background Telemetry

- **Status:** ACCEPTED; mobile map library SUPERSEDED by ADR-0008 (2026-12-03)
- **Date:** 2026-10-12
- **Authors:** Daniyal Haider, Umer Khalid
- **Supervisor:** Dr. Tahir Maqsood
- **Deciders:** Architecture Review Board (Daniyal Haider, Umer Khalid)
- **Supersedes:** N/A

---

## 1. Context and Problem Statement
SmartRide requires a mobile application running on commuter and driver smartphones (primarily Android for Lahore demographic, with cross-platform Flutter codebase). The mobile client must:
1. Allow dynamic switching between Rider and Driver modes in a single application binary.
2. Stream reliable driver GPS telemetry every 3 seconds even when the app is minimized or the screen is locked.
3. Survive aggressive OEM background process killing common on budget Android hardware (Xiaomi/MIUI, OPPO, Infinix, Tecno).
4. Provide zero-delay SOS alerting with offline fallbacks.

## 2. Decision Outcome
**Chosen Architecture: Flutter 3.24+ with Riverpod 2.x Clean Architecture**

### 2.1 Framework & State Architecture
- **Framework:** Flutter 3.24+ (Dart 3.5+).
- **Architecture Pattern:** Feature-first Clean Architecture (`presentation/`, `domain/`, `data/`).
- **State Management:** Riverpod 2.x with code generation (`@riverpod`, `AsyncValue`, immutable states with `freezed`).
- **Network Client:** `dio` configured with interceptors for token auto-refresh and `meta.request_id` propagation. Generated DTOs via `openapi-generator-cli`.
- **Local Cache & Storage:** `flutter_secure_storage` for encrypted JWT storage; `hive_ce` (Community Edition) for offline route and profile caching (D21).

### 2.2 Background GPS Telemetry Engine (Delta D15)
- **Background Runner:** Android Foreground Service with continuous sticky notification using `flutter_foreground_task`.
- **OEM Battery Exemption Screen:** Dedicated in-app onboarding gate prompting the driver to grant battery optimization exemption via `ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` and deep links to manufacturer-specific autostart settings (Xiaomi Security app, OPPO battery whitelist).
- **Socket Connectivity:** `web_socket_channel` with exponential backoff heartbeat reconnect (`ping`/`pong` every 15s).

### 2.3 Emergency SOS Dual-Vector Pipeline (Delta D13, Amendment A1)
- **Vector 1 (Server-Side Automated):** Immediate WebSocket / HTTPS POST event sent to backend. Persisted to database and broadcast to dispatcher console and emergency contacts with **zero additional rider action required** (works if rider is incapacitated or phone is confiscated).
- **Vector 2 (Rider-Initiated OS SMS Fallback):** Android SMS Intent pre-populated with commuter emergency message and live tracking URL dispatched via the rider's native SIM card without requiring mobile data.

## 3. Consequences
- **Positive:** Single codebase for iOS and Android; high-performance 60fps map rendering via `google_maps_flutter`; resilient background telemetry on OEM devices.
- **Negative:** iOS background location requires separate Apple developer provisioning certificates; Android prioritized for live campus trials.
