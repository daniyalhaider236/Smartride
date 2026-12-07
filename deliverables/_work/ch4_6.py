"""Chapters 4, 5, 6 and appendices."""
from docbuild import bullets, figure, heading, landscape_section, para, portrait_section, table
from docx.shared import Pt

DESIGN_DATE = "12-Nov-2026"

TESTS = [
    ("TC-01", "UC01", "Authentication", "Mobile / Auth", "U. Khalid",
     "Verify phone OTP registration and Firebase-to-JWT exchange produce a working authenticated session.",
     ["App installed; test phone whitelisted in Firebase; backend and database running."],
     ["1. Enter a whitelisted phone number and request an OTP. Expected: SMS OTP dispatched.",
      "2. Submit the OTP. Expected: Firebase ID token issued.",
      "3. Observe POST /api/v1/auth/exchange-firebase-token. Expected: HTTP 200 with access and refresh tokens and meta.request_id.",
      "4. Restart the app. Expected: session restored from flutter_secure_storage without re-login.",
      "5. Submit an invalid OTP three times. Expected: rejection and rate limit after the third attempt per 10 minutes."],
     "Authenticated session persisted; user row present in PostgreSQL; revoked tokens refused."),
    ("TC-02", "UC02", "Driver onboarding", "Mobile / Onboarding", "U. Khalid",
     "Verify guided document capture, compressed upload, dispatcher review and audited status change.",
     ["Driver authenticated; dispatcher account with safety_officer role; object storage reachable."],
     ["1. Capture CNIC and licence with the guided scanner. Expected: bounding-box overlay and legibility check.",
      "2. Upload. Expected: object under 500 KB stored privately; verification case PENDING.",
      "3. As dispatcher, open the review screen and reveal the CNIC scan. Expected: sensitive_access_log row appended.",
      "4. Approve. Expected: verification_status APPROVED and driver notified.",
      "5. Repeat with a second driver and apply a canned rejection. Expected: REJECTED with reason and re-upload path."],
     "Verification status terminal; every reveal audit-logged; no public object URLs."),
    ("TC-03", "UC03", "Subscription creation", "Mobile / Subscriptions", "U. Khalid",
     "Verify recurring subscription persistence with geometry, weekday mask, women-only and exam-mode options.",
     ["Rider authenticated; Lahore corridor map loaded."],
     ["1. Select pickup and dropoff. Expected: Smart Corner suggestion within 200 m offered.",
      "2. Choose Mon/Wed/Fri with 08:00 and 16:30 times. Expected: days_mask built correctly.",
      "3. Enable women-only. Expected: flag persisted and non-matching drivers excluded from later queries.",
      "4. Enable exam mode for two weeks. Expected: temporary window applied without cancelling the subscription.",
      "5. Query the subscription list. Expected: ACTIVE subscription with indexed geometries."],
     "Subscription ACTIVE with pickup_geom and dropoff_geom indexed by GiST."),
    ("TC-04", "UC04", "Driver availability", "Mobile / Driver", "U. Khalid",
     "Verify zone corridor, departure window and detour tolerance persist and admit the driver to the pool.",
     ["Driver verified."],
     ["1. Set origin and destination. Expected: corridor preview rendered.",
      "2. Set departure window and 3 km detour tolerance. Expected: values validated and stored.",
      "3. Toggle online. Expected: driver appears in the nightly candidate pool query.",
      "4. Toggle offline. Expected: driver excluded from the next provisional run."],
     "Availability state consistent between app and nightly roster."),
    ("TC-05", "UC05", "Daily confirmation", "Worker / Scheduling", "D. Haider",
     "Verify the 20:00 push, skip credit and 22:00 confirmation lock behaviour.",
     ["Active subscription; worker scheduler running; device clock synchronised to PKT."],
     ["1. Await the 20:00 push. Expected: high-priority FCM notification received.",
      "2. Take no action until 22:00. Expected: ride instance locked CONFIRMED (silence confirms).",
      "3. On a second day tap Skip at 21:00. Expected: subscription extended by one day or wallet credited.",
      "4. Inspect the 22:15 roster. Expected: confirmed rider present, skipped rider absent."],
     "Roster reflects confirmation and skip outcomes; wallet ledger shows credit where applicable."),
    ("TC-06", "UC06", "Nightly optimisation", "Worker / Optimizer", "D. Haider",
     "Verify binding GA output, hard-constraint satisfaction and the greedy fallback guarantee.",
     ["Seeded roster of at least 20 commuters and 5 drivers; fixed random seed 42."],
     ["1. Run the 22:15 binding job. Expected: completion under the 120-second watchdog and SEV-0 in job_runs.",
      "2. Validate every assignment. Expected: capacity, time-window, 1.5 km detour and gender predicates satisfied.",
      "3. Force a GA exception and re-run. Expected: greedy_baseline_matcher roster committed, SEV-2 logged, dispatcher alerted.",
      "4. Compare GA versus greedy on the seeded roster. Expected: GA route overlap at least 95 percent of the proven optimum and above greedy, every pickup within 1.5 km.",
      "5. Check notification time. Expected: all commuters notified before 22:30 in both paths."],
     "Assignments committed in both success and fallback paths; benchmark evidence exported to CSV/PNG."),
    ("TC-07", "UC07", "No-show mitigation", "Worker / ML", "U. Khalid",
     "Verify calibrated risk scoring, the 0.65 trigger and standby pre-alerting.",
     ["Trained calibrated classifier or synthetic training set; confirmed roster."],
     ["1. Run nightly scoring. Expected: probability per rider plus reliability diagram and Brier score below 0.15.",
      "2. Inject a rider with P = 0.70. Expected: high-priority reminder 60 minutes before pickup.",
      "3. Do not confirm within 15 minutes. Expected: nearest standby driver pre-alerted.",
      "4. Confirm within 15 minutes. Expected: no standby alert raised."],
     "Mitigation actions traceable to scored probabilities; calibration artefacts stored."),
    ("TC-08", "UC08", "Driver reassignment", "Backend / Reassignment", "D. Haider",
     "Verify the 45/30/20-minute escalation tiers and surge fallback.",
     ["Confirmed ride instance with a primary driver; at least three ranked backups in the corridor."],
     ["1. Simulate primary inactivity at T-45. Expected: primary alerted.",
      "2. Remain inactive at T-30. Expected: top-3 backups queried from the scoring pool.",
      "3. Accept as backup B. Expected: subscription transferred and rider notified with new captain and ETA.",
      "4. Repeat with no acceptance by T-20. Expected: surge single broadcast issued and rider informed."],
     "Rider holds a valid assignment or surge broadcast in every branch; escalation log complete."),
    ("TC-09", "UC09", "Fare negotiation", "Mobile / Bidding", "U. Khalid",
     "Verify Market-Fair baseline display, bidding loop, deviation flagging and ledger settlement.",
     ["Ride instance for the service date; fuel index configured."],
     ["1. Open the bidding sheet. Expected: baseline fuel cost and fair range displayed before any bid.",
      "2. Submit an offer 40 percent above baseline. Expected: bid flagged for operations review.",
      "3. Driver counters; rider accepts. Expected: fare_agreed recorded on the ride instance.",
      "4. Inspect the wallet. Expected: escrow entry and weekly settlement ledger row."],
     "Agreed fare immutable after settlement; flagged bids visible in the dispatcher audit view."),
    ("TC-10", "UC10", "Live tracking", "Mobile / Tracking", "U. Khalid",
     "Verify telemetry cadence, cursor ingestion, WebSocket fanout, ETA and share link.",
     ["Trip in progress; foreground service active; dispatcher and rider sessions open."],
     ["1. Move above 20 km/h. Expected: pings every 3 seconds; stationary periods every 10 seconds.",
      "2. Observe Redis. Expected: GEOADD cursor with 30-second TTL, no PostgreSQL write per ping.",
      "3. Observe rider map. Expected: marker update under one second and mu + 1.65 sigma ETA shown.",
      "4. Open the share link in a plain browser. Expected: live position and ETA without login.",
      "5. Cut the network for 60 seconds then restore. Expected: queued events flush in chronological order."],
     "telemetry_logs carry distinct event_time and received_at; no event loss across dropout."),
    ("TC-11", "UC11", "Anomaly detection", "Backend / Safety", "D. Haider",
     "Verify corridor deviation and stop rules, persist-before-fanout and dispatcher queueing.",
     ["Active trip with precomputed 300 m corridor; simulated GPS feed available."],
     ["1. Feed points inside the corridor with plus or minus 15 m jitter. Expected: no alert.",
      "2. Feed 20 consecutive pings outside the corridor. Expected: DEVIATION_ANOMALY at 60 seconds.",
      "3. Feed 300 seconds below 3 km/h outside scheduled zones. Expected: UNSCHEDULED_STOP.",
      "4. Kill the dispatcher socket before persistence completes. Expected: no fanout until the commit succeeds.",
      "5. Run the simulated scenario suite. Expected: confusion-matrix accuracy of at least 95 percent."],
     "trip_anomalies committed before any broadcast; alert queued NEW with audio beacon."),
    ("TC-12", "UC12", "Emergency SOS", "Mobile / Safety", "U. Khalid",
     "Verify dual-vector SOS, SMS fallback and the I-am-safe countdown.",
     ["Active trip; device with SIM; emergency contacts configured."],
     ["1. Hold the SOS control for 3 seconds. Expected: escalating haptics then trigger.",
      "2. Observe backend. Expected: SOS persisted before fanout; console banner and map focus.",
      "3. Observe contacts. Expected: FCM and SMS with live tracking URL.",
      "4. Disable mobile data and trigger again. Expected: OS SMS intent still dispatches via SIM.",
      "5. Ignore the 30-second countdown. Expected: escalation to the safety dispatcher."],
     "SOS incident durable in PostgreSQL; both vectors evidenced in logs."),
    ("TC-13", "UC13", "Dispatcher triage", "WebAdmin / Dispatch", "U. Khalid",
     "Verify alert queue state machine, RBAC session handling and sensitive reveal auditing.",
     ["Dispatcher accounts for each RBAC role; at least one NEW alert."],
     ["1. Log in as dispatcher. Expected: HTTP-only SameSite=Strict cookie issued.",
      "2. Acknowledge and investigate an alert, revealing a phone number. Expected: sensitive_access_log append.",
      "3. Resolve with a note. Expected: state RESOLVED and commuter notified.",
      "4. Attempt the same reveal as an unauthorised role. Expected: 403 with the standard error envelope.",
      "5. Run the Playwright golden path. Expected: login, review, map load and acknowledgment pass."],
     "Alert history complete; unauthorized reveals impossible and unlogged reveals absent."),
    ("TC-14", "UC14", "Ratings and scores", "Backend / Scoring", "D. Haider",
     "Verify two-way rating capture and nightly score refresh including alpha decay.",
     ["Completed trip; both parties authenticated."],
     ["1. Submit rider and driver ratings with tags. Expected: rows stored against the ride instance.",
      "2. Attempt a duplicate rating. Expected: rejection by the unique ride-rater constraint.",
      "3. Run nightly scoring. Expected: RuleScore components and blended score refreshed.",
      "4. Inspect a driver at 0 and at 30 trips. Expected: alpha of 1.0 and 0.2 respectively."],
     "punctuality_score and matching priority updated; blend weights match AIDR-0002."),
]

