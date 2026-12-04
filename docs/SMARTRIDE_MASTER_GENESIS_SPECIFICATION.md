# ⚗️ SmartRide — Master Genesis Specification (120 Questions & Architectural Decisions)

> **PROJECT:** SmartRide (Intelligent Recurring Ride Scheduling & Carpooling Platform)  
> **INSTITUTION:** COMSATS University Islamabad (CUI), Lahore Campus  
> **DEGREE:** BS Software Engineering — Final Year Project (FYP)  
> **ENGINEERING TEAM:**  
> • **Daniyal Haider** (`fa23-bse-107`) — Group Leader & Backend/Data Architect  
> • **Umer Khalid** (`fa23-bse-188`) — Lead Developer & AI/Mobile Specialist  
> **PROJECT SUPERVISOR:** Dr. Tahir Maqsood  
> **GOVERNANCE:** Heisenberg OS (Stage 0 Genesis Specification)  
> **STATUS:** Complete & Consolidated (Includes Revisions D1–D23 & Amendments A1–A3)

---

## 🏛️ Executive Architectural Summary

**SmartRide** is engineered as an intelligent, contract-first recurring commute and carpooling ecosystem structured within a unified monorepo that pairs a single cross-platform Flutter mobile application (governed by Riverpod Clean Architecture, dynamic Rider/Driver role switching, adaptive Android foreground GPS tracking, and OEM battery-killer bypass screens) with an open-source Vite and React 18 administrative dispatch portal powered by WebGL-accelerated MapLibre GL JS vector tiles. At its core, an asynchronous Python 3.12 FastAPI modular monolith orchestrates all REST endpoints and live WebSocket streams, authenticated via HTTP-only JWTs and serving as the single source of truth whose auto-generated OpenAPI specification mechanically compiles into typed Dart and TypeScript clients to completely eliminate cross-developer schema drift between backend and mobile engineering. Data integrity and high-frequency spatial operations are grounded in a dual-tier persistence architecture combining PostgreSQL 16 and PostGIS—which provides strict ACID consistency, pessimistic row locking (`SELECT ... FOR UPDATE`) to eliminate concurrent seat overbooking, and sub-millisecond GiST R-tree spatial indexing—with an in-memory Redis layer dedicated to ingesting live driver telemetry (`GEOADD`), pub/sub message broadcasting, sliding-window rate limiting, and token revocation. Heavy computational intelligence is decoupled into a dedicated background worker container running APScheduler and a process pool, executing a two-phase nightly carpooling schedule (a provisional run at 20:00 followed by a binding run at 22:15 after the commuter skip deadline) driven by a multi-constraint DEAP Genetic Algorithm benchmarked against greedy baselines, an inverse-exponentially decaying hybrid scoring mechanism anchored in calibrated Logistic Regression, a predictive no-show risk classifier, and historical probabilistic departure buffers ($\mu + 1.65\sigma$). Commuter safety, operational trust, and Human-Computer Interaction are preserved through a local, deterministic 300-meter Shapely corridor anomaly detection engine, a persist-before-fanout SOS distress architecture, strict database-enforced PII shielding for women-only rides, transparent inDrive-style fare bargaining calibrated against a market-fair fuel index, and a simulated escrow ledger—all unified under Heisenberg's high-contrast Ethereal Glass visual archetype and sub-2-second GOMS/KLM booking efficiency.

---

## 📊 Core Technology Stack Matrix

| Subsystem | Technology Selection | Justification & Architectural Role |
|---|---|---|
| **Mobile Client** | **Flutter (Dart 3)** | Single cross-platform codebase with dynamic Rider/Driver role switching. Eliminates dual-repo drift for a 2-developer team. |
| **Mobile Architecture** | **Riverpod 2.x + Freezed** | Compile-time dependency injection, immutable domain states, auto-disposing socket channels. |
| **Mobile Maps & Tracking** | **`google_maps_flutter` + Foreground Service** | Industry-standard road accuracy in Lahore. Android Foreground Service with explicit OEM battery optimization bypass. |
| **Web Admin Portal** | **Vite + React 18 + TypeScript** | High-performance SPA command center; zero SSR/SEO overhead; instant Hot Module Replacement. |
| **Web Map Engine** | **MapLibre GL JS** | Open-source, WebGL-accelerated vector rendering; zero per-MAU billing or proprietary API paywalls. |
| **Backend Framework** | **Python 3.12 + FastAPI** | Native asynchronous I/O, auto-generating OpenAPI 3.0 specs; unifies backend and AI runtime in one language. |
| **Database & GIS** | **PostgreSQL 16 + PostGIS** | Spatial GiST R-Tree indexing (`ST_DWithin`, `ST_Buffer`, `ST_LineLocatePoint`), ACID transactions with row-level locks. |
| **Real-Time & Cache** | **Redis** | In-memory RAM spatial ingestion (`GEOADD`), Pub/Sub event bus, token revocation, sliding-window rate limiting. |
| **Background Worker** | **APScheduler + ProcessPool** | Dedicated worker container running the nightly two-phase DEAP GA and ML batch scoring off the main event loop. |
| **AI / Carpool Optimizer** | **DEAP (Genetic Algorithms)** | Integer-encoded chromosome, strict feasibility filtering, multi-objective fitness evaluated against greedy baselines. |
| **ML Scoring & Risk** | **Scikit-Learn (Calibrated Logistic Regression)** | Tabular probability calibration via Platt scaling / Brier score; Random Forest offline challenger. |
| **Anomaly Detection** | **Shapely Geometry (Deterministic)** | 300m spatial polyline corridor + Fréchet distance running locally; zero third-party API latency dependencies. |
| **API Contract Pipeline** | **OpenAPI-First Codegen** | FastAPI spec auto-generates Dart classes and TypeScript types inside a unified monorepo. |
| **File Storage** | **Cloudflare R2** | S3-compatible private object storage for driver CNIC/licenses with zero egress fees and signed temporary URLs. |
| **UI Design System** | **Ethereal Glass / Luxury Tech** | Dark OLED canvas (`#050505`), Electric Emerald accents (`#00E599`), Double-Bezel cards, concentric radius math. |

---

# 🌐 DOMAIN 01: Frontend & Web (Admin / Dispatcher Portal)

#### Q1.1: Scope & Primary Role of the Web Portal
* **Selected Decision:** **Option A: Full-featured Admin & Operations Portal.**
* **Specification:** Serves as the operational command center: 1) Verifying driver credentials (CNIC, driving license, vehicle fitness); 2) Managing recurring subscription pools; 3) Monitoring live fleet telematics on an interactive map; 4) Triaging real-time route deviation anomalies and emergency SOS alerts; 5) Auditing fare negotiations and weekly settlement ledgers.
* **Architectural Note (D8):** The web admin portal is phased *after* the core mobile + backend commute loop (scheduled for March 2027) so it does not starve mobile development.

#### Q1.2: Framework & Runtime Selection
* **Selected Decision:** **Option B: Vite + React 18 SPA with TypeScript (Pinned to React 18/19 LTS).**
* **Specification:** Admin portals are authenticated, dynamic single-page command centers that do not benefit from SEO or SSR overhead. Vite provides instantaneous HMR, tiny build bundles, strict TypeScript compilation, and direct, persistent WebSocket integration.

