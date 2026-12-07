"""Chapters 1 and 2."""
from docbuild import bullets, heading, para, table

FR_GROUPS = [
    ("FR01", "Authentication and Account Management", [
        ("FR01-01", "The system shall register and authenticate riders and drivers using Firebase phone OTP verification, with whitelisted test numbers for development.", "Proposal Obj. 6; ADR-0001 §2.3; Genesis Q2.13"),
        ("FR01-02", "The system shall exchange the Firebase ID token for a SmartRide-signed JWT pair (15-minute access, 30-day refresh) at POST /api/v1/auth/exchange-firebase-token, with Redis-backed revocation.", "ADR-0001 §2.3; Genesis Q5.11"),
        ("FR01-03", "The mobile application shall support dynamic switching between Rider mode and Driver mode within a single binary and profile.", "Genesis Q2.1; ADR-0003 §2.1"),
    ]),
    ("FR02", "Driver Onboarding and Document Verification", [
        ("FR02-01", "The driver app shall capture CNIC, driving licence and vehicle documents through a guided scanner with bounding-box overlay, compress them below 500 KB and upload them to private object storage via pre-signed URLs.", "Genesis Q2.14, Q5.13"),
        ("FR02-02", "The dispatcher console shall present a side-by-side review of submitted fields and high-resolution scans with one-click approval and canned rejection reasons [TBD - source needed: complete reason catalogue].", "Genesis Q1.9"),
        ("FR02-03", "Every administrative reveal of a sensitive document or field shall append an immutable record to sensitive_access_log.", "DDR-0001 §2.3; Genesis Q1.17"),
    ]),
    ("FR03", "Recurring Subscriptions and Commute Scheduling", [
        ("FR03-01", "The system shall let a rider create weekly or monthly recurring subscriptions defined by pickup and dropoff geometry, a weekday mask and morning/evening times, without daily re-booking.", "Proposal Obj. 1; Genesis Q3.3, Q2.15"),
        ("FR03-02", "The system shall recommend a Smart Corner pickup point within a 200 m walking radius of the rider's origin to limit residential detour.", "Genesis Q3.11"),
        ("FR03-03", "The system shall flag women-only subscriptions and enforce the gender filter at the database query level so that non-matching drivers never receive the request.", "Proposal Obj. 5; Genesis Q3.7, Q2.12"),
        ("FR03-04", "The system shall support penalty-free Skip-Day up to 12 hours before pickup with subscription extension or wallet credit, and a temporary Exam Mode schedule window.", "Genesis Q3.8, Q3.18"),
    ]),
    ("FR04", "Hybrid AI-Driven Driver Scoring", [
        ("FR04-01", "The system shall compute an explainable rule-based score from route overlap, relative detour, driver rating and punctuality for cold-start drivers.", "Proposal Obj. 2; Genesis Q4.6"),
        ("FR04-02", "The system shall train a calibrated supervised classifier (logistic regression with Platt or isotonic scaling; random forest as offline challenger) on logged matching results and report Brier score below 0.15 with reliability diagrams.", "Proposal Obj. 2, Success 6.1; AIDR-0002 §2.2"),
        ("FR04-03", "The system shall blend the two scores as S = a·RuleScore + (1-a)·MLScore with a = max(0.2, 1 - N_trips/30), recomputed nightly in shadow mode with zero inference latency on the API hot path.", "AIDR-0002 §2.1, §2.3"),
    ]),
    ("FR05", "Booking, Seat Allocation and Data Integrity", [
        ("FR05-01", "The system shall reserve carpool seats inside an atomic transaction using pessimistic row locking (SELECT ... FOR UPDATE) so concurrent confirmations cannot overbook a vehicle.", "DDR-0001 §2.1; Genesis Q5.9"),
        ("FR05-02", "The database shall enforce CHECK (active_seats >= 0 AND active_seats <= vehicle_capacity), UNIQUE (subscription_id, service_date, leg) and UNIQUE (ride_instance_id, rider_id).", "DDR-0001 §2.1"),
        ("FR05-03", "All schema changes shall follow expand-contract migrations with tested reversible downgrade paths managed by Alembic.", "DDR-0001 §2.2"),
    ]),
    ("FR06", "Multi-Constraint Carpool Optimization", [
        ("FR06-01", "The optimizer shall prune candidates against hard constraints before search: gender-safety predicate, vehicle capacity, time-window overlap and a 1.5 km maximum pickup detour from the driver polyline.", "Proposal Obj. 4; AIDR-0001 §2.2"),
        ("FR06-02", "The optimizer shall encode assignments as an integer chromosome over vehicles and maximise F = w1·Overlap - w2·Detour - w3·EmptySeats - Penalties (w = 1.0, 0.5, 0.2; penalty 10,000) using two-point crossover Pc = 0.8, swap mutation Pm = 0.15, tournament k = 3, population 100, generations 50.", "AIDR-0001 §2.1-2.2; Genesis Q4.1-Q4.4"),
        ("FR06-03", "The worker shall run a provisional advisory GA at 20:00 PKT, lock the roster at the 22:00 skip deadline and execute the binding GA at 22:15 PKT.", "ADR-0005 §2.2; Genesis Q4.16"),
        ("FR06-04", "If the binding GA crashes, exceeds its 120-second watchdog or runs out of memory, the worker shall execute the deterministic greedy baseline matcher, log a SEV-2 incident and still notify every commuter before 22:30 PKT.", "ADR-0005 §2.3"),
    ]),
    ("FR07", "Rider No-Show and Cancellation Risk Prediction", [
        ("FR07-01", "The system shall predict P(no-show) from booking lead time, historical cancellation rate, past no-shows, day of week, time of day, rain forecast and subscription tenure using a calibrated binary classifier.", "Proposal Obj. 6; Genesis Q4.9"),
        ("FR07-02", "When P(no-show) >= 0.65 the system shall issue a high-priority interactive reminder 60 minutes before pickup.", "Genesis Q4.10"),
        ("FR07-03", "If the rider does not confirm within 15 minutes the system shall pre-alert the nearest standby backup driver.", "Genesis Q4.10"),
    ]),
    ("FR08", "Automated Driver Reassignment", [
        ("FR08-01", "The system shall detect a primary driver that has not initiated the route 45 minutes before pickup and alert them, escalating at 30 minutes.", "Proposal Obj. 7; Genesis Q3.9, Q4.11"),
        ("FR08-02", "On escalation the system shall query the top-3 ranked backup drivers from the hybrid scoring pool and transfer the subscription to the first acceptor.", "Genesis Q4.11"),
        ("FR08-03", "If no backup accepts by 20 minutes before pickup the system shall convert the trip to a surge single broadcast and notify the rider of the outcome.", "Genesis Q4.11"),
    ]),
    ("FR09", "Fare Negotiation and Wallet Settlement", [
        ("FR09-01", "The system shall display a transparent Market-Fair baseline derived from distance and vehicle fuel consumption before bidding opens.", "Proposal Obj. 8; Genesis Q3.5"),
        ("FR09-02", "The system shall run rider-offer / driver-counter bidding sessions and flag bids deviating more than 30 percent from the baseline for operations review.", "Genesis Q1.11, Q2.9"),
        ("FR09-03", "The system shall record agreed fares in a simulated escrow wallet and maintain a weekly cash-settlement ledger without live banking integration.", "Genesis Q3.6 (Revision D4)"),
    ]),
    ("FR10", "Real-Time Tracking and Probabilistic ETA", [
        ("FR10-01", "The driver app shall stream GPS telemetry every 3 seconds while moving (10 seconds stationary or on a heading change above 15 degrees) through an Android foreground service that survives OEM battery killers.", "ADR-0003 §2.2; Genesis Q2.4-Q2.5"),
        ("FR10-02", "The backend shall ingest pings into a Redis GEOADD cursor with a 30-second TTL and fan them out over WebSockets, persisting safety-relevant state to PostgreSQL first.", "ADR-0002 §2.3; Genesis Q5.5-Q5.6"),
        ("FR10-03", "The system shall advise departure times as Desired Arrival - (mu + 1.65·sigma) of historical travel time and expose a live share link viewable in a browser without the app.", "Proposal Obj. 3; Genesis Q4.12, Q3.17"),
    ]),
    ("FR11", "Real-Time Route Anomaly Detection", [
        ("FR11-01", "The system shall expand each scheduled route polyline into a 300-metre safety corridor buffered in a metric projection, never by buffering EPSG:4326 directly.", "AIDR-0003 §2.1; ADR-0002 §2.2"),
        ("FR11-02", "The system shall raise DEVIATION_ANOMALY when GPS remains outside the corridor for 60 seconds (20 consecutive pings) and UNSCHEDULED_STOP when velocity stays below 3 km/h for 300 seconds outside scheduled zones.", "Proposal Obj. 6; AIDR-0003 §2.1"),
        ("FR11-03", "Anomaly incidents shall be committed to PostgreSQL before any dispatcher or commuter fanout, and road-network snapping shall run only as deferred batch enrichment.", "AIDR-0003 §2.2-2.3; ADR-0002 §2.3"),
    ]),
    ("FR12", "Emergency SOS", [
        ("FR12-01", "The rider app shall provide a hold-3-seconds or slide-to-trigger SOS control with escalating haptics to prevent pocket misfires.", "Genesis Q2.11, Q6.13"),
        ("FR12-02", "On trigger the server-side vector shall persist the SOS event and broadcast it to the dispatcher console and emergency contacts with zero further rider action.", "ADR-0003 §2.3; Amendment A1"),
        ("FR12-03", "The client shall simultaneously launch the native OS SMS intent pre-filled with a live tracking link and offer a one-tap dial to police (15), followed by a 30-second I-am-safe countdown before escalation.", "ADR-0003 §2.3; Genesis Q3.14"),
    ]),
    ("FR13", "Dispatcher Console and Incident Triage", [
        ("FR13-01", "The web admin portal shall render live fleet telemetry on open-source vector tiles and maintain a persistent alert queue with states NEW, ACKNOWLEDGED, INVESTIGATING and RESOLVED.", "ADR-0004 §2.2-2.3; Genesis Q1.3, Q1.8"),
        ("FR13-02", "The portal shall authenticate dispatchers with HTTP-only SameSite=Strict JWT cookies and role claims (super_admin, dispatcher, safety_officer).", "Genesis Q1.7"),
        ("FR13-03", "The portal shall audit every reveal of commuter CNIC, photo or phone number and virtualise large tables to keep the console responsive.", "DDR-0001 §2.3; Genesis Q1.14, Q1.17"),
    ]),
    ("FR14", "Ratings, Notifications and Punctuality", [
        ("FR14-01", "The system shall collect two-way five-star ratings with behaviour tags and feed them into the hybrid scoring and rider punctuality score.", "Genesis Q3.13"),
        ("FR14-02", "The system shall send FCM high-priority notifications for the 20:00 confirmation, the 22:30 assignment notice and safety alerts.", "Genesis Q2.8; ADR-0005 §2.2"),
        ("FR14-03", "The system shall enforce a five-minute pickup grace period with a shared countdown and record a no-show at minute 5:01.", "Genesis Q3.12"),
    ]),
]