WBS_ROWS = [
    ["Task-1.1", "Repository foundation and Git initialisation", "Daniyal", "READY"],
    ["Task-1.2", "Container topology and local dev environment", "Daniyal", "PENDING"],
    ["Task-1.3", "Backend and worker skeleton scaffolding", "Daniyal", "PENDING"],
    ["Task-1.4", "Shared API contracts and envelope codegen", "Daniyal", "PENDING"],
    ["Task-1.5", "Core port interfaces and architecture seams", "Daniyal", "PENDING"],
    ["Task-1.6", "Database migration baseline and PostGIS setup", "Daniyal", "PENDING"],
    ["Task-1.7", "Continuous integration gates and verification", "Umer", "PENDING"],
    ["Task-1.8", "Design system tokens and Muses boundary", "Umer", "PENDING"],
    ["Task-2.1", "Users, authentication and verification schema", "Daniyal", "PENDING"],
    ["Task-2.2", "Driver profiles and vehicle documentation", "Daniyal", "PENDING"],
    ["Task-2.3", "Recurring subscriptions and recurrence generator", "Daniyal", "PENDING"],
    ["Task-2.4", "PostGIS GiST spatial indexing and spatial seams", "Daniyal", "PENDING"],
    ["Task-2.5", "Seat allocation aggregate and pessimistic lock", "Daniyal", "PENDING"],
    ["Task-2.6", "Fare calculation and wallet ledger", "Daniyal", "PENDING"],
    ["Task-2.7", "Durable safety and incident persistence", "Daniyal", "PENDING"],
    ["Task-2.8", "Mock commute fixtures and seed scripts", "Umer", "PENDING"],
    ["Task-3.1", "Auth API and Firebase ID token exchange", "Daniyal", "PENDING"],
    ["Task-3.2", "Subscriptions and commuter schedule API", "Daniyal", "PENDING"],
    ["Task-3.3", "Carpool booking and seat reservation API", "Daniyal", "PENDING"],
    ["Task-3.4", "Real-time driver telemetry WebSocket gateway", "Daniyal", "PENDING"],
    ["Task-3.5", "Emergency SOS dual-vector API gateway", "Daniyal", "PENDING"],
    ["Task-3.6", "Dedicated worker container and APScheduler", "Daniyal", "PENDING"],
    ["Task-3.7", "GA failure watchdog and greedy baseline fallback", "Daniyal", "PENDING"],
    ["Task-3.8", "Durable outbox relay and push notification worker", "Daniyal", "PENDING"],
    ["Task-4.1", "Flutter scaffold and Riverpod architecture core", "Umer", "PENDING"],
    ["Task-4.2", "Mobile design tokens and Ethereal Glass theme", "Umer", "PENDING"],
    ["Task-4.3", "Authentication and phone OTP verification flow", "Umer", "PENDING"],
    ["Task-4.4", "Commuter recurring ride subscription view", "Umer", "PENDING"],
    ["Task-4.5", "Background GPS service and OEM battery bypass", "Umer", "PENDING"],
    ["Task-4.6", "Live vehicle tracking and 60 fps route display", "Umer", "PENDING"],
    ["Task-4.7", "Zero-delay SOS screen and dual-vector trigger", "Umer", "PENDING"],
    ["Task-4.8", "Web admin portal (Vite + React + MapLibre GL)", "Umer", "PENDING"],
    ["Task-5.1", "DEAP genetic algorithm multi-objective core", "Daniyal", "PENDING"],
    ["Task-5.2", "Empirical baseline comparator and overlap metrics", "Daniyal", "PENDING"],
    ["Task-5.3", "Hybrid driver scoring and Platt/Brier calibration", "Umer", "PENDING"],
    ["Task-5.4", "Deterministic 300 m spatial corridor anomaly engine", "Daniyal", "PENDING"],
    ["Task-5.5", "Lazy Google Roads API snapping and batch enrichment", "Umer", "PENDING"],
    ["Task-5.6", "End-to-end system smoke verification and golden path", "Both", "PENDING"],
]