#### Q1.3: Real-Time Geospatial Map Rendering Engine
* **Selected Decision:** **MapLibre GL JS via `react-map-gl/maplibre` with free vector tiles (OSM / Protomaps / MapTiler free tier).**
* **Specification (Revision D1):** Mapbox GL JS v2+ enforces proprietary per-MAU billing and telemetry. MapLibre is the open-source community fork (API-compatible), 100% free, and self-hostable. Leverages WebGL for 60fps marker rotation, vehicle heading interpolation, and dynamic corridor buffer rendering.

#### Q1.4: Real-Time Telemetry & Socket Protocol
* **Selected Decision:** **Option A: Native WebSockets connected to FastAPI gateway with Redis Pub/Sub backend.**
* **Specification:** Bi-directional WebSockets allow dispatchers to push commands and receive streaming telemetry with sub-50ms latency. Redis Pub/Sub acts as the distribution bus.

#### Q1.5: State Management & Server Synchronization
* **Selected Decision:** **Option A: TanStack Query (React Query) for server cache + Zustand for local UI state.**
* **Specification:** TanStack Query handles server caching, optimistic updates, and background refetching; Zustand manages ephemeral UI state (selected vehicle, map filter toggles, audio alert mutes) with zero boilerplate.

#### Q1.6: UI Component Library & CSS Architecture
* **Selected Decision:** **Option A: Tailwind CSS + shadcn/ui (Radix UI primitives).**
* **Specification:** Aligns with Heisenberg's Picasso token engine. Radix UI provides unstyled, accessible keyboard-navigable primitives (dialogs, dropdowns, tooltips), while Tailwind CSS enforces mathematical design tokens (`tokens.json`).

#### Q1.7: Admin Authentication & Role-Based Access Control (RBAC)
* **Selected Decision:** **Option B: JWT with HTTP-only Secure Cookies issued directly by FastAPI backend with RBAC.**
* **Specification:** Eliminates third-party auth dependencies. FastAPI issues cryptographic JWTs carrying user claims (`role: super_admin | dispatcher | safety_officer`). Stored in `SameSite=Strict`, `HttpOnly` cookies to prevent XSS token theft.

#### Q1.8: Live Route Anomaly Alerting & Audio/Visual Signifiers
* **Selected Decision:** **Option A: Persistent pulsing red banner + distinct audio beacon + auto-focusing map viewport + Persistent Alert Queue.**
* **Specification (Revision D22):** The dashboard flashes an urgent red banner with vehicle ID, plays an unobtrusive audio signifier (with mute toggle), and centers the camera on the vehicle. Crucially, alerts are appended to a persistent alert queue with acknowledgment state machines (`NEW` $\to$ `ACKNOWLEDGED` $\to$ `RESOLVED`) so notifications are never lost.

#### Q1.9: Driver Document Verification & Onboarding Workflow
* **Selected Decision:** **Option A: Dedicated side-by-side review interface with high-res document viewer and macro rejection actions.**
* **Specification:** Left pane displays driver-submitted form fields; right pane displays high-res scans with pan/zoom/rotate. 1-click approval buttons and canned rejection reasons ("CNIC expired", "Vehicle model mismatch", "Blurry license scan") ensure fast, auditable turnaround.

#### Q1.10: Subscription Management & Recurring Route Visualization
* **Selected Decision:** **List-first capacity table view (interactive Gantt timeline deferred to Phase 2).**
* **Specification (Revision D22):** High-density tabular list showing driver capacity bands and route corridors. Commuter subscriptions are linked to vehicle clusters, immediately revealing unfulfilled demand corridors.

#### Q1.11: Bidding & Fare Negotiation Monitoring
* **Selected Decision:** **Option A: Live audit view showing rider offers, driver counter-offers, and deviation from Market-Fair baseline.**
* **Specification:** Allows operations to detect algorithmic anomalies, predatory pricing, or driver cartels. Bids deviating by $> 30\%$ from the calculated fuel-index baseline are automatically flagged for review.

#### Q1.12: University & Campus Route Clustering Visualization
* **Selected Decision:** **Option A: Clustered map overlay showing pick-up points, drop-off sequence, detour path, and vehicle capacity utilization percentage.**
* **Specification:** Visual verification of the GA optimization. Dispatchers can inspect any carpool group to see pickup order ($P_1 \to P_2 \to P_3$), cumulative detour distance, and gender constraint status before assignments lock.

#### Q1.13: High-Density Data Tables & Filtering Capabilities
* **Selected Decision:** **Option A: TanStack Table (headless) with column sorting, fuzzy search, multi-filter, and CSV/Excel export.**
* **Specification:** Enables dispatchers to filter 1,000+ commuters by Campus ("COMSATS Lahore"), Sector ("Wapda Town"), Gender Preference, Subscription Status, and Punctuality Score.

#### Q1.14: Performance & Table Virtualization
* **Selected Decision:** **Option A: Virtualized DOM rendering using `@tanstack/react-virtual` for rows and WebGL for map points.**
* **Specification:** Only visible rows ($\sim 20$ elements) are mounted in the browser DOM, keeping RAM consumption under 60MB and rendering at 60fps regardless of table size.

#### Q1.15: Form Management & Validation Seams
* **Selected Decision:** **OpenAPI-First Codegen: Zod schemas mechanically derived from the auto-generated FastAPI OpenAPI specification.**
* **Specification (Revision D6):** Eliminates hand-mirroring between Python and TypeScript. React Hook Form validates forms using Zod schemas automatically compiled from FastAPI Pydantic models.

#### Q1.16: Dark Mode & Aesthetic Archetype
* **Selected Decision:** **Option A: Ethereal Glass / Luxury Tech command center feel.**
* **Specification:** Deep OLED canvas (`#050505`), hairline borders (`white/10`), emerald green accents (`#00E599`), and double-bezel cards (`backdrop-blur-2xl`).

#### Q1.17: Security, Session Expiry & Audit Logging
* **Selected Decision:** **Option A: Immutable Admin Action Log in PostgreSQL (`sensitive_access_log`).**
* **Specification (Revision D9 & D22):** Every administrative action generates an audit record (`admin_id`, `action_type`, `target_entity_id`, `payload_diff`, `ip_address`, `timestamp`). Admin views of sensitive gender or CNIC records are permanently audited.

#### Q1.18: Testing & Quality Verification Strategy
* **Selected Decision:** **Option A: Playwright for E2E critical path tests + Vitest for utility unit tests.**
* **Specification (Revision D20):** Automated Playwright tests run against the golden path: Admin Login $\to$ Driver Document Review $\to$ Live Map Load $\to$ Anomaly Alert Acknowledgment.

#### Q1.19: Build Tooling & Environment Configuration
* **Selected Decision:** **Option A: Vite with TypeScript strict mode enabled (`noImplicitAny: true`, `strictNullChecks: true`).**
* **Specification:** Sub-second build times, strict static typing to prevent runtime null pointer crashes, and zero legacy Webpack configuration baggage.

#### Q1.20: Hosting & Production Deployment Target
* **Selected Decision:** **Option B: Multi-container Docker Compose deployed on a Linux VPS.**
* **Specification:** Nginx reverse proxy serves static Vite assets from `/var/www/html` and proxies `/api` and `/ws` to FastAPI.

---

# 📱 DOMAIN 02: Mobile Application (Rider & Driver Experiences)

#### Q2.1: Mobile Framework & Single vs. Dual Codebase
* **Selected Decision:** **Option A: Single Flutter app with dynamic Role Switching (Rider mode vs. Driver mode toggled from user profile).**
* **Specification:** A single Dart codebase for a 2-developer team prevents dual-repo drift and allows shared domain models, networking layers, design tokens, and authentication logic.