NFRS = [
    ("NFR-01", "Performance", "Anomaly evaluation per GPS ping shall complete in under 50 ms; hybrid scoring of 20 candidates in under 150 ms; the binding DEAP run in under 3.0 s; spatial range queries in under 10 ms via GiST R-trees.", "Genesis Q4.15; ADR-0002 §3; AIDR-0003 §3"),
    ("NFR-02", "Accuracy and calibration", "Risk classifiers shall report Brier score below 0.15 with reliability diagrams; anomaly detection shall reach at least 95 percent accuracy on simulated deviation scenarios; the GA shall reach at least 95 percent of the proven optimal route overlap (exact min-cost-flow bound) and exceed the greedy insertion baseline, with every pickup within the 1.5 km detour limit; the probabilistic ETA shall cut late arrivals by at least 20 percent.", "Proposal Success 6.1; AIDR-0001 §2.3; AIDR-0002 §2.2; AIDR-0003 §3"),
    ("NFR-03", "Reliability and safety integrity", "Every confirmed commuter shall hold a driver assignment before the 22:30 notification window even if the GA fails; SOS and anomaly events shall be persisted before fanout; offline mobile events shall queue locally and flush chronologically.", "ADR-0005 §2.3; ADR-0002 §2.3; Genesis Q2.7"),
    ("NFR-04", "Security and privacy", "TLS 1.3 at the reverse proxy; short-lived JWTs with Redis revocation; rate limits of 60 GPS pings/min, 10 bids/min and 3 OTPs per 10 min; append-only sensitive_access_log; women-only rides shall never expose CNIC, gender or phone numbers to co-riders or drivers.", "Genesis Q5.11-Q5.12, Q3.7, Q3.16; DDR-0001 §2.3"),
    ("NFR-05", "Usability and accessibility", "WCAG 2.2 AA contrast (4.5:1 text, 3.0:1 large); minimum 48x48 dp touch targets; six interactive states on every control; daily confirmation within a 2.0-second KLM budget; System Usability Score of at least 70 and at least 80 percent reduction in booking effort in beta measurement.", "FDR-0001 §2.3-2.4; Genesis Q6.7-Q6.9, Q6.18, Q3.20"),
    ("NFR-06", "Cost and resource discipline", "The deployment shall remain on free or zero-egress tiers: open-source map tiles instead of per-MAU billing, Redis never used as a system of record, and a single 4 vCPU / 8 GB VPS orchestrated by Docker Compose under 1.8 GB RAM in development.", "ADR-0004 §2.2; ADR-0002 §2.3; Genesis Q5.18, Q5.20"),
    ("NFR-07", "Maintainability and contracts", "OpenAPI-first codegen shall produce the Dart and TypeScript clients from the FastAPI specification; zero raw hex or arbitrary pixel values outside tokens.json; every migration reversible; structured JSON logs correlated by X-Correlation-ID across HTTP, WebSocket and jobs.", "ADR-0001 §2.1; FDR-0001 §2.2; DDR-0001 §2.2; Genesis Q5.15"),
    ("NFR-08", "Compatibility and portability", "Android 8.0 (API 26) and iOS 14.0 minimum, covering over 96 percent of active Pakistani smartphones; Android is the live-trial target while iOS background location remains best-effort pending Apple provisioning.", "Genesis Q2.17; ADR-0003 §3"),
]


