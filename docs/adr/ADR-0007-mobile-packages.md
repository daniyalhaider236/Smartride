# ADR-0007: Additional Mobile Packages

- **Status:** ACCEPTED (2026-12-04)
- **Archetype:** ADR
- **Date:** 2026-12-03
- **Decision Owner:** Project owner, who accepted it in a working session. Co-member and supervisor sign-off are not recorded.

## 1. Context

ADR-0003 names the core Flutter packages. The prototype journey needs capabilities for which no accepted record names a package.

## 2. Decision Drivers

Few dependencies; well maintained; works on Android 8.0 and later; fits Riverpod and clean architecture.

## 3. Considered Options and Proposal

| Need | Platform primitive | Alternatives | Proposed |
|---|---|---|---|
| Routing | `Navigator` 2.0 | `auto_route`, `go_router` | `go_router` |
| Phone login | Platform channels | REST calls to Firebase | `firebase_core`, `firebase_auth` |
| Push | Platform channels | Polling | `firebase_messaging` (after prototype) |
| Local notifications | Platform channels | Push only | `flutter_local_notifications` (named in Genesis Q2.8; after prototype) |
| Permissions | Platform channels | Per-plugin prompts | `permission_handler` |
| Location | Platform channels | `location` | `geolocator` (named in domain 02) |
| Open dialler, SMS, external maps | Android intents through channels | `android_intent_plus` | `url_launcher` |

Platform primitives are rejected mainly because of the time needed to write and maintain native code for two developers.

## 4. Consequences

- **Positive:** the prototype tasks can start without writing native code.
- **Negative:** more third-party plugins to keep compatible.

## 5. Not Yet Verified

Current versions, licences, maintenance status and known security issues were **not** researched before acceptance. Do this and pin versions in Task-4.1, before installing. Later-stage packages are installed only when their task starts.

## 6. 6-Month Reversibility Strategy

Each plugin is used only inside an adapter in `core/` or a feature's `data/` layer, so it can be replaced without changing screens or rules.