#### Q2.2: Architecture & State Management Pattern
* **Selected Decision:** **Option A: Flutter Riverpod (2.x) with Clean Architecture (Domain, Data, Presentation layers with Freezed immutable models).**
* **Specification:** Riverpod offers compile-time safety, zero build-context dependencies, seamless testing mocks, and auto-disposal of socket streams.

#### Q2.3: Map Rendering & Geospatial SDK
* **Selected Decision:** **Option A: Google Maps Flutter Plugin (`google_maps_flutter`) using official Google vector tiles.**
* **Specification:** Industry standard in Pakistan with 100% address accuracy, local landmark coverage, native polyline rendering, and smooth marker rotation.

#### Q2.4: Background GPS Location Tracking (Driver App)
* **Selected Decision:** **Android Foreground Service (`flutter_background_service` / `flutter_foreground_task`) as primary target; iOS best-effort.**
* **Specification (Revision D5 & D15):** Android dominates Lahore's device landscape. Uses a persistent Foreground Service notification ("SmartRide Captain Active"). Crucially, includes an **in-app OEM battery-optimization exemption screen** (deep-linking to MIUI, ColorOS, and Transsion settings) to prevent aggressive Chinese OS battery killers from terminating GPS pings.

#### Q2.5: GPS Transmission Throttling & Battery Conservation
* **Selected Decision:** **Option A: Dynamic adaptive throttling: Every 3 seconds if moving ($> 20\text{ km/h}$); every 10 seconds if stationary; or whenever heading changes by $> 15^\circ$.**
* **Specification:** Reduces cellular battery drain by $\approx 65\%$ while maintaining high polyline fidelity for real-time anomaly detection.

#### Q2.6: Real-Time Bidirectional Communication Channel
* **Selected Decision:** **Option C: Hybrid: WebSockets (`web_socket_channel`) for active trips/bidding; Firebase Cloud Messaging (FCM) for passive ride requests.**
* **Specification:** WebSockets provide sub-50ms latency when the app is foregrounded during active rides and fare bargaining. FCM handles background wake-ups and schedule reminders when the app is closed.

#### Q2.7: Offline Resilience & Network Dropout Handling
* **Selected Decision:** **Option A: Local storage queuing via `hive_ce` (maintained Community Edition) with automatic exponential backoff retry.**
* **Specification (Revision D21):** Critical events ("Captain arrived at pickup", "Passenger onboarded", "Emergency alert") are written immediately to a local encrypted queue and flushed chronologically upon reconnection.

#### Q2.8: Push Notifications & Background Wake-Up
* **Selected Decision:** **Option A: FCM High-Priority Data Messages with local custom notifications (`flutter_local_notifications`).**
* **Specification:** Bypasses OS battery-saver doze modes, waking the device to schedule upcoming daily rides and play distinct audio alerts.

#### Q2.9: Fare Negotiation & Bidding Mobile Interaction UX
* **Selected Decision:** **Option A: Bottom-sheet slider with quick-increment chips ($+50$, $+100$, $+150$ PKR) and a visual "Market-Fair Range" bar based on fuel index.**
* **Specification:** Commuters see the estimated fuel cost baseline and can adjust their bid via quick-tap chips or fine-tune with a tactile slider.

#### Q2.10: In-App Navigation vs. External Navigation Handoff (Driver)
* **Selected Decision:** **Option A: 1-tap deep-link handoff to external Google Maps / Waze with in-app floating overlay.**
* **Specification:** Eliminates costly turn-by-turn enterprise SDKs. 1-tap intent handoff to native Google Maps is free, familiar to drivers, and reliable.

#### Q2.11: Emergency SOS Button & Safety Trigger Architecture
* **Selected Decision:** **Multi-Vector SOS: Server-side zero-action broadcast PLUS client-side OS SMS intent.**
* **Specification (Revision D13 & Amendment A1):** 3-second hold/slide floating red SOS button. The primary server-side vector requires zero user effort (persists alert to PostgreSQL $\to$ pushes to dispatcher console $\to$ dispatches automated SMS/FCM to emergency contacts). As an immediate backup, it launches the native OS SMS intent from the rider's phone with a pre-filled tracking link and triggers a 1-tap dial prompt to Police (15).

#### Q2.12: Gender-Specific Security Verification UI
* **Selected Decision:** **Option A: Strict verified gender badge on profile; female riders/drivers see a dedicated "Women-Only Commute" toggle; requests filtered at database level.**
* **Specification:** Male drivers are physically blocked at the database API query level from seeing or bidding on "Women-Only" rides. Female users see a distinct violet shield badge.

#### Q2.13: Mobile Authentication & Phone Number Verification
* **Selected Decision:** **Billing-Aware Firebase Phone Auth with whitelisted dev codes and personal Gmail fallback.**
* **Specification (Revision D12):** Firebase Phone Auth (SMS OTP) with hardcoded test phone numbers for local development to avoid burning SMS quotas. Does not force university email lock, accommodating students using personal Gmail accounts.

#### Q2.14: Document & Camera Capture for Driver Onboarding
* **Selected Decision:** **Option A: In-app guided camera scanner with document bounding box overlay, auto-compression ($< 500\text{ KB}$), and direct upload to secure storage.**
* **Specification:** Guided bounding boxes ensure document corners and CNIC numbers are legible while preventing massive 15MB uploads.

#### Q2.15: Recurring Commute Schedule Selector UX
* **Selected Decision:** **Option A: Weekly recurrent matrix: Select recurring days (Mon–Fri), morning pickup time (08:00 AM), evening return time (04:30 PM), with 1-tap "Exclude Weekends".**
* **Specification:** Captures the full commute pattern in under 30 seconds. Riders configure their standard university schedule once and never need to re-book for the entire month.

#### Q2.16: Local Storage & Secure Storage of Credentials
* **Selected Decision:** **Option A: `flutter_secure_storage` (Android Keystore / iOS Keychain) for JWT tokens + `hive_ce` for cached route profiles.**
* **Specification:** Hardware-backed encryption protects user credentials against rooting/jailbreaking token theft.

#### Q2.17: Minimum OS Version & Target Device Matrix
* **Selected Decision:** **Option A: Android 8.0 (API 26) & iOS 14.0.**
* **Specification:** Covers over $96\%$ of active smartphones in Pakistan while supporting modern Notification Channels, Background Services, and Dart 3 memory efficiency.

#### Q2.18: Sound, Haptic Feedback & Tactile UX
* **Selected Decision:** **Option A: Custom haptic vibrations (`vibration` plugin) + distinct sound cues for: 1) Incoming bid, 2) Driver arrived, 3) Anomaly warning.**
* **Specification:** Commuters in crowded campuses or noisy transit environments receive tactile haptic rhythms communicating status without looking at the screen.

#### Q2.19: Network Error & Retry UI Architecture
* **Selected Decision:** **Option A: 4-stage feedback state machines: `idle` $\to$ `loading` (custom shimmer skeleton) $\to$ `success` $\to$ `error` (user-friendly message with auto-retry and manual retry action).**
* **Specification:** In-line non-blocking shimmers preserve screen geometry (CLS = 0) and graceful error banners provide 1-tap retry buttons.

#### Q2.20: Code Architecture & Modular Packaging
* **Selected Decision:** **Option A: Feature-first modular structure (`features/auth/`, `features/recurring_rides/`, `features/bidding/`, `features/tracking/`, `core/network/`, `core/theme/`).**
* **Specification:** Enables Umer and Daniyal to build features in complete isolation without merge conflicts in giant shared folders.