def build(doc):
    heading(doc, 1, "Chapter 1. Introduction")

    heading(doc, 2, "1.1 Introduction")
    para(doc, "Urban ride-hailing platforms such as Uber, Careem, inDrive and Bykea have transformed "
              "city mobility by matching riders with nearby drivers on demand [1]-[4]. These services are "
              "optimised for single, ad-hoc trips with dynamic pricing. They are comparatively inefficient "
              "for commuters who travel the same route at the same time every day, such as university "
              "students and office workers, because each journey must be booked again from scratch. The "
              "repetition burdens riders with daily booking effort and leaves drivers with unpredictable "
              "demand and idle fuel.", align="justify")
    para(doc, "SmartRide is a subscription-based intelligent commute platform designed for exactly this "
              "recurring case. A commuter states the commute once - pickup point, destination, weekdays and "
              "times - and the platform schedules, prices, assigns and monitors every instance of that "
              "commute automatically. Drivers declare operating corridors and availability windows instead "
              "of wandering for fares. A hybrid rule-plus-machine-learning scoring mechanism ranks drivers, "
              "a calibrated classifier anticipates rider no-shows, and a multi-constraint genetic algorithm "
              "forms carpools under capacity, time-window, detour and gender-safety constraints.", align="justify")
    para(doc, "The scope of this project covers the mobile application for riders and drivers, the "
              "asynchronous backend and nightly optimisation worker, the spatial data layer, the safety "
              "monitoring pipeline and an operations dispatcher portal. Real-time traffic navigation, "
              "commercial payment processing and full ride-hailing marketplace infrastructure are outside "
              "the scope.", align="justify")

    heading(doc, 2, "1.2 Problem Statement")
    para(doc, "Existing ride-hailing systems are built around on-demand single trips. A daily commuter must "
              "repeat the booking interaction every day, and no mainstream platform offers monthly or weekly "
              "ride subscriptions with automatic driver assignment. Four concrete deficiencies follow.", align="justify")
    bullets(doc, [
        "Recurring scheduling is absent: riders re-book identical trips daily, and drivers cannot plan guaranteed recurring income.",
        "Commuter safety on fixed routes is unmonitored: no platform compares live vehicle position against the scheduled route to detect deviation or unscheduled stops, and none provides a persisted, zero-action emergency path.",
        "Reliability is one-sided: platforms measure driver reliability but carry no predictive model of rider no-show or cancellation, so drivers wait and burn fuel for riders who never appear.",
        "Carpooling is unoptimised: existing services do not solve the multi-constraint grouping problem with hard constraints such as vehicle capacity, tight time windows, maximum detour and gender-safety preference.",
    ])
    para(doc, "The consequence for a university campus such as COMSATS Lahore is congested gates, duplicated "
              "single-occupancy cars along identical suburban corridors, and commuters - particularly female "
              "commuters - without dependable, auditable safety guarantees on their daily route.", align="justify")

    heading(doc, 2, "1.3 Proposed Solution")
    para(doc, "SmartRide replaces daily booking with a recurring subscription contract. Each evening the "
              "platform confirms tomorrow's roster in two phases: a provisional genetic-algorithm run at "
              "20:00 PKT that commuters can inspect, a skip deadline at 22:00, and a binding optimisation at "
              "22:15 whose results are pushed before 22:30. Driver suitability is scored by a hybrid "
              "mechanism that starts fully rule-based and transfers authority to a calibrated classifier as "
              "trips accumulate. Rider no-show risk triggers proactive reminders and standby backup "
              "pre-alerting; driver inactivity triggers automated reassignment through a three-tier "
              "escalation. During the trip, a deterministic 300-metre spatial corridor watches every GPS "
              "ping, and a dual-vector SOS path guarantees that a distress signal survives even a "
              "confiscated or offline phone. Fares are settled through transparent Market-Fair bargaining "
              "against a simulated wallet and weekly cash ledger.", align="justify")
    para(doc, "Technically the solution is a contract-first modular monolith in Python 3.12 and FastAPI, a "
              "dedicated APScheduler worker container, PostgreSQL 16 with PostGIS for spatial truth, a "
              "strictly scoped Redis cache, a single Flutter codebase for riders and drivers, and a Vite and "
              "React dispatcher portal on open-source MapLibre tiles. Chapter 3 details this architecture "
              "and the ratified decision records behind it.", align="justify")

    heading(doc, 2, "1.4 Main Objectives")
    para(doc, "The main objective of SmartRide is to develop a smart, subscription-based mobile platform "
              "that automates the daily commute. The specific objectives are:")
    bullets(doc, [
        "To develop a recurring ride subscription system that removes manual daily booking by letting riders plan weekly or monthly commutes.",
        "To score drivers with a baseline rule-based mechanism during cold start and blend it with a supervised machine-learning model trained on logged matching results, improving long-term assignment accuracy.",
        "To implement a probabilistic ETA and buffer prediction model over historical route traffic so that time-sensitive commuters receive departure advice that protects punctuality.",
        "To model carpool grouping as a multi-constraint optimisation solved by a genetic algorithm that minimises cumulative detour while accounting for cost savings and driver safety ratings, under hard constraints of vehicle capacity, time-window overlap, maximum detour and gender-safety preference.",
        "To improve safety and comfort through a gender-specific security constraint that lets female drivers see and accept only female commuters' requests where a women-only commute is requested.",
        "To develop a rider no-show and cancellation risk prediction model using booking lead time, cancellation history and weather, triggering backup matching and reminders proactively.",
        "To create a real-time anomaly detection system that identifies major route deviations and unscheduled stops by comparing live GPS against the predetermined recurring route, with deviation requiring at least 60 seconds outside a 300-metre corridor and stops requiring speed below 3 km/h for at least 300 seconds, persisting incidents before alerting dispatchers and emergency contacts, with an Android SMS intent fallback carrying a live tracking URL.",
        "To implement automated driver reassignment that transfers a subscription to the next highest-ranked driver when a no-show or inactivity is anticipated.",
        "To offer a fare negotiation interface backed by a Market-Fair recommendation derived from fuel and distance indices.",
    ], numbered=True)

    heading(doc, 2, "1.5 Assumptions & Constraints")
    heading(doc, 3, "1.5.1 Assumptions")
    bullets(doc, [
        "The primary live-trial population is Android commuters and drivers in Lahore; iOS support is best-effort (ADR-0003).",
        "Beta telemetry will be scarce at launch, so synthetic trajectory generators over real Lahore corridors bootstrap model training (Genesis Q4.8; AIDR-0002 §3).",
        "Commuters confirm or skip tomorrow's ride through a single evening interaction; silence at the 22:00 deadline is treated as confirmation, backstopped by the no-show classifier (Genesis Q3.4).",
        "GPS jitter of plus or minus 10 to 15 metres is typical, which the 300-metre corridor tolerates with a 20x signal-to-noise margin (AIDR-0003 §2.1).",
        "The evaluation environment is the university campus and its suburban feeder corridors (Wapda Town, Johar Town, DHA, Gulberg to COMSATS Lahore).",
    ])
    heading(doc, 3, "1.5.2 Constraints")
    bullets(doc, [
        "Zero-cost mandate: the stack must remain on free or zero-egress tiers for a permanent university deployment; per-MAU map billing and live banking integration are excluded (ADR-0004; Genesis Q3.6).",
        "Two-person engineering team: architecture favours a modular monolith and a broker-free worker over microservices and Celery clusters (ADR-0001; ADR-0005).",
        "Academic calendar: implementation runs August 2026 to May 2027 with the dispatcher portal phased to March 2027 to protect the mobile and matching critical path (ADR-0004 §2.4).",
        "Device reality: aggressive OEM battery management on budget Android hardware can kill background GPS, requiring a foreground service and an in-app battery-exemption gate (ADR-0003 §2.2).",
        "Project governance: each implementation task is capped at five files and 300 net lines, and all product code follows the ratified decision records (roadmap_wbs.md).",
        "Compliance: report similarity must remain under the 20 percent HEC limit; sensitive commuter data access is append-only audited (proposal certificate; DDR-0001 §2.3).",
    ])

    heading(doc, 1, "Chapter 2. Requirement Analysis")

    heading(doc, 2, "2.1 Literature Review")
    para(doc, "GPS-enabled ride-hailing services connect riders and drivers through mobile applications. "
              "Uber and Careem let a rider request a ride, receive a fare estimate and match automatically "
              "with nearby drivers [1], [2]. inDrive introduced a negotiation model in which the rider "
              "proposes a price and drivers accept or counter [3], and regional operators such as Bykea "
              "provide inexpensive motorcycle-based on-demand transport [4]. All of these platforms are "
              "organised around the instant single trip; none offers recurring ride scheduling or organised "
              "commuting.", align="justify")
    para(doc, "Academic work on shared mobility has addressed matching and pooling efficiency. Masoud and "
              "Jayakrishnan formulated a real-time peer-to-peer ride-matching algorithm for flexible "
              "ridesharing systems [5], and Alonso-Mora et al. demonstrated high-capacity on-demand "
              "ride-sharing through dynamic trip-vehicle assignment [6]. Santi et al. quantified the "
              "shareability of urban taxi trips, showing large potential reductions in travel distance [7]. "
              "These contributions improve single-trip pooling but do not support recurring subscriptions, "
              "automated driver reassignment or organised daily carpooling under hard safety constraints.", align="justify")
    para(doc, "The optimisation and estimation techniques SmartRide builds upon are likewise established: "
              "genetic algorithms are a standard heuristic for capacitated vehicle-routing problems [8]; "
              "Platt scaling and isotonic regression convert classifier scores into calibrated probabilities "
              "[9], [10]; and deterministic spatial geometry engines provide explainable, low-latency "
              "trajectory analysis without third-party dependence [11], [12]. SmartRide's contribution is "
              "the integration of recurring subscription semantics, calibrated hybrid scoring, no-show "
              "mitigation, constrained genetic carpooling and a persisted safety pipeline into one platform.", align="justify")
    table(doc, "Table 2.1.1 Feature comparison of SmartRide against existing platforms and literature",
          ["Feature", "SmartRide (Proposed)", "Uber", "Careem", "inDrive", "Bykea", "Ride-Sharing Lit."],
          [
              ["Instant / on-demand booking", "Yes", "Yes", "Yes", "Yes", "Yes", "Yes"],
              ["Recurring scheduling", "Yes", "No", "No", "No", "No", "No"],
              ["Automated driver reassignment", "Yes", "No", "No", "No", "No", "No"],
              ["Fare negotiation interface", "Yes", "No", "No", "Yes", "No", "No"],
              ["Organised carpooling / route clustering", "Yes", "No", "No", "No", "No", "Yes"],
              ["Real-time route anomaly detection", "Yes", "No", "No", "No", "No", "No"],
              ["Gender-specific security constraint", "Yes", "No", "No", "No", "No", "No"],
              ["Hybrid ML driver scoring", "Yes", "No", "No", "No", "No", "No"],
              ["Predictive cancellation risk mitigation", "Yes", "No", "No", "No", "No", "No"],
              ["Constraint-based genetic carpool optimization", "Yes", "No", "No", "No", "No", "No"],
          ], size=9)

    heading(doc, 2, "2.2 Stakeholders List")
    table(doc, "Table 2.2.1 Project stakeholders and their primary concerns",
          ["Stakeholder", "Role in the system", "Primary concerns"],
          [
              ["Rider / Commuter", "Creates subscriptions, confirms daily rides, negotiates fares, tracks trips, raises SOS", "Punctuality, cost fairness, safety, minimal daily effort"],
              ["Driver / Captain", "Peer commuters and professional captains offering seats along their own route", "Guaranteed recurring income, minimal detour, verified co-riders"],
              ["Dispatcher / Safety officer", "Triages anomalies and SOS alerts, verifies driver documents", "Complete alert history, auditable access, fast triage"],
              ["University transport administration", "Oversees campus corridor operations and driver accreditation", "Verification evidence, congestion reduction, reporting"],
              ["Parent / Guardian", "Consumes the live share link for a commuter's trip", "Visibility of live location and ETA without installing the app"],
              ["Nightly worker (system actor)", "Executes provisional and binding optimisation, batch scoring, backups", "Guaranteed assignment, fallback on failure, auditability"],
              ["Project supervisor and examination committee", "Evaluates academic validity of algorithms and calibration", "Falsifiable metrics, baseline comparison, reproducible evidence"],
          ], size=9)

    heading(doc, 2, "2.3 Requirement Elicitation")
    para(doc, "Functional requirements were elicited from the proposal objectives and refined against the "
              "ratified decision records. Identifiers use the form FR<group>-<item> and are carried "
              "unchanged through the traceability matrix, use cases, diagrams and test cases.", align="justify")
    heading(doc, 3, "2.3.1 Functional Requirements")
    for idx, (gid, gname, rows) in enumerate(FR_GROUPS, start=1):
        heading(doc, 4, f"{gid} - {gname}")
        table(doc, f"Table 2.3.{idx} {gid} {gname} functional requirements",
              ["ID", "Requirement", "Source", "Status"],
              [[r[0], r[1], r[2], "Planned"] for r in rows],
              widths=[0.7, 3.5, 1.5, 0.6], size=9)

    heading(doc, 3, "2.3.2 Non-functional Requirements")
    table(doc, "Table 2.3.15 Non-functional requirements",
          ["ID", "Category", "Requirement and measurable target", "Source"],
          [[n[0], n[1], n[2], n[3]] for n in NFRS],
          widths=[0.6, 1.1, 3.4, 1.2], size=9)

    heading(doc, 3, "2.3.3 Requirements Traceability Matrix")
    para(doc, "Every functional requirement traces to exactly one use case, one activity diagram, one "
              "sequence diagram and one test case. Use case UCnn, activity diagram Figure 3.2.nn+1, "
              "sequence diagram Figure 3.3.nn and test case TC-nn correspond to requirement group FRnn.", align="justify")
    rows = []
    for gid, gname, items in FR_GROUPS:
        n = int(gid[2:])
        for r in items:
            rows.append([r[0], r[1].split(" shall ")[-1][:90] + ("..." if len(r[1].split(" shall ")[-1]) > 90 else ""),
                         f"UC{n:02d}", f"Fig 3.2.{n + 1}", f"Fig 3.3.{n}", f"TC-{n:02d}", "Planned"])
    table(doc, "Table 2.3.16 Requirements traceability matrix",
          ["FR ID", "Requirement (abridged)", "Use case", "Activity", "Sequence", "Test case", "Status"],
          rows, widths=[0.65, 2.6, 0.6, 0.75, 0.7, 0.65, 0.6], size=8)

    heading(doc, 2, "2.4 Use Case Descriptions")
    ucs = _use_cases()
    for i, uc in enumerate(ucs, start=1):
        heading(doc, 3, f"2.4.{i} {uc['name']}")
        table(doc, f"Table 2.4.{i} Use case {uc['id']} {uc['name']}",
              ["Field", "Description"],
              [["Use Case ID", uc["id"]],
               ["Name", uc["name"]],
               ["Actors", uc["actors"]],
               ["Summary", uc["summary"]],
               ["Precondition", uc["pre"]],
               ["Postcondition", uc["post"]],
               ["Main Flow", uc["main"]],
               ["Alternative Path", uc["alt"]],
               ["Exceptions", uc["exc"]]],
              widths=[1.1, 5.2], size=9)


