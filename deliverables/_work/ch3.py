"""Chapter 3: System Design."""
from docbuild import figure, heading, landscape_section, para, portrait_section

ACT = [
    ("UC01", "Registration and authentication", "The flow covers OTP issue and verification at Firebase, token exchange at the FastAPI boundary and secure local storage of the issued JWT pair, including the retry path for an invalid code."),
    ("UC02", "Driver onboarding and verification", "Document capture, compression and private upload precede dispatcher review; approval and rejection paths both terminate in an audited status update."),
    ("UC03", "Recurring subscription creation", "Map selection, Smart Corner suggestion, schedule capture and the women-only and exam-mode branches end in persisted, spatially indexed geometries."),
    ("UC04", "Driver availability configuration", "A short linear flow from corridor declaration to entry in the nightly candidate pool."),
    ("UC05", "Daily confirmation and skip", "The evening push, the skip branch with wallet credit and the 22:00 confirmation lock that feeds the binding roster."),
    ("UC06", "Nightly carpool generation", "Provisional run, roster lock, watched binding run, hard filtering, evolution and the greedy fallback branch that still guarantees notification before 22:30."),
    ("UC07", "No-show prediction and mitigation", "Calibrated scoring, the 0.65 threshold, the 60-minute reminder and the 15-minute confirmation window leading to standby pre-alerting."),
    ("UC08", "Automated driver reassignment", "The 45/30/20-minute escalation tiers, backup ranking query and surge broadcast fallback."),
    ("UC09", "Fare negotiation and settlement", "Market-Fair baseline, offer and counter-offer loop, deviation flagging and escrow ledger write."),
    ("UC10", "Real-time ride tracking", "Adaptive telemetry cadence, Redis cursor ingestion, WebSocket fanout, probabilistic ETA and the guardian share link."),
    ("UC11", "Route anomaly detection", "In-memory corridor test with the deviation and stop branches, persist-before-fanout commit and dispatcher queueing."),
    ("UC12", "Emergency SOS", "Dual-vector trigger, persisted broadcast, native SMS fallback and the 30-second I-am-safe countdown with escalation."),
    ("UC13", "Dispatcher incident triage", "The four-state alert queue with audited sensitive reveals and commuter notification on resolution."),
    ("UC14", "Rating and score refresh", "Two-way rating capture feeding heuristic recomputation and nightly recalibration."),
]

SEQ = [
    ("UC01", "Mobile app, Firebase Auth and FastAPI exchange the OTP and ID token for a SmartRide JWT pair."),
    ("UC02", "Driver app, object storage, backend and dispatcher console coordinate upload, review and audited status change."),
    ("UC03", "Rider app, backend and PostGIS persist and index the subscription geometries."),
    ("UC04", "Driver app and backend persist the zone corridor and availability window."),
    ("UC05", "FCM, rider app and backend resolve confirmation, skip credit and the 22:00 lock."),
    ("UC06", "APScheduler worker, DEAP optimizer, PostgreSQL and FCM execute the watched binding run and fallback."),
    ("UC07", "Worker ML, backend and rider/backup pool execute threshold mitigation."),
    ("UC08", "Backend monitor, scoring pool, backup driver app and rider app execute the escalation tiers."),
    ("UC09", "Rider app, backend, driver app and wallet ledger negotiate and settle the fare."),
    ("UC10", "Driver app, Redis/WebSocket gateway, rider app and guardian link consume live telemetry."),
    ("UC11", "Telemetry stream, corridor engine, PostgreSQL and dispatcher console handle a deviation incident."),
    ("UC12", "Rider app, backend, dispatcher console and emergency contacts execute the dual-vector SOS."),
    ("UC13", "Dispatcher console, audit ledger and backend move an alert to RESOLVED."),
    ("UC14", "Apps, backend and scoring service refresh ratings and blended scores."),
]