---

# 👥 DOMAIN 03: User Perspective & Stakeholder Experience

#### Q3.1: Primary Target Commuter Archetypes
* **Selected Decision:** **Option C: Dual Focus: University Students (Morning/Afternoon peak) + Corporate Commuters (Standard 9-to-5).**
* **Specification:** Focuses on COMSATS Lahore students commuting from suburban corridors (Wapda Town, Johar Town, DHA) and corporate workers traveling along Canal Road / Ferozepur Road.

#### Q3.2: Driver Persona & Fleet Incentives
* **Selected Decision:** **Option D: Hybrid: Peer commuters (fellow students/faculty offsetting fuel) + Professional Captains seeking guaranteed monthly income.**
* **Specification:** Peer carpooling provides organic vehicle supply and community trust, while commercial drivers provide high capacity and dedicated morning availability.

#### Q3.3: The Recurring Subscription Contract & Duration
* **Selected Decision:** **Option A: Flexible Weekly & Monthly Subscriptions (User selects specific weekdays: Mon–Fri or custom Mon/Wed/Fri).**
* **Specification:** University timetables in Pakistan are not always 5 days a week. Allowing riders to select custom recurring days prevents paying for unused days.

#### Q3.4: The 3-Step Daily Ride Loop & Confirmation Timing
* **Selected Decision:** **Option B with Revision D10: 1-Tap Daily Evening Confirmation at 20:00; binding lock at 22:00; silence = confirmed.**
* **Specification (Revision D10):** Rider receives an evening push notification at 20:00. Commuters have until 22:00 to tap "Skip Tomorrow". If no action is taken, silence is treated as confirmed (backstopped by the No-Show Classifier). At 22:15, the binding Genetic Algorithm executes.

#### Q3.5: Fare Negotiation UX: Commuter vs. Driver Psychology
* **Selected Decision:** **Option A: Transparent "Market-Fair" Benchmark: The app shows the baseline calculation (Estimated Fuel Cost, Fair Price Range) to anchor expectations before bids start.**
* **Specification:** SmartRide calculates fuel consumption based on distance and vehicle engine displacement, displaying: *"Base Fuel: 320 PKR | Suggested Fair Range: 380–480 PKR"*.

#### Q3.6: Payment Collection & Financial Settlement Model
* **Selected Decision:** **Option A with Revision D4: Simulated in-app wallet + weekly cash-settlement ledger (No live banking API integration).**
* **Specification (Revision D4):** Eliminates corporate merchant and KYC requirements impossible for students to obtain. The app manages a simulated escrow balance and weekly cash reconciliation ledger between riders and drivers.

#### Q3.7: Safety & Trust for Female Commuters (Gender Preference)
* **Selected Decision:** **Option C with Revision D9: Dedicated female-only matching algorithm + verified university badge transparency + strict zero PII exposure.**
* **Specification (Revision D9):** Women-only filtering runs strictly at the database level. Male drivers never receive trip broadcasts. Crucially, raw CNIC and gender fields are **never exposed to other passengers**; co-riders see a verified shield badge and first name only.

#### Q3.8: Commuter Cancellation & "Skip a Day" Flexibility
* **Selected Decision:** **Option A: 1-Tap "Skip Day" up to 12 hours before pickup with zero penalty; subscription validity automatically extended by 1 day or prorated credit returned.**
* **Specification:** Traditional van contracts charge students even when absent. 12-hour penalty-free skips with credit rollovers provide a massive competitive advantage.

#### Q3.9: Driver Absence & Automated Reassignment UX
* **Selected Decision:** **Option A: Seamless Automated Backup: The system detects driver inactivity 45 minutes before pickup, alerts a pre-ranked backup driver from the pool, and notifies rider.**
* **Specification:** If Captain A has not initiated their morning route 45 mins before pickup, the backend reassigns the trip to Captain B (the next highest-ranking driver in that corridor).

#### Q3.10: Carpool Social Etiquette & In-Ride Preferences
* **Selected Decision:** **Option A: Commute preferences: Silent Commute preference ("Chatty" vs. "Quiet"), AC preference, and baggage size.**
* **Specification:** Prevents in-ride social friction. Preferences are stored on the rider profile and displayed to co-riders.

#### Q3.11: Pick-Up Point Flexibility vs. Driver Route Detour
* **Selected Decision:** **Option A: "Smart Corner Pick-Up": App recommends meeting at the nearest main road intersection / prominent landmark within a 200m walking radius.**
* **Specification:** Driving deep into narrow residential cul-de-sacs adds 10–15 minutes of unnecessary detour. Meeting at the neighborhood entrance corner keeps the carpool fast and punctual.

#### Q3.12: Punctuality Incentives & The "Waiting Time" Rule
* **Selected Decision:** **Option A: Strict 5-Minute Grace Period with a real-time countdown timer visible to both rider and driver on the live screen.**
* **Specification:** If the driver waits 10 minutes for passenger 1, passengers 2 and 3 will be late for their 08:30 AM lecture. At minute 5:01, the driver is cleared to depart and a no-show is recorded.

#### Q3.13: Commuter Rating & Mutual Accountability System
* **Selected Decision:** **Option A: Two-way 5-star rating + specific tags ("Always on time", "Clean vehicle", "Late to pickup") feeding directly into the Hybrid Driver Scoring.**
* **Specification:** Ratings directly adjust future matching scores. Consistently late riders receive lower matching priority; reckless drivers have their accounts suspended.

#### Q3.14: Real-Time Route Anomaly: The Commuter Experience
* **Selected Decision:** **Option A: Reassuring In-App Prompt: "We noticed you deviated from your usual route. Are you safe?" with a 30-second countdown to tap "I'm Safe" or "Trigger SOS Alert".**
* **Specification:** Accommodates benign diversions (e.g. road construction or flat tire) without causing false panic. If the rider does not respond within 30 seconds, an alert is escalated to the safety dispatcher.

#### Q3.15: The Driver Schedule Setup & Operating Zone UX
* **Selected Decision:** **Option A: Zone Corridor Selection: Driver defines home neighborhood (origin), university/office (destination), departure window, and max detour tolerance (e.g. 15 mins / 3 km).**
* **Specification:** Drivers do not wander the entire city; they carry passengers along their daily commuting path with minimal detour.

#### Q3.16: In-App Communication (Chat & Calling)
* **Selected Decision:** **Option A with Revision D14 & Amendment A2: In-app real-time chat + scoped tap-to-call link (auto-expiring, strictly disabled on Women-Only rides).**
* **Specification (Revision D14 & A2):** Replaces costly Twilio masked calling with in-app chat and canned responses. Direct phone calls (`tel:`) are scoped to confirmed passengers on that day's trip and auto-expire upon trip completion. **Women-only rides never reveal phone numbers under any circumstance.**

#### Q3.17: University Administration & Parent Perspective
* **Selected Decision:** **Option A: "Live Share Ride Link": Rider can share a live web tracking link (no app download required) with parents or guardians showing live GPS location and ETA.**
* **Specification:** Crucial trust factor. Parents receive an SMS link and can watch the vehicle approach campus in real time on any mobile browser.

#### Q3.18: Handling Academic Schedule Variations (Exams & Vacations)
* **Selected Decision:** **Option A: "Exam Mode Toggle": Commuter can temporarily adjust recurring pickup times for a 2-week period without canceling their subscription.**
* **Specification:** Midterms and finals often shift schedules from 08:00 AM to 01:00 PM. Allowing temporary schedule shifts keeps students subscribed year-round.