TOOLS = [
    ["Backend framework", "Python 3.12 + FastAPI (Uvicorn, uvloop)", "3.12 / 0.115+", "Async REST and WebSocket gateway; unified language with the AI stack", "ADR-0001"],
    ["Mobile framework", "Flutter (Dart) with Riverpod 2.x, freezed, dio", "3.24+ / 3.5+", "Single rider/driver codebase, Clean Architecture, typed network clients", "ADR-0003"],
    ["Web admin", "Vite + React + TypeScript, Tailwind, shadcn/ui", "React 18/19", "Dispatcher console with virtualised tables and alert queue", "ADR-0004"],
    ["Web map engine", "MapLibre GL JS (react-map-gl/maplibre)", "latest LTS", "Open-source vector tiles, zero per-MAU billing", "ADR-0004"],
    ["Mobile maps", "google_maps_flutter", "current", "Road-accurate rendering and polylines in Lahore", "ADR-0003"],
    ["Database", "PostgreSQL + PostGIS, GeoAlchemy2, Alembic", "16 / 3.4", "System of record; GiST R-tree spatial indexing; ACID seat locking", "ADR-0002, DDR-0001"],
    ["ORM / driver", "SQLAlchemy (asyncio) + asyncpg", "2.0", "Async queries with registered WKB geometry codec", "ADR-0002"],
    ["Cache / telemetry", "Redis, slowapi", "7.x", "Ephemeral GEOADD cursor, Pub/Sub, sliding-window rate limits", "ADR-0002"],
    ["Worker", "APScheduler + ProcessPoolExecutor (spawn)", "3.x", "Isolated nightly optimisation and batch scoring", "ADR-0005"],
    ["Optimisation", "DEAP, NumPy, SciPy, Shapely", "1.4+", "Integer-chromosome genetic algorithm and corridor geometry", "AIDR-0001, AIDR-0003"],
    ["Machine learning", "scikit-learn (CalibratedClassifierCV), joblib", "1.x", "Calibrated logistic regression, random forest challenger, model registry", "AIDR-0002"],
    ["Auth / push", "Firebase Phone Auth, Firebase Admin SDK, FCM", "current", "SMS OTP, ID-token verification, high-priority notifications", "ADR-0001, ADR-0003"],
    ["Object storage", "Cloudflare R2 with pre-signed URLs", "S3-compatible", "Private CNIC and licence documents, zero egress fees", "Genesis Q5.13"],
    ["Contracts", "OpenAPI 3.0 + openapi-generator-cli", "3.0", "Mechanical Dart and TypeScript client generation", "ADR-0001"],
    ["Containerisation", "Docker Compose (postgres, redis, backend, worker, web-admin), Nginx", "current", "One-command local ecosystem; TLS 1.3 reverse proxy in production", "Genesis Q5.17-Q5.18"],
    ["Hosting target", "Linux VPS (Ubuntu 22.04, 4 vCPU, 8 GB) [TBD - source needed: provider contract]", "22.04 LTS", "Public HTTPS API for live tracking trials", "Genesis Q5.20"],
    ["Design system", "design-system/tokens.json (Ethereal Glass)", "FDR-0001", "Single source for colour, radius and spacing; zero arbitrary values", "FDR-0001"],
    ["Testing", "pytest, Playwright, Vitest, Postman", "current", "Unit, E2E golden path and API debugging", "Genesis Q1.18"],
    ["Management / docs", "GitHub, Jira or MS Project, Figma, Microsoft Word, Turnitin", "current", "Version control, scheduling, UI design, reporting and similarity checks", "Proposal §9.3-9.4"],
]


