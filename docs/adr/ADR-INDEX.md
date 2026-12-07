# 🏛️ Architectural Decision Record (ADR) Master Index

> **HEISENBERG OS DECISION GOVERNANCE LEDGER**  
> **Repository:** SmartRide  
> **Status:** RATIFIED & ACCEPTED AUDIT LEDGER  
> **Rule Reference:** `core/rules/03-adr-governance.md`  
> **Last Updated:** 2026-12-04

---

## 1. Decision Records Ledger

| ID | Title | Archetype | Status | Date | Decision Summary | Record File |
|---|---|---|---|---|---|---|
| **ADR-0001** | Core Technology Stack & Monorepo Topology | ADR | **ACCEPTED** | 2026-10-12 | Python 3.12 FastAPI Modular Monolith + Flutter + Contracts Package | [`ADR-0001-core-tech-stack.md`](file:///d:/UBERMENSCH/docs/adr/ADR-0001-core-tech-stack.md) |
| **ADR-0002** | Database Engine, Spatial Indexing & Redis Caching | DDR | **ACCEPTED** | 2026-10-12 | PostgreSQL 16 + PostGIS 3.4 GiST R-trees + Ephemeral Redis Cursor | [`ADR-0002-database-and-spatial.md`](file:///d:/UBERMENSCH/docs/adr/ADR-0002-database-and-spatial.md) |
| **ADR-0003** | Mobile Framework, State & Background Telemetry | ADR | **ACCEPTED** | 2026-10-12 | Flutter 3.24+ Riverpod 2.x Clean Architecture + Android Foreground Service | [`ADR-0003-mobile-architecture.md`](file:///d:/UBERMENSCH/docs/adr/ADR-0003-mobile-architecture.md) |
| **ADR-0004** | Web Admin & Operations Dispatcher Framework | ADR | **ACCEPTED** | 2026-10-12 | Vite + React 18/19 SPA + MapLibre GL JS (Zero Mapbox Fees) | [`ADR-0004-web-admin-framework.md`](file:///d:/UBERMENSCH/docs/adr/ADR-0004-web-admin-framework.md) |
| **ADR-0005** | Background Task Runner & GA Fallback Protocol | ADR | **ACCEPTED** | 2026-10-12 | APScheduler in Isolated Container + ProcessPool + Greedy Matcher Fallback | [`ADR-0005-background-worker.md`](file:///d:/UBERMENSCH/docs/adr/ADR-0005-background-worker.md) |
| **ADR-0006** | 30% Prototype Scope & Interim Decisions | ADR | **ACCEPTED** | 2026-12-03 | One working vertical slice; automatic matching; phone OTP; deferred list | [`ADR-0006-prototype-scope.md`](file:///d:/UBERMENSCH/docs/adr/ADR-0006-prototype-scope.md) |
| **ADR-0007** | Additional Mobile Packages | ADR | **ACCEPTED** | 2026-12-04 | Routing, Firebase Flutter plugins, permissions, location, notifications, link launching | [`ADR-0007-mobile-packages.md`](file:///d:/UBERMENSCH/docs/adr/ADR-0007-mobile-packages.md) |
| **ADR-0008** | Mobile Maps with MapLibre and OpenStreetMap | ADR | **ACCEPTED** | 2026-12-03 | MapLibre + OSM-based tiles in the mobile app; supersedes ADR-0003 map library | [`ADR-0008-mobile-maps-maplibre-osm.md`](file:///d:/UBERMENSCH/docs/adr/ADR-0008-mobile-maps-maplibre-osm.md) |
| **ADR-0009** | PostgreSQL 18 & PostGIS 3.7 for Development | ADR | **ACCEPTED** | 2026-12-04 | Version numbers for development and prototype machines | [`ADR-0009-local-database-version.md`](file:///d:/UBERMENSCH/docs/adr/ADR-0009-local-database-version.md) |
| **ADR-0010** | Live Positions in PostgreSQL & Polling (Prototype) | ADR | **PROPOSED** | 2026-12-05 | trip_locations as live cursor, 3 s polling, dev-only simulated driver; Redis and WebSocket deferred | [`ADR-0010-prototype-live-positions-postgres.md`](file:///d:/UBERMENSCH/docs/adr/ADR-0010-prototype-live-positions-postgres.md) |
| **DDR-0001** | Data Model, Schema Evolution & Concurrency | DDR | **ACCEPTED** | 2026-10-12 | Pessimistic Row Locking (`FOR UPDATE`) + Expand-Contract Migrations | [`DDR-0001-data-model-and-concurrency.md`](file:///d:/UBERMENSCH/docs/adr/DDR-0001-data-model-and-concurrency.md) |
| **AIDR-0001**| Carpool Multi-Constraint Optimizer | AIDR | **ACCEPTED** | 2026-10-12 | DEAP Genetic Algorithm + Integer Chromosome + Baseline Comparison | [`AIDR-0001-carpool-optimizer.md`](file:///d:/UBERMENSCH/docs/adr/AIDR-0001-carpool-optimizer.md) |
| **AIDR-0002**| Hybrid Driver Scoring & Risk Classifier | AIDR | **ACCEPTED** | 2026-10-12 | Blended $\alpha$-decay Scoring + Calibrated Platt/Brier Classifier | [`AIDR-0002-driver-scoring-classifier.md`](file:///d:/UBERMENSCH/docs/adr/AIDR-0002-driver-scoring-classifier.md) |
| **AIDR-0003**| Real-Time Spatio-Temporal Anomaly Engine | AIDR | **ACCEPTED** | 2026-10-12 | Deterministic 300m Shapely Corridor Math + Lazy Google Roads Snapping | [`AIDR-0003-spatial-anomaly-engine.md`](file:///d:/UBERMENSCH/docs/adr/AIDR-0003-spatial-anomaly-engine.md) |
| **FDR-0001** | The Extended Muses Tokens & Ethereal Glass | FDR | **ACCEPTED** (web admin; mobile theme superseded by FDR-0002) | 2026-10-12 | Picasso Design Tokens (`tokens.json`) + Vermeer 6-State Visual Controls | [`FDR-0001-picasso-design-tokens.md`](file:///d:/UBERMENSCH/docs/adr/FDR-0001-picasso-design-tokens.md) |
| **FDR-0002** | Mobile Hybrid Visual Design | FDR | **ACCEPTED** (theme-by-role and bottom tabs amended by FDR-0003 if accepted) | 2026-12-03 | Light Teal Rider Theme + Dark Driver Night Mode + FDR-0001 Token & State Discipline | [`FDR-0002-mobile-hybrid-visual-design.md`](file:///d:/UBERMENSCH/docs/adr/FDR-0002-mobile-hybrid-visual-design.md) |
| **FDR-0003** | Menu Navigation, Chosen Light/Dark Appearance & Illustrated Surfaces | FDR | **PROPOSED** | 2026-12-07 | Top-right menu replaces bottom tabs; Light/Dark/Match phone for every role; code-drawn 3D vehicle banners | [`FDR-0003-menu-navigation-and-appearance.md`](file:///d:/UBERMENSCH/docs/adr/FDR-0003-menu-navigation-and-appearance.md) |

---

## 2. Archetype Legend
- **`ADR`**: Architectural Decision Record (Topology, hosting, runtime, frameworks)
- **`DDR`**: Data Decision Record (Database schemas, normalization, PostGIS indexes, tables)
- **`AIDR`**: AI & Algorithmic Decision Record (DEAP models, classifiers, loss functions, thresholds)
- **`FDR`**: Frontend & Design Decision Record (Design tokens, components, micro-motion, UX state machines)