#### Q3.19: Gamification & Commuter/Driver Retention
* **Selected Decision:** **Option A: Green Commute Badges & Carbon Savings: Display kilograms of $CO_2$ saved by carpooling and grant fare discounts for maintaining a 95%+ on-time punctuality score.**
* **Specification:** Provides emotional satisfaction and tangible economic rewards for punctuality and sharing rides.

#### Q3.20: Definition of Done: Commuter & Driver Satisfaction Benchmarks
* **Selected Decision:** **Measurable Benchmarks: $\ge 80\%$ reduction in daily booking effort, $< 5\%$ late arrival rate, $\ge 90\%$ agreement on "felt safer" Likert scale, and SUS $\ge 70$.**
* **Specification (Revision D19):** Replaces the unfalsifiable "100% positive perception" with rigorous, academically measurable System Usability Scale (SUS) metrics.

---

# 🤖 DOMAIN 04: AI & ML Integration (DEAP, Scoring, Risk, Anomaly)

#### Q4.1: Genetic Algorithm: Chromosome Representation (DEAP)
* **Selected Decision:** **Option A: Integer-encoded chromosome of length $N$ (number of riders), where gene $i$ represents the ID of the assigned driver/vehicle.**
* **Specification:** For $N$ recurring commuters and $M$ active vehicles, an individual is represented as a list of integers $C = [v_1, v_2, \dots, v_N]$ where $v_i \in \{0, 1, \dots, M\}$ ($0$ denotes unassigned/solo). Enables standard two-point crossover and integer swap mutation without combinatorial explosion.

#### Q4.2: Genetic Algorithm: Multi-Objective Fitness Function Formulation
* **Selected Decision:** **Option A: Weighted Multi-Objective Fitness Function:**
  $$\max F = w_1 \cdot (\text{Shared Route Overlap km}) - w_2 \cdot (\text{Total Added Detour Minutes}) - w_3 \cdot (\text{Vehicle Empty Seats}) - \sum \text{Penalty}_{\text{violated}}$$
* **Specification:** Weights: $w_1 = 1.0$, $w_2 = 0.5$, $w_3 = 0.2$. Infeasible chromosomes receive a heavy penalty ($\text{Penalty} = 10,000$).

#### Q4.3: Genetic Algorithm: Handling Hard vs. Soft Constraints
* **Selected Decision:** **Option A: Strict Feasibility Filtering (Hard constraints evaluated in initial population generation and crossover repair; infeasible chromosomes receive infinite penalty $-\infty$).**
* **Specification:** Vehicle physical capacity and gender-security preferences are non-negotiable boundaries. Infeasible carpools receive $-\infty$ fitness and cannot survive selection.

#### Q4.4: Genetic Algorithm: Genetic Operators & Hyperparameters
* **Selected Decision:** **Option A: Two-Point Crossover ($P_c = 0.8$), Swap Mutation ($P_m = 0.15$), Tournament Selection ($k=3$), Population size $P = 100$, Generations $G = 50$.**
* **Specification:** Empirically proven for Vehicle Routing Problems. Execution completes in under 2.5 seconds on modern multi-core CPUs.

#### Q4.5: Hybrid Scoring Blending Weight Decay Formula
* **Selected Decision:** **Option A: Inverse Exponential Decay:**
  $$\alpha(N) = \alpha_{\min} + (\alpha_0 - \alpha_{\min}) \cdot e^{-\lambda N}, \quad \text{where } \alpha_0 = 1.0, \alpha_{\min} = 0.15, \lambda = 0.005$$
* **Specification:** At launch ($N = 0$), $\alpha = 1.0$ (100% rule-based heuristic, safe cold-start). As logged trip samples grow to $N = 500$, $\alpha$ decays smoothly toward $0.15$, transferring authority to the ML classifier while retaining a 15% heuristic sanity floor.

#### Q4.6: Cold-Start Rule-Based Scoring Formula ($RuleScore$)
* **Selected Decision:** **Option A: Weighted Multi-Factor Heuristic:**
  $$RuleScore = 0.40 \cdot (\text{Route Overlap \%}) + 0.30 \cdot \left(1 - \frac{\text{Detour Dist}}{\text{Max Detour}}\right) + 0.20 \cdot \text{Driver Rating} + 0.10 \cdot \text{Punctuality Rate}$$
* **Specification:** Combines direct route efficiency ($70\%$) with driver reliability ($30\%$).

#### Q4.7: Supervised ML Classifier Architecture for Driver Scoring ($MLScore$)
* **Selected Decision:** **Calibrated Logistic Regression as default production scorer; Random Forest as offline challenger.**
* **Specification (Revision D2):** Beta data will be limited ($N < 500$); Random Forest overfits small tabular sets and outputs uncalibrated probabilities. Calibrated Logistic Regression (Platt scaling / isotonic regression) outputs meaningful probabilities necessary for blending formulas and is evaluated with ROC-AUC and Brier scores.

#### Q4.8: Training Data Acquisition & Cold-Start Simulation
* **Selected Decision:** **Option A: Synthetic Trajectory & Interaction Generator (Python simulation script).**
* **Specification:** Generates 1,000 realistic commuter trips in Lahore based on real university corridors (Wapda Town $\to$ COMSATS, DHA $\to$ COMSATS, Gulberg $\to$ COMSATS) to train and validate models prior to live beta testing.

#### Q4.9: Rider Cancellation & No-Show Risk Classifier Architecture
* **Selected Decision:** **Option A: Binary Classifier (Scikit-Learn Calibrated Logistic Regression / Random Forest):**
  * *Features:* `booking_lead_time_hours`, `rider_historical_cancellation_rate`, `past_no_shows_count`, `day_of_week`, `time_of_day`, `is_rain_forecast`, `subscription_tenure_weeks`.
* **Specification:** Outputs risk probability $P(\text{No-Show}) \in [0, 1]$.

#### Q4.10: Proactive Mitigation Trigger for High-Risk No-Shows
* **Selected Decision:** **Option A: Two-Stage Mitigation: 1) High-priority interactive push notification 60 mins before pickup; 2) Pre-alerting nearest standby driver in the backup pool.**
* **Specification:** Engaged when $P(\text{No-Show}) \ge 0.65$. If the commuter does not confirm within 15 minutes, the standby backup is alerted.

#### Q4.11: Automated Driver Reassignment State Machine
* **Selected Decision:** **Option A: 3-Tier Escalation:**
  1. Primary Driver fails to confirm trip 45 mins before pickup $\to$ alert driver.
  2. Inactive at 30 mins before pickup $\to$ system queries top-3 ranked backup drivers from the hybrid scoring pool.
  3. First backup to accept takes the subscription; if none accept by 20 mins, convert to surge single broadcast.
* **Specification:** Guarantees commuter arrival time with a 45-minute buffer.

#### Q4.12: Probabilistic ETA & Traffic Buffer Prediction Model
* **Selected Decision:** **Historical Statistical Distribution with Cold-Start Prior:**
  $$\text{Target Departure} = \text{Desired Arrival} - (\mu_{\text{travel\_time}} + 1.65 \cdot \sigma_{\text{travel\_time}})$$
* **Specification (Revision D18):** $\mu$ and $\sigma$ are initialized from synthetic trajectory priors and Bayesian-decayed toward empirical trip logs as real rides accumulate. $k = 1.65$ provides a 95% on-time confidence interval.