def _use_cases():
    return [
        dict(id="UC01", name="Register and Verify Account",
             actors="Rider, Driver",
             summary="A new user registers with a phone number, verifies an SMS OTP and receives a SmartRide JWT pair.",
             pre="User has a valid phone number and the app is installed.",
             post="A user record exists in PostgreSQL and an authenticated session is established.",
             main="1. User enters phone number. 2. Firebase sends SMS OTP. 3. User submits OTP. 4. App posts the Firebase ID token to /api/v1/auth/exchange-firebase-token. 5. Backend verifies the token, upserts the user and issues access and refresh JWTs. 6. Tokens are stored in secure storage.",
             alt="Existing user: profile is loaded instead of created at step 5.",
             exc="Invalid or expired OTP returns the user to step 1; OTP requests are rate limited to 3 per 10 minutes."),
        dict(id="UC02", name="Onboard Driver and Verify Documents",
             actors="Driver, Dispatcher",
             summary="A driver submits identity and vehicle documents which a dispatcher approves or rejects with audited access.",
             pre="Driver account is authenticated.",
             post="verification_status is APPROVED or REJECTED and every reveal is audit-logged.",
             main="1. Driver captures CNIC, licence and vehicle documents with the guided scanner. 2. App compresses below 500 KB and uploads via pre-signed URL to private storage. 3. Backend creates a PENDING verification case. 4. Dispatcher reviews fields beside high-resolution scans. 5. Dispatcher approves or applies a canned rejection. 6. Backend updates status, writes sensitive_access_log and notifies the driver.",
             alt="Rejection returns the driver to step 1 with the stated reason.",
             exc="Oversized or illegible capture is rejected client-side before upload."),
        dict(id="UC03", name="Create Recurring Subscription",
             actors="Rider",
             summary="A rider defines a recurring commute with geometry, weekday mask and times, optionally women-only or exam-mode.",
             pre="Rider account is authenticated.",
             post="A subscription row with pickup and dropoff geometries is ACTIVE and spatially indexed.",
             main="1. Rider picks pickup and dropoff on the map. 2. App suggests a Smart Corner pickup within 200 m. 3. Rider selects weekdays and morning/evening times. 4. Rider optionally enables women-only or exam mode. 5. Backend validates, builds days_mask and persists geometries. 6. PostGIS GiST indexes the geometries.",
             alt="Exam mode applies a temporary time window for a bounded period.",
             exc="Geometries outside the served Lahore corridors are rejected with an explanatory message."),
        dict(id="UC04", name="Configure Driver Availability and Zones",
             actors="Driver",
             summary="A driver declares an operating corridor, departure window and detour tolerance.",
             pre="Driver is verified.",
             post="Driver enters the nightly optimisation candidate pool.",
             main="1. Driver sets home neighbourhood and destination. 2. Driver sets departure window and maximum detour tolerance. 3. Driver toggles online availability. 4. Backend persists the zone corridor and window.",
             alt="Driver may pause availability without losing zone configuration.",
             exc="A detour tolerance above the system maximum is clamped with notice."),
        dict(id="UC05", name="Confirm or Skip Daily Ride",
             actors="Rider, Nightly worker",
             summary="Each evening the rider confirms or skips tomorrow's ride; silence confirms.",
             pre="An active subscription exists and the 20:00 push has been delivered.",
             post="The ride instance is CONFIRMED or the subscription is extended/credited.",
             main="1. Worker sends the 20:00 confirmation push. 2. Rider taps Confirm or takes no action. 3. Backend locks the ride instance at 22:00. 4. Rider enters the 22:15 binding roster.",
             alt="Rider taps Skip before 22:00: subscription extends by one day or wallet receives prorated credit.",
             exc="Push delivery failure is covered by FCM high-priority data messages and a next-morning in-app banner."),
        dict(id="UC06", name="Generate Nightly Carpool Assignments",
             actors="Nightly worker",
             summary="The worker runs provisional and binding genetic-algorithm optimisation with a guaranteed fallback.",
             pre="Roster locked at 22:00.",
             post="carpool_assignments committed and commuters notified before 22:30.",
             main="1. 20:00 provisional run publishes advisory matches. 2. 22:00 lock. 3. 22:15 binding run starts under a 120-second watchdog. 4. Hard filters prune infeasible candidates. 5. DEAP evolves the population. 6. Roster commits with SEV-0. 7. FCM notices dispatch.",
             alt="GA failure, timeout or OOM triggers greedy_baseline_matcher with a SEV-2 incident and dispatcher alert; commuters are still notified before 22:30.",
             exc="Database lock contention is resolved by advisory locks in the APScheduler job store."),
        dict(id="UC07", name="Predict No-Show and Mitigate",
             actors="Nightly worker, Rider",
             summary="A calibrated classifier flags high-risk riders and triggers reminders and standby pre-alerts.",
             pre="Confirmed roster and trained calibrated model available.",
             post="High-risk riders are reminded and, if unconfirmed, covered by a standby backup.",
             main="1. Worker scores each confirmed rider. 2. For P >= 0.65 a high-priority reminder is sent 60 minutes before pickup. 3. Rider confirmation closes the case.",
             alt="No confirmation within 15 minutes pre-alerts the nearest standby driver.",
             exc="Model unavailability falls back to the rule-based risk heuristic."),
        dict(id="UC08", name="Reassign Driver Automatically",
             actors="Backend monitor, Backup driver, Rider",
             summary="Driver inactivity before pickup escalates through a three-tier reassignment state machine.",
             pre="A confirmed ride instance with an assigned primary driver.",
             post="A backup driver holds the subscription or a surge broadcast is issued; rider is informed.",
             main="1. Monitor detects no route initiation 45 minutes before pickup and alerts the primary. 2. At 30 minutes the top-3 ranked backups are queried. 3. First acceptor receives the transfer. 4. Rider is notified of the new captain and ETA.",
             alt="Primary resumes the route before escalation ends: assignment retained.",
             exc="No backup acceptance by 20 minutes converts the trip to a surge single broadcast."),
        dict(id="UC09", name="Negotiate Fare and Settle Wallet",
             actors="Rider, Driver",
             summary="Rider and driver bargain against a Market-Fair baseline; agreement settles to a simulated wallet.",
             pre="A ride instance exists for the service date.",
             post="fare_agreed recorded and a ledger entry written.",
             main="1. Rider views the fuel-index baseline and fair range. 2. Rider submits an offer via slider or chips. 3. Driver accepts or counters. 4. Agreement is recorded on the ride instance. 5. Escrow entry and weekly settlement ledger update.",
             alt="Either party may let the baseline stand as the agreed fare.",
             exc="Bids deviating over 30 percent from baseline are flagged for operations review."),
        dict(id="UC10", name="Track Ride in Real Time",
             actors="Driver, Rider, Parent/Guardian",
             summary="Live GPS telemetry drives rider tracking, probabilistic ETA and a browser-based share link.",
             pre="Trip in progress and driver foreground service active.",
             post="Telemetry logged with distinct event and ingestion timestamps; parties see live position.",
             main="1. Driver app streams GPS every 3 s moving, 10 s stationary. 2. Backend writes the Redis GEOADD cursor and fans out over WebSocket. 3. Rider sees live map and mu + 1.65 sigma ETA. 4. Guardian opens the live share link in a browser.",
             alt="Network dropout: events queue in local encrypted storage and flush chronologically on reconnect.",
             exc="Socket disconnect triggers exponential-backoff reconnect with 15 s heartbeat."),
        dict(id="UC11", name="Detect Route Anomaly",
             actors="Backend monitor, Dispatcher",
             summary="Each ping is tested against the 300 m corridor; deviations and stops become persisted incidents.",
             pre="Active trip with a precomputed corridor polygon.",
             post="trip_anomalies row committed before any fanout; alert queued NEW.",
             main="1. Ping evaluated in memory against the corridor. 2. Outside for 60 s raises DEVIATION_ANOMALY; under 3 km/h for 300 s raises UNSCHEDULED_STOP. 3. Incident commits to PostgreSQL. 4. Dispatcher console queues the alert with banner and audio beacon.",
             alt="Benign return inside the corridor before the threshold expires: no incident.",
             exc="Google Roads API outage has no effect: snapping is deferred batch enrichment only."),
        dict(id="UC12", name="Trigger Emergency SOS",
             actors="Rider, Dispatcher, Emergency contacts",
             summary="A dual-vector SOS persists server-side and falls back to native SMS without rider data connectivity.",
             pre="Active trip or authenticated session.",
             post="SOS incident persisted and broadcast; contacts and dispatcher alerted.",
             main="1. Rider holds or slides the SOS control. 2. Vector 1 persists the event and broadcasts to console and contacts. 3. Vector 2 launches the OS SMS intent with a live tracking link and a one-tap dial to 15. 4. A 30-second I-am-safe countdown runs.",
             alt="Rider taps I-am-safe: alert downgraded and logged as benign.",
             exc="No network: vector 2 still dispatches via the rider's SIM; server vector retries on reconnect."),
        dict(id="UC13", name="Triage Incidents on Dispatcher Console",
             actors="Dispatcher",
             summary="Alerts move through NEW, ACKNOWLEDGED, INVESTIGATING and RESOLVED with audited sensitive reveals.",
             pre="Dispatcher authenticated with an RBAC role.",
             post="Incident resolved with a note; commuter notified; reveals audit-logged.",
             main="1. Alert enters queue as NEW. 2. Dispatcher acknowledges. 3. Dispatcher investigates, revealing CNIC, photo or phone as needed; each reveal appends to sensitive_access_log. 4. Dispatcher resolves with a note. 5. Backend persists state and notifies the commuter.",
             alt="Alert may be reassigned between on-duty dispatchers while ACKNOWLEDGED.",
             exc="Session expiry returns the dispatcher to login without losing queue position."),
        dict(id="UC14", name="Rate Ride and Update Scores",
             actors="Rider, Driver",
             summary="Two-way ratings with tags refresh heuristic scores, punctuality and matching priority.",
             pre="Trip completed.",
             post="Ratings stored; RuleScore and punctuality_score refreshed nightly.",
             main="1. Both parties submit five-star ratings with tags. 2. Ratings attach to the ride instance. 3. Scoring service recomputes RuleScore components. 4. Nightly recalibration updates the alpha-decay blend. 5. Punctuality and priority update.",
             alt="A party may skip rating; the trip still closes.",
             exc="Duplicate rating attempts are rejected by the unique ride-rater constraint."),
    ]