def build(doc):
    heading(doc, 1, "Chapter 4. System Testing")
    heading(doc, 2, "4.1 Test Case Design")
    para(doc, "Fourteen test cases cover the fourteen use cases and requirement groups. Because the "
              "repository currently contains no product source files, no runtime and no tests, every case "
              "is recorded as Pending: Executed by, Execution Date and Actual Result are intentionally left "
              "blank and no case is marked Pass.", align="justify")
    for i, (tc, uc, name, subsys, designer, desc, pres, steps, post) in enumerate(TESTS, start=1):
        heading(doc, 3, f"4.1.{i} {tc} {name}")
        table(doc, f"Table 4.1.{i} Test case {tc}: {name}",
              ["Field", "Value"],
              [["Test Case #", tc],
               ["Heading", f"4.1.{i}"],
               ["Name", name],
               ["System", "SmartRide"],
               ["Subsystem", subsys],
               ["Designed by", designer],
               ["Designed Date", DESIGN_DATE],
               ["Executed by", ""],
               ["Execution Date", ""],
               ["Description", desc],
               ["Pre-conditions", " ".join(pres)],
               ["Steps", "\n".join(steps)],
               ["Actual Result", ""],
               ["Pass/Fail", "Pending"],
               ["Post Conditions", post],
               ["Traceability", f"{uc} / FR{uc[2:]} / Figure 3.2.{int(uc[2:]) + 1} / Figure 3.3.{int(uc[2:])}"]],
              widths=[1.2, 5.1], size=9)

    heading(doc, 2, "4.2 Testing Strategy")
    heading(doc, 3, "4.2.1 Unit Testing")
    para(doc, "Pure domain logic is tested in isolation with pytest: the alpha-decay blend and RuleScore "
              "arithmetic, corridor buffer construction in metric projection, hard-constraint predicates, "
              "days_mask recurrence generation and the unified error envelope. Genetic-algorithm tests fix "
              "the random seed (random.seed(42)) so evolutionary results are reproducible, as required by "
              "AIDR-0001. Concurrency unit tests exercise the pessimistic seat lock by issuing parallel "
              "booking coroutines against a single remaining seat (Task-2.5).", align="justify")
    heading(doc, 3, "4.2.2 Integration Testing")
    para(doc, "Integration tests run the Dockerised stack and verify seams end to end: Firebase token "
              "exchange against PostgreSQL upsert, telemetry WebSocket against the Redis cursor with "
              "persist-before-fanout assertions, the worker schedule matrix against job_runs auditing, and "
              "the contracts package against generated Dart and TypeScript clients (Task-1.7 verification "
              "gate). The greedy fallback path is integration-tested by injecting GA timeouts and "
              "out-of-memory conditions and asserting that a committed roster and SEV-2 record still "
              "appear before 22:30.", align="justify")
    heading(doc, 3, "4.2.3 System Testing")
    para(doc, "System testing executes the golden commute path - onboard, subscribe, confirm, match, track, "
              "complete - as a single smoke suite (Task-5.6), plus the academic evaluation package mandated "
              "by the decision records: Brier score below 0.15 with reliability diagrams for both "
              "classifiers, a confusion matrix demonstrating at least 95 percent anomaly-detection accuracy "
              "on simulated deviation scenarios, GA-versus-greedy benchmarks showing the GA at least 95 percent "
              "of the proven optimal route overlap and above greedy, generation-wise convergence plots, and a "
              "probabilistic-ETA study demonstrating at least 20 percent late-arrival reduction against "
              "distance-over-speed estimates. The dispatcher portal is exercised with Playwright across "
              "login, document review, live map load and alert acknowledgment.", align="justify")
    heading(doc, 3, "4.2.4 Acceptance Testing")
    para(doc, "Acceptance is measured against the proposal success criteria and the beta benchmarks of the "
              "genesis specification: at least 80 percent reduction in daily booking effort, late-arrival "
              "rate below 5 percent, at least 90 percent agreement on a felt-safer Likert item and a System "
              "Usability Score of at least 70, together with a live supervisor demonstration of the "
              "functional mobile application. Acceptance evidence for these human-subject metrics is "
              "pending the beta trial [TBD - source needed: live beta telemetry].", align="justify")

    heading(doc, 1, "Chapter 5. Implementation")
    heading(doc, 2, "5.1 Work Breakdown Structure (WBS) and Gantt Chart")
    para(doc, "The project is organised into six phases across the academic window August 2026 to May 2027, "
              "decomposed in the repository roadmap into five epics and thirty-six leaf tasks, each capped "
              "at five files and 300 net lines of change. Table 5.1.1 lists the leaf tasks with their "
              "owners and current status; only Task-1.1 is READY, all remaining tasks are PENDING.", align="justify")
    figure(doc, "fig_5_1_1_wbs.png", "Figure 5.1.1 Work breakdown structure: project phases")
    table(doc, "Table 5.1.1 Work breakdown structure leaf tasks and status",
          ["Task ID", "Task title", "Owner", "Status"], WBS_ROWS,
          widths=[0.8, 3.6, 0.9, 0.9], size=8)
    landscape_section(doc)
    figure(doc, "fig_5_1_2_gantt.png", "Figure 5.1.2 Gantt chart: backend, data and AI track (Daniyal Haider)", landscape=True)
    figure(doc, "fig_5_1_3_gantt_mobile.png", "Figure 5.1.3 Gantt chart: mobile, AI and web admin track (Umer Khalid)", landscape=True)
    portrait_section(doc)

    heading(doc, 2, "5.2 Team Roles and Responsibilities")
    para(doc, "Responsibilities follow the proposal allocation; the technology wording follows the ratified "
              "decision records, and both members are joint authors of every ADR.", align="justify")
    table(doc, "Table 5.2.1 Individual activities and tentative deadlines",
          ["Team member", "Activity", "Tentative date"],
          [
              ["Daniyal Haider (Group Leader and Backend Architect)", "Literature survey and Software Requirement Specification documentation", "August 2026"],
              ["", "Design of the modular database schema (user, subscription, ride and payment modules)", "September 2026"],
              ["", "Authentication and gender-verification module (Firebase phone OTP with FastAPI JWT exchange)", "October 2026"],
              ["", "Hybrid AI-driven scoring mechanism, data logging pipeline and rider cancellation risk model", "November 2026"],
              ["", "Route anomaly detection module using spatio-temporal corridor analysis", "January 2027"],
              ["", "RESTful API endpoints for frontend-backend communication and synchronisation", "March 2027"],
              ["", "Unit and integration testing across all backend modular-monolith modules", "April 2027"],
              ["", "Code documentation, final project report and system deployment", "May 2027"],
              ["Umer Khalid (Lead Developer and AI Specialist)", "Analysis of UI/UX frameworks and high-level system design (UML diagrams)", "August 2026"],
              ["", "Rider and driver UI components on the modular design system", "October 2026"],
              ["", "Subscription management dashboard for weekly and monthly ride tracking", "November 2026"],
              ["", "Fare negotiation and bidding module with suggested pricing logic", "December 2026"],
              ["", "Probabilistic ETA prediction integration using historical traffic models", "February 2027"],
              ["", "Multi-constraint carpool optimisation algorithm using the DEAP library", "March 2027"],
              ["", "Web admin and operations dispatcher portal (Vite + React + MapLibre GL JS)", "March 2027"],
              ["", "Final UI/UX refinement, beta testing and Turnitin/AI report generation", "May 2027"],
          ], widths=[2.0, 3.3, 1.0], size=9)

    heading(doc, 2, "5.3 Tools and Technologies")
    para(doc, "Table 5.3.1 records the implementation stack exactly as ratified; the source column cites the "
              "governing decision record.", align="justify")
    table(doc, "Table 5.3.1 Tools and technologies",
          ["Category", "Tool / technology", "Version", "Purpose", "Source"], TOOLS,
          widths=[1.1, 2.1, 0.8, 1.8, 0.7], size=8)

    heading(doc, 2, "5.4 Implementation Details")
    para(doc, "The monorepo separates apps/mobile (Flutter), apps/web-admin (React), services/backend "
              "(FastAPI modular monolith), services/worker (APScheduler compute) and packages/contracts "
              "(OpenAPI schemas and generated clients). Domain modules - auth, subscriptions, carpool "
              "optimiser, bidding, telemetry anomalies and safety - share one memory space, connection pool "
              "and async runtime, and core domain code carries no vendor SDK dependencies.", align="justify")
    para(doc, "All HTTP failures return the unified envelope below, and every log line, error and outgoing "
              "header carries the correlation identifier supplied by the client or generated by the ASGI "
              "middleware:", align="justify")
    para(doc, '{ "success": false, "error": { "code": "SEAT_CAPACITY_EXCEEDED", "message": "This carpool has '
              'reached its maximum passenger capacity of 4.", "details": {} }, "meta": { "request_id": '
              '"req_01j9x...", "timestamp": "2026-10-07T09:00:00Z" } }', size=10)
    table(doc, "Table 5.4.1 Worker schedule matrix (PKT)",
          ["Job", "Schedule", "Engine", "Output"],
          [["Provisional carpool run", "20:00 daily", "APScheduler to ProcessPool", "carpool_provisional_matches"],
           ["Confirmation deadline", "22:00 daily", "Database lock trigger", "Ride instance status locked"],
           ["Binding GA run", "22:15 daily", "DEAP GA to ProcessPool (120 s watchdog)", "carpool_assignments + FCM push"],
           ["Nightly ML batch scoring", "after binding run", "ProcessPool, shadow mode", "Precomputed driver scores"],
           ["Database backup", "03:00 daily", "pg_dump shell job", "Compressed offsite object storage"]],
          widths=[1.6, 1.1, 2.0, 1.6], size=9)
    para(doc, "Local development boots the full ecosystem with a single docker compose up command consuming "
              "under 1.8 GB RAM; production targets a single Linux VPS behind an Nginx reverse proxy "
              "enforcing TLS 1.3, routing /api to Uvicorn, /ws to the WebSocket gateway and /admin to the "
              "Vite build [TBD - source needed: executed hosting contract]. Reproducible demonstrations use "
              "scripts/seed_db.py to scaffold twenty student commuters along Lahore corridors, five verified "
              "drivers and one month of historical commute logs.", align="justify")

    heading(doc, 2, "5.5 Screenshots")
    para(doc, "The application has not yet been implemented; the following placeholders reserve the figure "
              "numbers that beta-trial captures will occupy.", align="justify")
    for i, cap in enumerate([
        "Figure 5.5.1 [Screenshot placeholder] Rider subscription creation with Smart Corner suggestion",
        "Figure 5.5.2 [Screenshot placeholder] Driver live tracking screen with probabilistic ETA",
        "Figure 5.5.3 [Screenshot placeholder] Dispatcher console alert queue with MapLibre fleet map",
        "Figure 5.5.4 [Screenshot placeholder] Fare negotiation sheet with Market-Fair baseline",
    ], start=1):
        p = para(doc, "[Screenshot to be inserted after beta implementation]", align="center", size=10)
        cp = doc.add_paragraph(style="FigCaption")
        cp.add_run(cap)

    heading(doc, 2, "5.6 Challenges during Implementation")
    bullets(doc, [
        "OEM battery aggression on budget Android devices (MIUI, ColorOS, Transsion) can silently kill background GPS; mitigated by a foreground service plus an in-app battery-exemption and autostart deep-link gate.",
        "GPS drift of plus or minus 10-15 m in urban Lahore threatens false safety alarms; mitigated by the 300-metre corridor giving a 20x signal-to-noise margin instead of a learned anomaly model.",
        "Cold-start scarcity of labelled commute data; mitigated by synthetic trajectory generators over real corridors and by the alpha-decay blend keeping new drivers on explainable heuristics.",
        "Uncalibrated classifier confidence risking unfair driver suspension; mitigated by Platt/isotonic calibration with Brier and reliability-diagram gates.",
        "Absence of broker dead-letter queues in the broker-free worker design; mitigated by the deterministic greedy fallback with a guaranteed pre-22:30 assignment invariant.",
        "Commercial map and payment costs incompatible with a permanent zero-cost university deployment; mitigated by MapLibre open tiles and a simulated wallet with cash settlement.",
        "Seat overbooking races under concurrent confirmations; mitigated by pessimistic row locking and database-level invariant constraints.",
    ])

    heading(doc, 1, "Chapter 6. References")
    refs = [
        "Uber Technologies Inc., \"Uber - Request a Ride,\" 2026. [Online]. Available: https://www.uber.com/. [Accessed: 12-Nov-2026].",
        "Careem Technologies FZ-LLC, \"Careem - Ride, Deliver, Pay,\" 2026. [Online]. Available: https://www.careem.com/. [Accessed: 12-Nov-2026].",
        "inDrive Inc., \"inDrive - Ride Hailing with Fare Negotiation,\" 2026. [Online]. Available: https://indrive.com/. [Accessed: 12-Nov-2026].",
        "Bykea (Sastaticket Pvt. Ltd), \"Bykea - On-Demand Motorcycle Transport, Pakistan,\" 2026. [Online]. Available: https://www.bykea.com/. [Accessed: 12-Nov-2026].",
        "N. Masoud and R. Jayakrishnan, \"A real-time algorithm to solve the peer-to-peer ride-matching problem in a flexible ridesharing system,\" Transportation Research Part B, vol. 106, pp. 218-236, 2017.",
        "J. Alonso-Mora, S. Samaranayake, A. Wallar, E. Frazzoli and D. Rus, \"On-demand high-capacity ride-sharing via dynamic trip-vehicle assignment,\" Proc. Natl. Acad. Sci., vol. 114, no. 3, pp. 462-467, 2017.",
        "P. Santi, G. Resta, M. Szell, S. Sobolevsky, S. H. Strogatz and C. Ratti, \"Quantifying the benefits of vehicle pooling on shareability networks,\" Proc. Natl. Acad. Sci., vol. 111, no. 39, pp. 14036-14041, 2014.",
        "D. E. Goldberg, Genetic Algorithms in Search, Optimization and Machine Learning. Reading, MA: Addison-Wesley, 1989.",
        "J. Platt, \"Probabilistic outputs for support vector machines and comparisons to regularized likelihood methods,\" in Advances in Large Margin Classifiers, Cambridge, MA: MIT Press, 1999, pp. 61-74.",
        "A. Niculescu-Mizil and R. Caruana, \"Predicting good probabilities with supervised learning,\" in Proc. 22nd Int. Conf. Machine Learning (ICML), 2005, pp. 625-632.",
        "F.-A. Fortin, F.-M. De Rainville, M.-A. Gardner, M. Parizeau and C. Gagne, \"DEAP: Evolutionary algorithms made easy,\" J. Machine Learning Research, vol. 13, pp. 2171-2175, 2012.",
        "PostGIS Project Steering Committee, \"PostGIS 3.4 Reference Manual,\" 2024. [Online]. Available: https://postgis.net/docs/. [Accessed: 12-Nov-2026].",
        "A. van der Walt, \"Shapely: Manipulation and analysis of geometric plans,\" 2024. [Online]. Available: https://shapely.readthedocs.io/. [Accessed: 12-Nov-2026].",
        "F. Pedregosa et al., \"Scikit-learn: Machine learning in Python,\" J. Machine Learning Research, vol. 12, pp. 2825-2830, 2011.",
        "S. Ramirez et al., \"FastAPI - Modern, fast web framework for building APIs,\" 2024. [Online]. Available: https://fastapi.tiangolo.com/. [Accessed: 12-Nov-2026].",
        "Flutter Team, Google, \"Flutter documentation,\" 2026. [Online]. Available: https://docs.flutter.dev/. [Accessed: 12-Nov-2026].",
    ]
    for i, r in enumerate(refs, start=1):
        p = doc.add_paragraph()
        p.add_run(f"[{i}] {r}")
        p.paragraph_format.space_after = Pt(6)

    heading(doc, 1, "Appendix A: Contract and Schedule Reference")
    para(doc, "This appendix consolidates the cross-cutting engineering invariants cited throughout the "
              "report so that implementers can verify them in one place.", align="justify")
    table(doc, "Table A.1 Hard constraints and invariants",
          ["Invariant", "Statement", "Source"],
          [["Metric buffering", "Buffers in metres are computed in geography or a metric projection; buffering EPSG:4326 by metres is prohibited", "ADR-0002 §2.2"],
           ["Persist-before-fanout", "SOS, deviation and booking state commit to PostgreSQL before any Redis Pub/Sub fanout", "ADR-0002 §2.3; AIDR-0003 §2.3"],
           ["Assignment guarantee", "Every confirmed commuter holds an assignment before 22:30 PKT, including GA-failure fallback", "ADR-0005 §2.3"],
           ["Hard vs soft constraints", "Gender safety, capacity, time window and 1.5 km detour are strict predicates, never soft weights", "AIDR-0001 §2.2"],
           ["Append-only audit", "sensitive_access_log has UPDATE and DELETE permanently revoked", "DDR-0001 §2.3"],
           ["Event vs ingestion time", "Telemetry stores event_time and received_at separately and never conflates them", "DDR-0001 §2.4"],
           ["Token governance", "Zero raw hex and zero arbitrary pixel values outside design-system/tokens.json", "FDR-0001 §2.2"],
           ["Reversible migrations", "Every Alembic upgrade ships a tested downgrade", "DDR-0001 §2.2"]],
          widths=[1.3, 3.7, 1.3], size=9)
    table(doc, "Table A.2 Genetic algorithm hyperparameters",
          ["Parameter", "Value"],
          [["Population size P", "100"], ["Generations G", "50"], ["Crossover (two-point) Pc", "0.8"],
           ["Mutation (swap) Pm", "0.15"], ["Selection", "Tournament, k = 3"],
           ["Weights (overlap, detour, empty seats)", "1.0, 0.5, 0.2"], ["Infeasible penalty", "10,000"],
           ["Binding run watchdog", "120 seconds"], ["Test seed", "random.seed(42)"]],
          widths=[3.0, 3.0], size=9)

    heading(doc, 1, "Appendix B: Plagiarism and AI Similarity Reports")
    para(doc, "[TBD - source needed] The Turnitin plagiarism report and AI similarity report for this final "
              "document will be attached here once generated. The proposal certificate records a 15 percent "
              "similarity index for the proposal, within the 20 percent HEC limit.", align="justify")