#### Q4.13: Real-Time Spatial Anomaly Detection Algorithm
* **Selected Decision:** **Deterministic Spatio-Temporal Corridor & Fréchet Distance (Shapely Geometry — No TFLite).**
* **Specification (Revision D3 & D11):** Drops the complex on-device TFLite requirement. Pre-computes a 300-meter polyline corridor buffer using Shapely. Incoming GPS points are evaluated locally against the buffer: if $\ge 3$ consecutive pings fall outside ($> 45\text{s}$), it flags `DEVIATION_ANOMALY`; if stationary for $> 5\text{ mins}$ outside known traffic stops, it flags `UNSCHEDULED_STOP_ANOMALY`. Runs in $< 10\text{ms}$ with zero third-party API dependencies.

#### Q4.14: Geospatial Road Snapping & Map Matching
* **Selected Decision:** **Lazy / Batched Google Maps Roads API Snapping.**
* **Specification (Revision D11):** The real-time safety critical path runs directly on raw GPS against the 300m corridor (which easily tolerates $\pm 15\text{m}$ jitter). Google Roads API snapping is deferred to background batch processing for post-trip evidence and ETA quality.

#### Q4.15: Real-Time Inference Latency Budget
* **Selected Decision:** **Option A: Anomaly Check per GPS ping: $< 50\text{ms}$ | Hybrid Driver Scoring for 20 candidates: $< 150\text{ms}$ | DEAP Carpooling Optimization batch run: $< 3.0\text{ seconds}$.**
* **Specification:** Ensures real-time safety processing without message queue latency.

#### Q4.16: Batch vs. Real-Time Carpool Clustering Execution
* **Selected Decision:** **Two-Phase Daily Schedule: Provisional GA run at 20:00; binding final GA run at 22:15 after the 22:00 commuter skip deadline.**
* **Specification (Revision D10 & D23):** Completely repairs the timing conflict between carpool optimization and rider cancellations. Evaluated empirically against a Greedy Insertion baseline to prove route overlap superiority.

#### Q4.17: Multi-Constraint Gender Safety Enforcement in Optimization
* **Selected Decision:** **Option A: Partitioned Optimization: All female riders requesting "Women-Only" are isolated into a separate optimization pool with female drivers.**
* **Specification:** Guarantees zero cross-gender matching by mathematical construction while reducing chromosome search space complexity.

#### Q4.18: Model Persistence, Serialization & Retraining Seams
* **Selected Decision:** **Option A: `joblib` serialization stored in versioned model registry (`models/v1/driver_scorer.joblib`) with metadata JSON.**
* **Specification:** Standard industry serialization for Python scientific stacks, loaded into FastAPI memory on startup.

#### Q4.19: Evaluation Metrics & Academic Defense Package
* **Selected Decision:** **Comprehensive Academic Evaluation Suite (Revision D23):**
  * Scoring & Cancellation Classifier: ROC-AUC, Precision, Recall, F1-Score, Brier Score, and Probability Calibration Curves.
  * GA Carpooling: Route Overlap %, Detour Ratio, Generation Convergence Plots, and empirical comparison against a Greedy Insertion baseline.
  * Anomaly Detection: Confusion Matrix on simulated deviation scenarios verifying $\ge 95\%$ accuracy.
* **Specification (Revision D23):** Provides undeniable mathematical proof for Dr. Tahir Maqsood and the examination committee.

#### Q4.20: Python ML Libraries & Worker Infrastructure
* **Selected Decision:** **Dedicated Worker Service running APScheduler + ProcessPoolExecutor (Python 3.12, scikit-learn, deap, shapely, geopandas).**
* **Specification (Revision D17 & Amendment A3):** Replaces Celery with a leaner, process-pooled worker running in a dedicated container (`worker`), ensuring heavy GA execution never blocks the main API event loop.

---

# ⚙️ DOMAIN 05: System Design, Cloud & Backend Genesis

#### Q5.1: Backend Architecture Topology
* **Selected Decision:** **Option A: Modular Monolith in Python (FastAPI).**
* **Specification:** Highly cohesive domain modules (`auth`, `subscriptions`, `carpool_optimizer`, `bidding`, `telemetry_anomalies`) sharing a single memory space, database connection pool, and async runtime. Avoids premature microservice network latency.

#### Q5.2: Primary Web & API Framework
* **Selected Decision:** **Option A: Python FastAPI with Uvicorn / Starlette.**
* **Specification:** Native asynchronous I/O, built-in WebSocket support, automatic OpenAPI 3.0 documentation, and native Pydantic data validation. Directly interfaces with scientific Python libraries (`deap`, `scikit-learn`, `shapely`) without language bridging.

#### Q5.3: Primary Relational & Geospatial Database
* **Selected Decision:** **Option A: PostgreSQL 16+ with PostGIS extension.**
* **Specification:** PostGIS is the gold standard for geospatial information systems. Provides spatial indexing (GiST R-trees) and built-in geometric algorithms (`ST_DWithin`, `ST_Buffer`, `ST_Intersects`, `ST_LineLocatePoint`) that calculate spatial route overlap and detour thresholds in microseconds directly at the database engine level, backed by ACID transactional guarantees.

#### Q5.4: ORM & Database Migration Tooling
* **Selected Decision:** **Option A: SQLAlchemy 2.0 (Async) + GeoAlchemy2 + Alembic (with asyncpg WKB codec registration).**
* **Specification (Revision D21):** Fully supports async query execution via `asyncpg`. Explicitly registers asyncpg WKB geometry codecs to prevent raw hex string issues, while Alembic provides versioned database migrations.

#### Q5.5: Real-Time Telemetry Broker & Cache Layer
* **Selected Decision:** **Option A: Redis In-Memory Store (Geospatial indexing + Pub/Sub).**
* **Specification:** Redis handles high-frequency spatial locations via `GEOADD` and `GEOSEARCH` in RAM, keeping 1-second GPS pings off PostgreSQL disks.

#### Q5.6: WebSocket Connection Management & Safety Persistence
* **Selected Decision:** **Single-process in-memory `ConnectionManager` with heartbeat + Persist-Before-Fanout.**
* **Specification (Revision D7 & D16):** Single-process connection manager is optimal for local evaluation and beta fleet scale. Critically, safety events (SOS, Anomaly) are **persisted to PostgreSQL before Redis fanout**, ensuring zero life-safety events are dropped.

#### Q5.7: Background Task Queue & Asynchronous Workers
* **Selected Decision:** **Dedicated Worker Container running APScheduler + ProcessPoolExecutor.**
* **Specification (Revision D17 & Amendment A3):** Decoupled from the web server. Executes the 20:00 provisional GA run, 22:15 final binding GA run, and daily ML batch scoring without Celery complexity.

#### Q5.8: Geospatial Indexing Strategy in PostGIS
* **Selected Decision:** **Option A: GiST (Generalized Search Tree) R-Tree indexes on all geometry/geography columns.**
* **Specification:**
  ```sql
  CREATE INDEX idx_driver_locations_geom ON driver_profiles USING GIST(current_location);
  CREATE INDEX idx_subscriptions_pickup ON recurring_subscriptions USING GIST(pickup_geom);
  CREATE INDEX idx_subscriptions_dropoff ON recurring_subscriptions USING GIST(dropoff_geom);
  CREATE INDEX idx_routes_polyline ON carpool_routes USING GIST(route_line);
  ```