ADRS = [
    ("3.8.1", "ADR-0001: Core Technology Stack and Monorepo Topology",
     "SmartRide needs low-latency non-blocking I/O for 3-second telemetry and WebSocket fanout, direct zero-IPC access to the Python scientific stack, strict contract alignment across surfaces and minimal operational complexity for a two-person team.",
     "A contract-first modular monolith in Python 3.12 and FastAPI on Uvicorn with uvloop, organised in a monorepo (apps/mobile, apps/web-admin, services/backend, services/worker, packages/contracts). All error responses follow one envelope with success, error code, message, details and a meta block carrying request_id and timestamp; clients may supply X-Request-ID or X-Correlation-ID. Authentication exchanges a Firebase ID token for SmartRide-signed JWTs.",
     "One language spans backend and AI, enabling single-pull-request cross-layer verification and sub-10 ms spatial queries. The cost is that the async event loop must never run blocking CPU code, which is why compute is isolated in the worker container."),
    ("3.8.2", "ADR-0002: Database Engine, Spatial Indexing and Telemetry Caching",
     "The platform must find carpool candidates whose routes intersect within walking distance, verify deviations beyond 300 m, prevent double-booking under concurrent confirmations and absorb 3-second GPS pings without disk thrashing.",
     "PostgreSQL 16 with PostGIS 3.4 as the system of record, accessed through SQLAlchemy 2.0 async, asyncpg and GeoAlchemy2 with explicit WKB codec registration. Geometries are stored as GEOMETRY(Point, 4326) but every metric buffer is computed in geography or a metric projection; buffering 4326 by metres is prohibited. GiST indexes cover driver locations, subscription pickup/dropoff and route polylines. Redis 7.x is restricted to a 30-second-TTL GEOADD cursor and slowapi rate limiting, and all SOS, deviation and booking state is committed to PostgreSQL before any Redis fanout.",
     "Sub-10 ms R-tree range queries and full ACID guarantees at the cost of a Dockerised PostGIS development setup."),
    ("3.8.3", "ADR-0003: Mobile Framework, State and Background Telemetry",
     "One binary must serve rider and driver modes, stream telemetry with the screen locked, survive OEM battery killers on budget Android hardware and provide zero-delay SOS with offline fallbacks.",
     "Flutter 3.24+ with Riverpod 2.x Clean Architecture and freezed immutable states; dio with token-refresh and request-id interceptors; flutter_secure_storage for JWTs and hive_ce for offline queues. Background GPS runs in an Android foreground service with a sticky notification plus an onboarding gate that requests battery-optimisation exemption and deep-links manufacturer autostart settings. SOS uses a server-side zero-action vector and a rider-initiated OS SMS intent fallback.",
     "A single codebase with resilient telemetry; iOS background location remains best-effort and requires separate Apple provisioning."),
    ("3.8.4", "ADR-0004: Web Admin and Operations Dispatcher Framework",
     "Administrators must verify driver documents, track the fleet, triage SOS and deviation incidents and avoid commercial map billing on the console.",
     "Vite with React 18/19 and TypeScript, Tailwind with shadcn/ui bound strictly to design-system tokens, TanStack Query for server state and Zustand for UI state. Maps render through MapLibre GL JS on OpenStreetMap-derived vector tiles, replacing per-MAU billed Mapbox GL. The alert queue enforces NEW to ACKNOWLEDGED to INVESTIGATING to RESOLVED, and every sensitive reveal writes to sensitive_access_log. The portal is phased after the mobile core, scheduled March 2027.",
     "Zero map licence fees and clean isolation from mobile logic; self-managed tile styles require initial styling work."),
    ("3.8.5", "ADR-0005: Background Worker and GA Failure Fallback",
     "Nightly optimisation must survive API restarts, use all physical cores without GIL contention, and never leave commuters unassigned when the genetic algorithm fails.",
     "APScheduler 3.x in a dedicated worker container sharing only the database and cache with the API, dispatching compute through ProcessPoolExecutor with the spawn start method. The schedule matrix runs the provisional GA at 20:00, the confirmation lock at 22:00, the binding GA at 22:15 and pg_dump backups at 03:00. A 120-second watchdog wraps the binding run; on crash, timeout or OOM the deterministic greedy_baseline_matcher assigns commuters by spatial proximity, logs SEV-2 with full traceback and alerts the dispatcher, while notifications still precede 22:30.",
     "No broker infrastructure and immunity to API restarts; horizontal worker scaling would require database-backed job locking."),
    ("3.8.6", "DDR-0001: Data Model, Schema Evolution and Concurrency",
     "Concurrent confirmation of the last seat must never overbook, migrations must never cause downtime, and sensitive access must be auditable.",
     "Seat mutations execute under pessimistic row locking (SELECT ... FOR UPDATE) inside one transaction with a capacity check before decrement. The schema enforces CHECK (active_seats >= 0 AND active_seats <= vehicle_capacity), UNIQUE (subscription_id, service_date, leg) and UNIQUE (ride_instance_id, rider_id). Migrations follow expand-contract with tested downgrade paths. sensitive_access_log is append-only with UPDATE and DELETE revoked. Telemetry stores event_time and received_at separately so out-of-order packets order correctly.",
     "Zero double-booking and zero-downtime migrations; row locks must be held only for milliseconds."),
    ("3.8.7", "AIDR-0001: Carpool Multi-Constraint Optimizer",
     "Matching N commuters to M vehicles under capacity, time-window, detour and gender constraints is NP-hard; brute force is O(M^N).",
     "A DEAP genetic algorithm with an integer chromosome where gene i holds the vehicle id of commuter i (-1 unassigned). Hard constraints are strict pre-GA predicates, never soft weights: gender-safety pruning, 1.5 km maximum pickup detour and capacity repair or death penalty. Fitness minimises weighted detour minus cost savings and safety rating, equivalent to the maximisation form stated in Chapter 2. Academic defence requires a greedy insertion baseline, an exact optimal-overlap bound with the GA reaching at least 95 percent of it while exceeding the baseline, every pickup within the 1.5 km detour limit, and exportable convergence plots.",
     "High-quality rosters for 500+ commuter pairs in under 60 seconds with publishable comparison data; non-determinism requires fixed seeds in tests."),
    ("3.8.8", "AIDR-0002: Hybrid Driver Scoring and Risk Classifier",
     "A purely learned model has no data for new drivers, and uncalibrated probabilities cause erratic suspensions.",
     "S_final = a·S_heuristic + (1-a)·S_ML with a = max(0.2, 1 - N_trips/30), moving from fully heuristic at zero trips to 80 percent ML-weighted at thirty trips. The classifier is regularised logistic regression or gradient boosting wrapped in CalibratedClassifierCV with Platt or isotonic scaling, verified by Brier score below 0.15 and reliability diagrams. Scoring runs nightly in shadow mode; live requests read precomputed scores.",
     "Smooth cold-start behaviour and calibrated probabilities with zero hot-path latency; synthetic history generators are needed to bootstrap training."),
    ("3.8.9", "AIDR-0003: Real-Time Spatio-Temporal Anomaly Engine",
     "Deep networks for trajectory anomaly detection bring false positives from GPS drift, battery drain, black-box behaviour and heavy data needs.",
     "A deterministic 300-metre corridor built with Shapely or PostGIS ST_Buffer in a metric projection. Deviation fires after 60 seconds (20 consecutive pings) outside; an unplanned stop fires below 3 km/h for 300 seconds outside scheduled zones. The hot path never blocks on Google Roads API; snapping runs as deferred batch enrichment. Incidents are persisted before fanout.",
     "Fully explainable, sub-millisecond, immune to third-party outage and meeting the 95 percent simulated accuracy benchmark; each route needs a precomputed polyline."),
    ("3.8.10", "FDR-0001: Design Tokens and Interactive States",
     "Generated interfaces drift into generic templates, uncalibrated contrast and inconsistent spacing.",
     "The Ethereal Glass archetype on a deep slate canvas with semantic emerald, amber and crimson accents, double-bezel cards and a geometric grotesque type hierarchy. A single tokens.json is the only source of colour, radius and spacing values: zero raw hex and zero arbitrary pixel sizes in Flutter or React code. Every interactive element implements six states (default, hover, active, focus-visible, disabled, loading), and critical controls meet 48x48 dp with high-contrast night aesthetics in driver mode.",
     "Consistent, accessible surfaces across both frontends enforced by CI token lints; tokens must be compiled before any UI work begins."),
]