#### Q5.9: Preventing Seat Overbooking & Concurrency Race Conditions
* **Selected Decision:** **Option A: Pessimistic Row Locking (`SELECT ... FOR UPDATE`) inside an ACID database transaction.**
* **Specification:**
  ```python
  async with session.begin():
      carpool = await session.execute(
          select(CarpoolGroup).where(CarpoolGroup.id == carpool_id).with_for_update()
      )
      if carpool.available_seats <= 0:
          raise SeatCapacityExceededError()
      carpool.available_seats -= 1
      session.add(booking)
  ```
  Guarantees that two concurrent booking requests arriving in the exact same millisecond will never oversubscribe vehicle capacity.

#### Q5.10: Database Schema Normalization & Key Entities
* **Selected Decision:** **Option A: Normalized 3NF Relational Schema with PostGIS geometries & Audit Tables:**
  * `users` (id, role, name, phone, gender, university_id, is_verified, punctuality_score)
  * `driver_profiles` (user_id, license_no, vehicle_model, capacity, current_location GEOMETRY)
  * `recurring_subscriptions` (id, rider_id, start_date, end_date, days_mask, pickup_geom, dropoff_geom, status)
  * `carpool_groups` (id, driver_id, capacity, detour_km, gender_filter, route_polyline GEOMETRY)
  * `daily_ride_instances` (id, subscription_id, carpool_group_id, date, status, fare_agreed)
  * `telemetry_logs` (id, ride_id, location GEOMETRY, speed, timestamp, is_anomaly)
  * `bidding_sessions` (id, ride_id, rider_offer, driver_counter, status)
  * `sensitive_access_log` (id, admin_id, accessed_field, target_user_id, timestamp) *(Revision D9)*

#### Q5.11: Authentication, Authorization & Token Lifecycle
* **Selected Decision:** **Option A: Short-lived JWT Access Tokens (15 minutes) + Long-lived Refresh Tokens (30 days) stored in Redis with revocation blacklist.**
* **Specification:** Stateless access token verification minimizes database lookups during high-frequency requests. Redis blacklist immediately revokes compromised sessions.

#### Q5.12: Rate Limiting & Denial-of-Service Defense
* **Selected Decision:** **Option A: Redis-backed sliding-window rate limiter via `slowapi` in FastAPI:**
  * GPS Ping: Max 60 requests/min per driver.
  * Bidding counter-offers: Max 10 bids/min per user.
  * Auth OTP: Max 3 requests/10 mins per phone number/IP.

#### Q5.13: File & Document Storage Architecture
* **Selected Decision:** **Option A: Cloudflare R2 Object Storage with pre-signed upload URLs and private ACLs.**
* **Specification:** Driver CNIC scans and vehicle licenses are stored in private R2 buckets and accessed via temporary 15-minute signed URLs with zero egress fees.

#### Q5.14: API Error Envelope & Validation Contract
* **Selected Decision:** **Option A: Standardized JSON Envelope across all endpoints:**
  ```json
  {
    "success": false,
    "error": {
      "code": "SEAT_CAPACITY_EXCEEDED",
      "message": "This carpool has reached its maximum passenger capacity of 4.",
      "details": {},
      "timestamp": "2026-10-07T09:00:00Z"
    }
  }
  ```

#### Q5.15: Logging, Tracing & Operational Observability
* **Selected Decision:** **Option A: Structured JSON Logging (`loguru` / `structlog`) with correlation IDs (`X-Correlation-ID`) traced across HTTP, WebSockets, and background jobs.**
* **Specification:** Enables complete end-to-end tracing from mobile tap to database commit.

#### Q5.16: Database Seed Data & Mock Commute Fixtures
* **Selected Decision:** **Option A: Automated Seeding Script (`scripts/seed_db.py`): Scaffolds 20 student commuters along Lahore routes, 5 verified drivers, and 1 month of historical commute logs.**
* **Specification:** Allows instant, reproducible local demonstrations for Dr. Tahir Maqsood and the examination committee.

#### Q5.17: Reverse Proxy, SSL & Web Server Gateway
* **Selected Decision:** **Option A: Nginx reverse proxy running as a Docker container, proxying `/api` to Uvicorn, `/ws` to WebSocket worker, and `/admin` to Vite static build.**
* **Specification:** Standard production gateway enforcing TLS 1.3 encryption.

#### Q5.18: Containerization & Local Development Setup
* **Selected Decision:** **Option A: Multi-container `docker-compose.yml` (`postgres`, `redis`, `backend-api`, `worker`, `web-admin`).**
* **Specification:** Single command (`docker compose up`) boots the entire ecosystem consuming under 1.8 GB RAM.

#### Q5.19: Database Backup & Disaster Recovery
* **Selected Decision:** **Option A: Automated nightly `pg_dump` compressed and uploaded to encrypted offsite object storage.**
* **Specification:** Robust, low-maintenance disaster recovery.

#### Q5.20: Target Deployment & Hosting Platform
* **Selected Decision:** **Option A: Single Linux VPS (Ubuntu 22.04 LTS, 4 vCPU, 8GB RAM on DigitalOcean / Hetzner) orchestrated via Docker Compose.**
* **Specification:** Provides a live, publicly accessible HTTPS API for mobile apps during live vehicle tracking tests in Lahore.

---

# 🎨 DOMAIN 06: UI/UX & Human-Computer Interaction (HCI)

#### Q6.1: Core Visual Archetype Selection (The Picasso Gate)
* **Selected Decision:** **Option A: Ethereal Glass / Luxury Tech.**
* **Specification (Revision D8):** Deep OLED canvas (`#050505`), obsidian surfaces (`#0d0d0d`), subtle radial glows in electric emerald and cyan, double-bezel cards with `backdrop-blur-2xl`, and hairline borders (`white/10`).

#### Q6.2: Typography Hierarchy & Font Pairings
* **Selected Decision:** **Option A: Geist Sans (UI text) + Geist Mono (trip metrics, timestamps, coordinates, fare rupees).**
* **Specification:** Tabular monospaced numerals prevent layout jitter when live distance counters and ETAs update in real time.

#### Q6.3: Color Palette & Semantic Tokens
* **Selected Decision:** **Option A: Electric Emerald / Neon Mint (`#00E599` / `#10B981`) on Obsidian Dark.**
* **Specification:**
  * `brand-primary`: `#00E599` (Electric Emerald)
  * `brand-secondary`: `#38BDF8` (Cyan / Info)
  * `status-success`: `#10B981` (Trip Active / Driver Arrived)
  * `status-warning`: `#F59E0B` (Detour / Standby)
  * `status-danger`: `#EF4444` (Anomaly Alert / Emergency SOS)
  * `brand-female-shield`: `#A855F7` (Purple / Women-Only Verified)

#### Q6.4: Concentric Corner Radius Formula
* **Selected Decision:** **Option A: Standard Concentric Math ($R_{\text{inner}} = R_{\text{outer}} - \text{padding}$):**
  * Outer Card: $R_{\text{outer}} = 20\text{px}$, Padding = $12\text{px}$ $\implies$ Inner Card / Input: $R_{\text{inner}} = 8\text{px}$.
  * Large Modal: $R_{\text{outer}} = 28\text{px}$, Padding = $16\text{px}$ $\implies$ Inner elements: $R_{\text{inner}} = 12\text{px}$.
* **Specification:** Mathematical concentricity eliminates awkward corner clashes and creates hardware-level optical harmony.

#### Q6.5: Double-Bezel (Doppelrand) Hardware Card Architecture
* **Selected Decision:** **Option A: Yes: Outer chassis with hairline border (`rgba(255,255,255,0.08)`), nested around an inner interactive core with subtle background contrast (`bg-white/[0.03]`).**
* **Specification:** Adds physical tactile depth to live ride tracking screens.

#### Q6.6: Island Button-in-Button CTA Architecture
* **Selected Decision:** **Option A: Island Pill Architecture: A tactile pill button nested inside an interactive container strip, with spring physics depression on touch (`scale-98`).**
* **Specification:** Visually anchors primary actions ("Confirm Daily Ride", "Accept Bid").

#### Q6.7: Touch Target Ergonomics & Fitts's Law
* **Selected Decision:** **Option A: Strict $\ge 48 \times 48\text{ px}$ clickable hit-boxes on all buttons, toggles, and map markers.**
* **Specification:** Prevents missed clicks while walking through crowded campuses or riding in bumpy rickshaws.

#### Q6.8: PACT Context Constraints: Commuting in Pakistan
* **Selected Decision:** **Option C: Comprehensive PACT environmental specification:**
  * High-contrast sunlight visibility mode for outdoor Pakistani glare.
  * Large tap targets for one-handed use on moving vehicles.
  * Lightweight vector assets to maintain performance under low-bandwidth 3G connections.

#### Q6.9: GOMS / KLM Efficiency: 1-Tap Commuter Booking
* **Selected Decision:** **Option A: Peak Efficiency ($KLM < 2.0\text{ seconds}$):**
  $$\text{Notification Tap } (H) \to \text{App Open } (M) \to \text{1-Tap 'Confirm' } (K) \implies 1\text{ keystroke, } 0\text{ typed characters}.$$
* **Specification:** Reduces daily booking friction from 15+ taps and 3 minutes on Uber/inDrive down to a single 1-second confirmation.

#### Q6.10: The 6-State Interactive Matrix (Vermeer Law)
* **Selected Decision:** **Option A: Strict 6-State Enforcement:**
  1. `default`: Crisp obsidian surface with hairline border.
  2. `hover`: Subtle illumination border (`white/20`) on web.
  3. `active`: Tactile depression (`scale-[0.98]`).
  4. `focus-visible`: 2px offset neon focus ring for keyboard accessibility.
  5. `disabled`: Reduced opacity ($40\%$), non-clickable.
  6. `loading`: Label replaced with inline micro-spinner while maintaining button geometry.

#### Q6.11: 4-Stage Feedback State Machine for Async Actions
* **Selected Decision:** **Option A: 4-Stage State Machine: `idle` $\to$ `loading` (spinner) $\to$ `success` (haptic bump + checkmark) $\to$ `error` (micro-shake + descriptive banner).**
* **Specification:** Conforms to the Doherty Threshold ($<100\text{ms}$ visual feedback).

#### Q6.12: Cognitive Walkthrough & First-Time Onboarding
* **Selected Decision:** **Option A: 3-Slide Interactive Micro-Story:**
  1. *"Set your university class schedule once."*
  2. *"Get matched with verified peer drivers & carpools."*
  3. *"Ride daily without re-booking."*
* **Specification:** Reduces time-to-first-value to under 60 seconds for new students.

#### Q6.13: Emergency SOS Trigger Ergonomics (High-Stress UX)
* **Selected Decision:** **Option A: "Slide-to-Trigger" or "Hold for 3 Seconds" with increasing haptic pulses and expanding red halo.**
* **Specification:** Prevents accidental pocket misclicks while walking, but provides an intuitive, high-salience tactile gesture when under genuine duress.

#### Q6.14: Gender-Specific Security UI Signifiers
* **Selected Decision:** **Option A with Revision D9: Distinct Visual Seal: Violet / Magenta shield badge ("Verified Women-Only Commute") with zero PII leakage.**
* **Specification (Revision D9):** Displays verified university badge and first name only. Raw CNIC and gender fields are strictly shielded.

#### Q6.15: InDrive-Style Bidding Slider & Visual Feedback
* **Selected Decision:** **Option A: Dynamic Color-Coded Gauge:**
  * Green Zone: "Market-Fair" based on fuel index.
  * Amber Zone: Higher driver incentive (faster pickup).
  * Red Zone: Overpriced / Price gouging alert.

#### Q6.16: Skeleton Loading Screens vs. Spinners (CLS = 0)
* **Selected Decision:** **Option A: Zero Cumulative Layout Shift (CLS = 0) Shaped Skeletons: Shimmering placeholders matching the exact dimensions of ride cards, maps, and driver profiles.**
* **Specification:** Eliminates content jumping when API payloads resolve.

#### Q6.17: Micro-Motion, Springs & Transitions
* **Selected Decision:** **Option A: Spring Physics (Damping ratio $\zeta = 0.82$, stiffness $k = 300$) with strict respect for `prefers-reduced-motion`.**
* **Specification:** Interfaces feel physical, fluid, and responsive rather than mechanical.

#### Q6.18: Accessibility & WCAG 2.2 Compliance
* **Selected Decision:** **Option A: WCAG 2.2 AA Compliance:**
  * Minimum contrast ratio of $4.5:1$ for normal text, $3.0:1$ for large text/icons.
  * Screen reader semantic labels on all icon buttons (`Semantics` in Flutter, `aria-label` in Web).
  * Dynamic font scaling support.

#### Q6.19: Empty States & Anti-Annoyance Design
* **Selected Decision:** **Option A: Proactive Helpful Empty States: Tactile vector illustration + clear explanation ("No recurring rides yet") + 1 primary action button ("Set Up Your Weekly Schedule").**
* **Specification:** Always guides the user to the exact next action.

#### Q6.20: The Pre-Flight Anti-Slop Audit (The Vermeer Gate)
* **Selected Decision:** **Option A: Heisenberg Automated Regex Lint:**
  * Scan for stray `#` raw hex codes outside `tokens.json`.
  * Scan for arbitrary pixel styling (`p-[13px]`, `w-[327px]`).
  * Scan for missing `alt` or `semantics` attributes.
* **Specification (Revision D20):** Integrated into CI to guarantee zero un-tokenized styling is committed.

---

## 🗺️ Downstream Traceability Matrix

| Genesis Domain | Primary Owner | Generated Architecture Records | Primary Epic Target |
|---|---|---|---|
| **Domain 01: Web Admin** | Daniyal & Umer | `ADR-0004` (Vite/React Admin), `FDR-0001` | **Epic 5** (Admin Monitoring) |
| **Domain 02: Mobile App** | Umer Khalid | `ADR-0002` (Flutter Riverpod), `FDR-0003` | **Epic 4** (Mobile Application) |
| **Domain 03: User UX** | Daniyal Haider | User Personas, PACT Context Specs | **Epic 2 & 4** (Subscriptions/Booking) |
| **Domain 04: AI / ML** | Umer Khalid | `AIDR-0001` (DEAP GA), `AIDR-0002` (Hybrid ML), `AIDR-0003` (Fréchet) | **Epic 3** (Optimization & Anomaly) |
| **Domain 05: Backend/Data**| Daniyal Haider | `ADR-0001` (FastAPI Core), `ADR-0003` (PostGIS), `ADR-0005` (Worker) | **Epic 1 & 2** (Monorepo & Models) |
| **Domain 06: UI/UX & HCI** | Daniyal & Umer | `FDR-0002` (Picasso Tokens), `FDR-0004` (HCI Standards) | **Epic 4 & 5** (Design Systems) |

---
*End of Master Genesis Specification. Governed under Heisenberg OS v3.0.0.*