def build(doc):
    heading(doc, 1, "Chapter 3. System Design")
    para(doc, "This chapter presents the behavioural and structural design of SmartRide. All diagrams are "
              "derived from the ratified decision records and the consolidated genesis specification; the "
              "Mermaid source for every figure is delivered alongside this report in the diagrams folder.", align="justify")

    heading(doc, 2, "3.1 Use Case Diagram")
    para(doc, "Figure 3.1.1 shows the fourteen system use cases and the five actors that participate in "
              "them: the rider, the driver, the dispatcher, the parent or guardian consuming the live share "
              "link, and the nightly worker scheduler that initiates optimisation and risk scoring.", align="justify")
    landscape_section(doc)
    figure(doc, "fig_3_1_1_usecase.png", "Figure 3.1.1 SmartRide use case diagram", landscape=True)
    portrait_section(doc)

    heading(doc, 2, "3.2 Activity Diagrams")
    heading(doc, 3, "3.2.1 Overall System Workflow")
    para(doc, "The overall workflow traces a commuter from registration through verification, subscription, "
              "the nightly two-phase optimisation, live telemetry monitoring and settlement, including the "
              "safety branch that persists incidents before fanout and returns control to the dispatcher "
              "queue.", align="justify")
    figure(doc, "fig_3_2_1_activity_overall.png", "Figure 3.2.1 Overall system workflow activity diagram")
    for i, (uc, title, desc) in enumerate(ACT, start=2):
        heading(doc, 3, f"3.2.{i} {title} ({uc})")
        para(doc, desc, align="justify")
        figure(doc, f"fig_3_2_{i}_activity_uc{int(uc[2:]):02d}.png", f"Figure 3.2.{i} Activity diagram for {uc} {title}")

    heading(doc, 2, "3.3 Sequence Diagrams")
    para(doc, "Each sequence diagram details the message order between the participating components for one "
              "use case, using the identifiers established in Chapter 2.", align="justify")
    for i, (uc, desc) in enumerate(SEQ, start=1):
        heading(doc, 3, f"3.3.{i} {uc} Sequence")
        para(doc, desc, align="justify")
        figure(doc, f"fig_3_3_{i}_seq_uc{int(uc[2:]):02d}.png", f"Figure 3.3.{i} Sequence diagram for {uc}")

    heading(doc, 2, "3.4 Software Architecture Diagram")
    para(doc, "The deployment topology separates client, gateway, service and data tiers. The FastAPI "
              "modular monolith and the isolated worker share PostgreSQL and Redis but not a process; the "
              "contracts package compiles the auto-generated OpenAPI specification into typed Dart and "
              "TypeScript clients, eliminating schema drift between surfaces.", align="justify")
    landscape_section(doc)
    figure(doc, "fig_3_4_1_architecture.png", "Figure 3.4.1 SmartRide software architecture diagram", landscape=True)
    portrait_section(doc)

    heading(doc, 2, "3.5 Class Diagram")
    para(doc, "The structural model is presented in three views: identity and subscription classes, ride "
              "execution classes, and the commercial and service classes that implement scoring, "
              "optimisation, corridor evaluation and notification.", align="justify")
    figure(doc, "fig_3_5_1_class.png", "Figure 3.5.1 Class diagram: identity and subscription domain")
    figure(doc, "fig_3_5_2_class_services.png", "Figure 3.5.2 Class diagram: ride execution domain")
    figure(doc, "fig_3_5_3_class_services.png", "Figure 3.5.3 Class diagram: commercial entities and service classes")

    heading(doc, 2, "3.6 Database Diagram (ERD)")
    para(doc, "The relational model is normalised to third normal form with PostGIS geometry columns. The "
              "first view covers identity and supply, the second the daily ride execution and its telemetry, "
              "and the third the commercial, audit and worker-operational tables.", align="justify")
    figure(doc, "fig_3_6_1_erd.png", "Figure 3.6.1 Entity-relationship diagram: users, drivers, subscriptions and carpool groups")
    figure(doc, "fig_3_6_2_erd_rides.png", "Figure 3.6.2 Entity-relationship diagram: ride instances, bookings, telemetry and anomalies")
    figure(doc, "fig_3_6_3_erd_operational.png", "Figure 3.6.3 Entity-relationship diagram: bidding, ratings, wallet, audit and job runs")

    heading(doc, 2, "3.7 Collaboration Diagram")
    para(doc, "Figure 3.7.1 shows the collaboration for the nightly binding optimisation, the most "
              "concurrency-critical interaction in the system: the scheduler loads the locked roster, "
              "dispatches the watched genetic-algorithm run, reads precomputed hybrid scores, commits "
              "assignments (or the greedy fallback) and drives notification before 22:30.", align="justify")
    figure(doc, "fig_3_7_1_collaboration.png", "Figure 3.7.1 Collaboration diagram for the nightly binding optimisation")

    heading(doc, 2, "3.8 Architecture Decisions")
    para(doc, "The following subsections summarise each ratified decision record in context-decision-"
              "consequence form. All ten records carry status ACCEPTED, dated 2026-10-12, authored jointly by "
              "the two team members under the supervision of Dr. Tahir Maqsood.", align="justify")
    for num, title, ctx, dec, cons in ADRS:
        heading(doc, 3, f"{num} {title}")
        para(doc, "Context. " + ctx, align="justify")
        para(doc, "Decision. " + dec, align="justify")
        para(doc, "Consequences. " + cons, align="justify")
