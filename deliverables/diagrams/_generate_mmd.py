"""Writes all Mermaid diagram source files for the SmartRide final documentation."""
import os

OUT = os.path.dirname(os.path.abspath(__file__))

D = {}

# ---------------- Chapter 3.1 Use Case Diagram ----------------
D["fig_3_1_1_usecase"] = """flowchart LR
    subgraph SYS["SmartRide System"]
        UC01("UC01 Register and Verify Account")
        UC02("UC02 Onboard Driver and Verify Documents")
        UC03("UC03 Create Recurring Subscription")
        UC04("UC04 Configure Driver Availability and Zones")
        UC05("UC05 Confirm or Skip Daily Ride")
        UC06("UC06 Generate Nightly Carpool Assignments")
        UC07("UC07 Predict No-Show and Mitigate")
        UC08("UC08 Reassign Driver Automatically")
        UC09("UC09 Negotiate Fare and Settle Wallet")
        UC10("UC10 Track Ride in Real Time")
        UC11("UC11 Detect Route Anomaly")
        UC12("UC12 Trigger Emergency SOS")
        UC13("UC13 Triage Incidents on Dispatcher Console")
        UC14("UC14 Rate Ride and Update Scores")
    end
    Rider(["Rider / Commuter"])
    Driver(["Driver / Captain"])
    Dispatcher(["Dispatcher / Admin"])
    Guardian(["Parent / Guardian"])
    Scheduler(["Nightly Worker Scheduler"])
    Rider --> UC01
    Rider --> UC03
    Rider --> UC05
    Rider --> UC09
    Rider --> UC10
    Rider --> UC12
    Rider --> UC14
    Driver --> UC01
    Driver --> UC02
    Driver --> UC04
    Driver --> UC09
    Driver --> UC10
    Driver --> UC14
    Dispatcher --> UC02
    Dispatcher --> UC13
    Guardian --> UC10
    Scheduler --> UC06
    Scheduler --> UC07
    UC05 -. includes .-> UC08
    UC10 -. includes .-> UC11
    UC11 -. extends .-> UC12
    UC09 -. includes .-> UC16Note[" "]
"""

# ---------------- Chapter 3.2 Activity Diagrams ----------------
D["fig_3_2_1_activity_overall"] = """flowchart TD
    Start([Start]) --> Reg["Register with phone OTP and verify account"]
    Reg --> Role{"Role?"}
    Role -- Rider --> Sub["Create recurring subscription: pickup, dropoff, weekdays, times"]
    Role -- Driver --> Onb["Upload CNIC, license, vehicle documents"]
    Onb --> Verify["Dispatcher verifies documents"]
    Verify --> Zones["Configure operating zone, departure window, detour tolerance"]
    Sub --> Daily["20:00 PKT: evening confirmation push notification"]
    Zones --> Daily
    Daily --> Skip{"Rider skips tomorrow before 22:00?"}
    Skip -- Yes --> Credit["Extend subscription or credit wallet"] --> Daily
    Skip -- No / silence --> Prov["22:15: binding DEAP GA carpool optimization"]
    Prov --> Assign["Assignments committed, FCM notifications sent before 22:30"]
    Assign --> Trip["Trip day: driver starts route, 3 s GPS telemetry begins"]
    Trip --> Monitor["Corridor engine monitors deviation and unplanned stops"]
    Monitor --> Anom{"Anomaly or SOS?"}
    Anom -- No --> Complete["Trip completes, fare settled, two-way rating"]
    Anom -- Yes --> Alert["Persist incident, alert dispatcher, notify contacts"]
    Alert --> Triage["Dispatcher triages alert queue to RESOLVED"]
    Triage --> Complete
    Complete --> Daily
"""

D["fig_3_2_2_activity_uc01"] = """flowchart TD
    S([Start]) --> A["Open app, enter phone number"]
    A --> B["Firebase sends SMS OTP"]
    B --> C{"OTP valid?"}
    C -- No --> A
    C -- Yes --> D["App sends Firebase ID token to POST /api/v1/auth/exchange-firebase-token"]
    D --> E["Backend verifies token via Firebase Admin SDK"]
    E --> F{"User record exists in PostgreSQL?"}
    F -- No --> G["Create user record, select role Rider or Driver"]
    F -- Yes --> H["Load existing profile"]
    G --> I["Backend issues JWT access token 15 min and refresh token 30 days"]
    H --> I
    I --> J["Tokens stored in flutter_secure_storage"]
    J --> E1([End: authenticated session])
"""

D["fig_3_2_3_activity_uc02"] = """flowchart TD
    S([Start]) --> A["Driver opens onboarding, guided camera captures CNIC, license, vehicle documents"]
    A --> B["Images compressed under 500 KB and uploaded to Cloudflare R2 via pre-signed URL"]
    B --> C["Driver profile status set to PENDING_REVIEW"]
    C --> D["Dispatcher opens side-by-side review interface"]
    D --> E{"Documents valid?"}
    E -- Reject --> F["Select canned rejection reason, driver notified to resubmit"] --> A
    E -- Approve --> G["Profile marked VERIFIED, access logged in sensitive_access_log"]
    G --> H["Driver eligible for matching pool"]
    H --> E1([End])
"""

D["fig_3_2_4_activity_uc03"] = """flowchart TD
    S([Start]) --> A["Rider selects pickup and dropoff on map"]
    A --> B["App suggests Smart Corner pickup within 200 m walking radius"]
    B --> C["Rider selects recurring weekdays, morning and evening times"]
    C --> D{"Women-only commute requested?"}
    D -- Yes --> E["Subscription flagged gender_filter at database level"]
    D -- No --> F["Standard subscription"]
    E --> G{"Exam mode active?"}
    F --> G
    G -- Yes --> H["Temporary pickup time window applied for selected period"]
    G -- No --> I["Subscription saved with days_mask and geometry columns"]
    H --> I
    I --> J["GiST spatial indexes index pickup_geom and dropoff_geom"]
    J --> E1([End: subscription ACTIVE])
"""

D["fig_3_2_5_activity_uc04"] = """flowchart TD
    S([Start]) --> A["Driver defines home origin and campus or office destination"]
    A --> B["Driver sets departure window and max detour tolerance 15 min or 3 km"]
    B --> C["Driver sets vehicle seat capacity"]
    C --> D["Primary route polyline generated and stored in carpool_routes"]
    D --> E["Polyline indexed with GiST R-tree"]
    E --> F["Driver visible in candidate pool for matching"]
    F --> E1([End])
"""

D["fig_3_2_6_activity_uc05"] = """flowchart TD
    S([Start: 20:00 PKT]) --> A["Worker sends evening confirmation push to all subscribed riders"]
    A --> B{"Rider action before 22:00?"}
    B -- "Skip Tomorrow" --> C["Ride instance marked SKIPPED, subscription extended or credited"]
    B -- "Confirm (1 tap)" --> D["Ride instance marked CONFIRMED"]
    B -- "Silence" --> E["Silence treated as CONFIRMED, flagged to no-show classifier"]
    C --> F["22:00 lock trigger freezes ride instance status"]
    D --> F
    E --> F
    F --> G["Confirmed roster passed to 22:15 binding GA run"]
    G --> E1([End])
"""

D["fig_3_2_7_activity_uc06"] = """flowchart TD
    S([Start: 22:15 PKT]) --> A["Load confirmed riders and active drivers"]
    A --> B["Hard feasibility filters: gender safety, 1.5 km detour limit, seat capacity"]
    B --> C["Partition women-only requests into isolated pool with female drivers"]
    C --> D["DEAP GA: population 100, 50 generations, two-point crossover 0.8, swap mutation 0.15"]
    D --> E{"GA finished within 120 s watchdog?"}
    E -- Yes --> F["Commit optimized roster to carpool_assignments, log SEV-0 in job_runs"]
    E -- No --> G["Run greedy_baseline_matcher with ST_DWithin spatial pairing"]
    G --> H["Commit baseline roster, log SEV-2, raise ALGORITHM_FALLBACK dispatcher alert"]
    F --> I["FCM push assignments to riders and drivers before 22:30"]
    H --> I
    I --> E1([End: zero riders unassigned])
"""

D["fig_3_2_8_activity_uc07"] = """flowchart TD
    S([Start: nightly batch]) --> A["Load features: lead time, cancellation rate, no-show count, day, weather forecast, tenure"]
    A --> B["Calibrated classifier outputs P(No-Show)"]
    B --> C{"P(No-Show) >= 0.65?"}
    C -- No --> D["No action, score written to cache"]
    C -- Yes --> E["High-priority interactive push 60 min before pickup"]
    E --> F{"Rider confirms within 15 min?"}
    F -- Yes --> D
    F -- No --> G["Pre-alert nearest standby driver in backup pool"]
    D --> E1([End])
    G --> E1
"""

D["fig_3_2_9_activity_uc08"] = """flowchart TD
    S([Start: trip day]) --> A{"Primary driver confirmed route 45 min before pickup?"}
    A -- Yes --> E1([End: no reassignment])
    A -- No --> B["Alert primary driver"]
    B --> C{"Active at 30 min before pickup?"}
    C -- Yes --> E1
    C -- No --> D["Query top-3 backup drivers from hybrid scoring pool"]
    D --> E{"Any backup accepts by 20 min before pickup?"}
    E -- Yes --> F["First accepting backup takes subscription, rider notified"]
    E -- No --> G["Convert to surge single broadcast"]
    F --> E2([End: reassigned])
    G --> E2
"""

D["fig_3_2_10_activity_uc09"] = """flowchart TD
    S([Start]) --> A["App shows Market-Fair baseline: fuel estimate and fair range"]
    A --> B["Rider sets offer with slider or +50 / +100 / +150 PKR chips"]
    B --> C["Offer sent over WebSocket to driver"]
    C --> D{"Driver response?"}
    D -- Accept --> E["fare_agreed stored on ride instance"]
    D -- Counter --> F["Counter-offer shown to rider"] --> B
    D -- Reject --> G["Ride returns to pool"]
    E --> H["Simulated wallet escrow updated, weekly cash-settlement ledger entry"]
    H --> I{"Bid deviates > 30 percent from baseline?"}
    I -- Yes --> J["Flagged for dispatcher audit review"]
    I -- No --> K([End])
    J --> K
    G --> K
"""

D["fig_3_2_11_activity_uc10"] = """flowchart TD
    S([Start: trip active]) --> A["Driver app foreground service streams GPS every 3 s while moving"]
    A --> B["Pings ingested via WebSocket to Redis GEOADD cursor with 30 s TTL"]
    B --> C["Rider live map renders vehicle position and polyline at 60 fps"]
    C --> D["Probabilistic ETA updated: target departure = desired arrival minus mu + 1.65 sigma"]
    D --> E{"Guardian share link active?"}
    E -- Yes --> F["Live web tracking link serves read-only map to browser"]
    E -- No --> G{"Trip completed?"}
    F --> G
    G -- No --> A
    G -- Yes --> H["Telemetry batch flushed to PostgreSQL telemetry_logs"]
    H --> E1([End])
"""

D["fig_3_2_12_activity_uc11"] = """flowchart TD
    S([Start: GPS ping arrives]) --> A["Evaluate raw point against 300 m Shapely corridor in memory"]
    A --> B{"Outside corridor?"}
    B -- No --> C{"Speed < 3 km/h for >= 300 s outside pickup zones?"}
    C -- No --> E1([End: normal])
    C -- Yes --> D["Flag UNSCHEDULED_STOP_ANOMALY"]
    B -- Yes --> E{"Outside continuously for >= 60 s, 20 pings?"}
    E -- No --> E1
    E -- Yes --> F["Flag DEVIATION_ANOMALY"]
    D --> G["Persist incident to trip_anomalies in PostgreSQL first"]
    F --> G
    G --> H["Fan out WebSocket alert to dispatcher and push to rider"]
    H --> I["Rider prompt: Are you safe? 30 s countdown"]
    I --> J{"Rider taps I am Safe?"}
    J -- Yes --> K["Incident auto-resolved as benign"]
    J -- No --> L["Escalate to safety dispatcher queue"]
    K --> E2([End])
    L --> E2
"""

D["fig_3_2_13_activity_uc12"] = """flowchart TD
    S([Start]) --> A["Rider holds SOS button 3 s with haptic pulses"]
    A --> B["Vector 1: HTTPS POST SOS event to backend"]
    B --> C["Persist SOS to PostgreSQL before any broadcast"]
    C --> D["Broadcast to dispatcher console with audio beacon and map auto-focus"]
    D --> E["Automated FCM and SMS to emergency contacts with live tracking URL"]
    B --> F["Vector 2: native SMS intent pre-filled with tracking link via rider SIM"]
    F --> G["1-tap dial prompt to Police 15"]
    E --> H["Alert enters queue state NEW"]
    G --> H
    H --> E1([End: dispatcher triage per UC13])
"""

D["fig_3_2_14_activity_uc13"] = """flowchart TD
    S([Start]) --> A["Dispatcher console receives alert in persistent queue"]
    A --> B["Red banner, audio beacon, map centers on vehicle"]
    B --> C["Dispatcher acknowledges: NEW to ACKNOWLEDGED"]
    C --> D{"Need sensitive data?"}
    D -- Yes --> E["Reveal CNIC or phone: logged to sensitive_access_log with reason"]
    D -- No --> F["Investigate live telemetry and trip context"]
    E --> F
    F --> G["State to INVESTIGATING, contact driver or rider or guardians"]
    G --> H{"Incident resolved?"}
    H -- No --> F
    H -- Yes --> I["State to RESOLVED with resolution notes"]
    I --> E1([End])
"""

D["fig_3_2_15_activity_uc14"] = """flowchart TD
    S([Start: trip completed]) --> A["Rider rates driver: 5 stars plus tags such as Always on time"]
    A --> B["Driver rates rider punctuality"]
    B --> C["Ratings stored and linked to ride instance"]
    C --> D["Nightly shadow-mode batch recomputes hybrid score: S = alpha x heuristic + (1 - alpha) x ML"]
    D --> E["alpha decays from 1.0 toward 0.2 as driver reaches 30 trips"]
    E --> F["Updated scores written to database cache for next matching run"]
    F --> G{"Punctuality >= 95 percent?"}
    G -- Yes --> H["Green Commute badge and fare discount eligibility"]
    G -- No --> I{"Repeated late or reckless reports?"}
    I -- Yes --> J["Matching priority lowered or account suspended"]
    I -- No --> K([End])
    H --> K
    J --> K
"""

# ---------------- Chapter 3.3 Sequence Diagrams ----------------
D["fig_3_3_1_seq_uc01"] = """sequenceDiagram
    actor U as Rider/Driver
    participant M as Flutter App
    participant F as Firebase Auth
    participant B as FastAPI Backend
    participant DB as PostgreSQL
    participant R as Redis
    U->>M: Enter phone number
    M->>F: Request SMS OTP
    F-->>U: SMS code
    U->>M: Enter OTP
    M->>F: Verify OTP, obtain ID token
    M->>B: POST /api/v1/auth/exchange-firebase-token
    B->>F: Verify ID token (Admin SDK)
    B->>DB: SELECT or INSERT user record
    B->>B: Sign SmartRide JWT pair
    B-->>M: access_token (15 min), refresh_token (30 days)
    M->>M: Store tokens in flutter_secure_storage
    Note over B,R: Revoked refresh tokens blacklisted in Redis
"""

D["fig_3_3_2_seq_uc02"] = """sequenceDiagram
    actor D as Driver
    participant M as Flutter App
    participant B as FastAPI Backend
    participant S as Cloudflare R2
    participant DB as PostgreSQL
    actor A as Dispatcher
    participant W as Web Admin
    D->>M: Capture CNIC, license, vehicle scans
    M->>B: Request pre-signed upload URL
    B-->>M: Signed URL (15 min TTL)
    M->>S: Upload compressed documents
    M->>B: POST driver profile + document keys
    B->>DB: INSERT driver_profiles status=PENDING_REVIEW
    A->>W: Open review queue
    W->>B: GET pending driver documents
    B-->>W: Temporary signed URLs
    A->>W: Approve or reject with canned reason
    W->>B: POST verification decision
    B->>DB: UPDATE status, INSERT sensitive_access_log
    B-->>M: FCM notification of decision
"""

D["fig_3_3_3_seq_uc03"] = """sequenceDiagram
    actor R as Rider
    participant M as Flutter App
    participant B as FastAPI Backend
    participant DB as PostgreSQL+PostGIS
    R->>M: Pick pickup and dropoff on map
    M-->>R: Suggest Smart Corner within 200 m
    R->>M: Select weekdays, AM/PM times, women-only toggle
    M->>B: POST /api/v1/subscriptions
    B->>B: Validate Pydantic schema from contracts package
    B->>DB: INSERT recurring_subscriptions (pickup_geom, dropoff_geom, days_mask)
    DB-->>B: GiST indexes updated
    B-->>M: 201 Created, subscription ACTIVE
    Note over B,DB: Women-only flag enforced at query level for all future matching
"""

D["fig_3_3_4_seq_uc04"] = """sequenceDiagram
    actor D as Driver
    participant M as Flutter App
    participant B as FastAPI Backend
    participant DB as PostgreSQL+PostGIS
    D->>M: Set origin, destination, departure window, detour tolerance, seats
    M->>B: PUT /api/v1/drivers/availability
    B->>DB: UPDATE driver_profiles, UPSERT carpool_routes route_line
    DB-->>B: GiST index on route_line updated
    B-->>M: 200 OK, driver in candidate pool
"""

D["fig_3_3_5_seq_uc05"] = """sequenceDiagram
    participant W as Worker (APScheduler)
    participant F as FCM
    actor R as Rider
    participant M as Flutter App
    participant B as FastAPI Backend
    participant DB as PostgreSQL
    W->>F: 20:00 confirmation push batch
    F-->>M: Evening ride confirmation
    alt Rider taps Skip Tomorrow before 22:00
        M->>B: POST /api/v1/rides/skip
        B->>DB: UPDATE ride instance SKIPPED, extend subscription
    else Rider confirms or stays silent
        M->>B: POST /api/v1/rides/confirm (or silence = confirmed)
        B->>DB: UPDATE ride instance CONFIRMED
    end
    W->>DB: 22:00 lock trigger freezes statuses
    W->>DB: 22:15 read confirmed roster for binding GA run
"""

D["fig_3_3_6_seq_uc06"] = """sequenceDiagram
    participant W as Worker Scheduler
    participant P as ProcessPool (DEAP GA)
    participant DB as PostgreSQL+PostGIS
    participant S as Scoring Cache
    participant F as FCM
    W->>DB: Load confirmed riders + active drivers
    W->>P: Dispatch binding GA (120 s watchdog)
    P->>P: Hard filters: gender, 1.5 km detour, seats
    P->>S: Read precomputed hybrid driver scores
    P->>P: Evolve P=100, G=50, cx 0.8, mut 0.15
    alt GA succeeds
        P-->>W: Optimized chromosome
        W->>DB: Commit carpool_assignments, job_runs SEV-0
    else Crash, OOM, or timeout
        W->>W: greedy_baseline_matcher (ST_DWithin)
        W->>DB: Commit baseline roster, job_runs SEV-2
        W->>F: ALGORITHM_FALLBACK dispatcher alert
    end
    W->>F: Assignment pushes before 22:30
"""

D["fig_3_3_7_seq_uc07"] = """sequenceDiagram
    participant W as Worker (nightly batch)
    participant ML as Calibrated Classifier
    participant DB as PostgreSQL
    participant F as FCM
    actor R as Rider
    participant B as FastAPI Backend
    W->>DB: Load rider features (lead time, history, weather)
    W->>ML: Predict P(No-Show) per rider
    ML-->>W: Calibrated probability
    W->>DB: Cache risk scores
    alt P(No-Show) >= 0.65
        W->>F: High-priority push 60 min before pickup
        F-->>R: Please confirm your ride
        alt No confirmation within 15 min
            W->>B: Pre-alert nearest standby driver
        end
    end
"""

D["fig_3_3_8_seq_uc08"] = """sequenceDiagram
    participant B as FastAPI Backend
    participant DB as PostgreSQL
    participant F as FCM
    actor DR as Primary Driver
    actor BK as Backup Driver
    actor R as Rider
    B->>DB: Check primary driver activity at pickup minus 45 min
    alt Primary inactive
        B->>F: Alert primary driver
        B->>DB: Re-check at pickup minus 30 min
        alt Still inactive
            B->>DB: Query top-3 backups by hybrid score
            B->>F: Offer trip to backups
            BK-->>B: Accept (first wins, FOR UPDATE lock)
            B->>DB: Reassign ride instance
            B->>F: Notify rider of new driver
        end
    end
    Note over B,DB: If no backup accepts by pickup minus 20 min: surge single broadcast
"""

D["fig_3_3_9_seq_uc09"] = """sequenceDiagram
    actor R as Rider
    actor D as Driver
    participant M as Flutter App
    participant B as FastAPI Backend
    participant DB as PostgreSQL
    M-->>R: Market-Fair range (fuel index baseline)
    R->>M: Set offer (slider / quick chips)
    M->>B: WebSocket: bidding_sessions offer
    B->>DB: Persist offer
    B-->>M: Forward to driver
    D->>M: Accept or counter-offer
    M->>B: WebSocket: counter
    B->>DB: Persist counter
    alt Agreement reached
        B->>DB: fare_agreed on ride instance, wallet escrow entry
        B->>DB: Flag if deviation > 30 percent from baseline
    end
"""

D["fig_3_3_10_seq_uc10"] = """sequenceDiagram
    actor D as Driver
    participant M as Driver App (Foreground Service)
    participant B as WebSocket Gateway
    participant R as Redis
    participant DB as PostgreSQL
    actor RI as Rider
    actor G as Guardian
    loop Every 3 s while moving
        M->>B: GPS ping (event_time, speed, heading)
        B->>R: GEOADD active_drivers, TTL 30 s
        B-->>M: ACK
    end
    RI->>B: Subscribe to ride channel
    B-->>RI: Live position + ETA updates
    G->>B: Open share link (read-only web view)
    B-->>G: Live map stream
    Note over B,DB: On trip end, telemetry batch persisted to telemetry_logs
"""

D["fig_3_3_11_seq_uc11"] = """sequenceDiagram
    participant B as Telemetry Gateway
    participant C as Corridor Engine (Shapely)
    participant DB as PostgreSQL
    participant W as Dispatcher Console
    participant F as FCM
    actor R as Rider
    B->>C: Raw GPS point
    C->>C: Test against 300 m corridor (< 1 ms)
    alt 20 consecutive pings outside (>= 60 s)
        C->>DB: INSERT trip_anomalies (persist-before-fanout)
        DB-->>C: Committed
        C->>W: WebSocket alert (banner, audio, map focus)
        C->>F: Rider prompt: Are you safe? (30 s)
        alt No rider response
            C->>W: Escalate to safety queue
        end
    end
    Note over C: Roads API snapping deferred to async batch enrichment
"""

D["fig_3_3_12_seq_uc12"] = """sequenceDiagram
    actor R as Rider
    participant M as Flutter App
    participant B as FastAPI Backend
    participant DB as PostgreSQL
    participant W as Dispatcher Console
    participant F as FCM/SMS
    R->>M: Hold SOS 3 s (haptic ramp)
    par Vector 1 server-side
        M->>B: POST /api/v1/safety/sos
        B->>DB: INSERT sos_alerts (persist first)
        DB-->>B: Committed
        B->>W: Broadcast SOS (audio beacon, map focus)
        B->>F: SMS + push to emergency contacts with live URL
    and Vector 2 device-side
        M->>M: Launch native SMS intent with tracking link
        M-->>R: 1-tap Police 15 dial prompt
    end
"""

D["fig_3_3_13_seq_uc13"] = """sequenceDiagram
    actor A as Dispatcher
    participant W as Web Admin (React + MapLibre)
    participant B as FastAPI Backend
    participant DB as PostgreSQL
    B-->>W: Alert arrives in persistent queue (NEW)
    W-->>A: Red banner + audio beacon + map focus
    A->>W: Acknowledge alert
    W->>B: POST state ACKNOWLEDGED
    opt Sensitive data needed
        A->>W: Reveal CNIC or phone
        W->>B: POST reveal request with reason
        B->>DB: INSERT sensitive_access_log (append-only)
    end
    A->>W: Investigate telemetry, contact parties
    W->>B: POST state INVESTIGATING
    A->>W: Resolve with notes
    W->>B: POST state RESOLVED
    B->>DB: Persist state history
"""

D["fig_3_3_14_seq_uc14"] = """sequenceDiagram
    actor R as Rider
    actor D as Driver
    participant M as Flutter App
    participant B as FastAPI Backend
    participant DB as PostgreSQL
    participant W as Worker (nightly)
    R->>M: 5-star rating + tags
    D->>M: Rider punctuality rating
    M->>B: POST /api/v1/ratings
    B->>DB: INSERT ratings linked to ride instance
    W->>DB: Nightly batch: load trip logs and ratings
    W->>W: Recompute S = alpha*heuristic + (1-alpha)*ML
    W->>DB: Write updated scores to cache
    Note over W: alpha = max(0.2, 1 - N_trips/30) per AIDR-0002
"""

# ---------------- Chapter 3.4 Architecture ----------------
D["fig_3_4_1_architecture"] = """flowchart TB
    subgraph CLIENTS["Client Tier"]
        MOB["Flutter Mobile App<br/>Riverpod Clean Architecture<br/>Rider and Driver modes"]
        WEB["Web Admin SPA<br/>Vite + React 18 + MapLibre GL"]
    end
    subgraph EDGE["Gateway Tier"]
        NGX["Nginx Reverse Proxy<br/>TLS 1.3, routes /api /ws /admin"]
    end
    subgraph SERVICES["Service Tier (monorepo)"]
        API["FastAPI Modular Monolith<br/>Python 3.12 + Uvicorn uvloop<br/>REST + WebSocket gateway"]
        WRK["Worker Container<br/>APScheduler + ProcessPool<br/>DEAP GA, batch ML scoring"]
    end
    subgraph DATA["Data Tier"]
        PG[("PostgreSQL 16 + PostGIS 3.4<br/>ACID, GiST R-trees, row locks")]
        RD[("Redis 7.x<br/>GEOADD cursor, Pub/Sub, rate limit, token blacklist")]
        R2[("Cloudflare R2<br/>CNIC and license documents")]
    end
    subgraph EXT["External Services"]
        FB["Firebase Auth OTP + FCM"]
        GM["Google Maps SDK (mobile)<br/>Roads API (lazy batch)"]
        OSM["OpenStreetMap vector tiles"]
    end
    MOB --> NGX
    WEB --> NGX
    NGX --> API
    API --> PG
    API --> RD
    API --> R2
    WRK --> PG
    WRK --> RD
    API --> FB
    MOB --> FB
    MOB --> GM
    WRK -. lazy batch snapping .-> GM
    WEB --> OSM
    PKG["packages/contracts<br/>OpenAPI 3.0 codegen to Dart and TS"] -. typed clients .-> MOB
    PKG -. typed clients .-> WEB
    API -. auto-generates spec .-> PKG
"""

# ---------------- Chapter 3.5 Class Diagram ----------------
D["fig_3_5_1_class"] = """classDiagram
    class User {
        +UUID id
        +string role
        +string name
        +string phone
        +string gender
        +bool is_verified
        +float punctuality_score
    }
    class DriverProfile {
        +UUID user_id
        +string license_no
        +string vehicle_model
        +int capacity
        +Point current_location
        +string verification_status
    }
    class RecurringSubscription {
        +UUID id
        +UUID rider_id
        +date start_date
        +date end_date
        +int days_mask
        +Geometry pickup_geom
        +Geometry dropoff_geom
        +string status
        +bool women_only
    }
    class CarpoolGroup {
        +UUID id
        +UUID driver_id
        +int capacity
        +int available_seats
        +float detour_km
        +string gender_filter
        +LineString route_polyline
    }
    class DailyRideInstance {
        +UUID id
        +UUID subscription_id
        +UUID carpool_group_id
        +date service_date
        +string status
        +Decimal fare_agreed
    }
    class Booking {
        +UUID id
        +UUID ride_instance_id
        +UUID rider_id
        +string status
    }
    class TelemetryLog {
        +UUID id
        +UUID ride_id
        +Point location
        +float speed
        +datetime event_time
        +datetime received_at
        +bool is_anomaly
    }
    class TripAnomaly {
        +UUID id
        +UUID ride_id
        +string anomaly_type
        +string state
    }
    class BiddingSession {
        +UUID id
        +UUID ride_id
        +Decimal rider_offer
        +Decimal driver_counter
        +string status
    }
    class Rating {
        +int stars
        +string[] tags
    }
    class HybridScoringService {
        +score(driver) float
        +alpha_decay(n_trips) float
        +nightly_batch()
    }
    class CarpoolOptimizer {
        +run_ga(roster) Chromosome
        +greedy_fallback(roster)
        +hard_filter(candidates)
    }
    class CorridorEngine {
        +buffer_route(polyline) Polygon
        +check_ping(point) bool
        +check_stop(velocity) bool
    }
    class NotificationService {
        +send_fcm(user, payload)
        +send_sms(contact, link)
    }
    User <|-- DriverProfile : extends
    User "1" --> "*" RecurringSubscription : owns
    DriverProfile "1" --> "*" CarpoolGroup : drives
    CarpoolGroup "1" --> "*" DailyRideInstance : schedules
    DailyRideInstance "1" --> "*" Booking : reserves
    DailyRideInstance "1" --> "*" TelemetryLog : records
    DailyRideInstance "1" --> "*" TripAnomaly : may raise
    DailyRideInstance "1" --> "0..1" BiddingSession : negotiates
    DailyRideInstance "1" --> "*" Rating : collects
    HybridScoringService ..> DriverProfile : scores
    CarpoolOptimizer ..> CarpoolGroup : assigns
    CarpoolOptimizer ..> HybridScoringService : uses scores
    CorridorEngine ..> TelemetryLog : evaluates
    CorridorEngine ..> TripAnomaly : persists
    NotificationService ..> TripAnomaly : broadcasts
"""

# ---------------- Chapter 3.6 ERD ----------------
D["fig_3_6_1_erd"] = """erDiagram
    USERS ||--o| DRIVER_PROFILES : "1:0..1"
    USERS ||--o{ RECURRING_SUBSCRIPTIONS : subscribes
    DRIVER_PROFILES ||--o{ CARPOOL_GROUPS : operates
    CARPOOL_GROUPS ||--o{ DAILY_RIDE_INSTANCES : contains
    RECURRING_SUBSCRIPTIONS ||--o{ DAILY_RIDE_INSTANCES : generates
    DAILY_RIDE_INSTANCES ||--o{ BOOKINGS : reserves
    USERS ||--o{ BOOKINGS : books
    DAILY_RIDE_INSTANCES ||--o{ TELEMETRY_LOGS : tracks
    DAILY_RIDE_INSTANCES ||--o{ TRIP_ANOMALIES : raises
    DAILY_RIDE_INSTANCES ||--o| BIDDING_SESSIONS : negotiates
    DAILY_RIDE_INSTANCES ||--o{ RATINGS : collects
    DAILY_RIDE_INSTANCES ||--o{ WALLET_LEDGER : settles
    USERS ||--o{ SENSITIVE_ACCESS_LOG : audited
    USERS {
        uuid id PK
        varchar role
        varchar phone UK
        varchar gender
        boolean is_verified
        float punctuality_score
    }
    DRIVER_PROFILES {
        uuid user_id PK,FK
        varchar license_no
        int capacity
        geometry current_location
        varchar verification_status
    }
    RECURRING_SUBSCRIPTIONS {
        uuid id PK
        uuid rider_id FK
        int days_mask
        geometry pickup_geom
        geometry dropoff_geom
        boolean women_only
        varchar status
    }
    CARPOOL_GROUPS {
        uuid id PK
        uuid driver_id FK
        int capacity
        int available_seats
        geometry route_polyline
        varchar gender_filter
    }
    DAILY_RIDE_INSTANCES {
        uuid id PK
        uuid subscription_id FK
        uuid carpool_group_id FK
        date service_date
        varchar status
        numeric fare_agreed
    }
    BOOKINGS {
        uuid id PK
        uuid ride_instance_id FK
        uuid rider_id FK
        varchar status
    }
    TELEMETRY_LOGS {
        uuid id PK
        uuid ride_id FK
        geometry location
        float speed
        timestamptz event_time
        timestamptz received_at
    }
    TRIP_ANOMALIES {
        uuid id PK
        uuid ride_id FK
        varchar anomaly_type
        varchar state
    }
    BIDDING_SESSIONS {
        uuid id PK
        uuid ride_id FK
        numeric rider_offer
        numeric driver_counter
        varchar status
    }
    RATINGS {
        uuid id PK
        uuid ride_id FK
        uuid rater_id FK
        int stars
        text tags
    }
    WALLET_LEDGER {
        uuid id PK
        uuid ride_id FK
        numeric amount
        varchar entry_type
        date settlement_week
    }
    SENSITIVE_ACCESS_LOG {
        uuid id PK
        uuid actor_id FK
        uuid target_user_id FK
        varchar resource_type
        varchar access_reason
        timestamptz accessed_at
    }
    JOB_RUNS {
        uuid id PK
        varchar job_name
        varchar severity
        timestamptz ran_at
        text traceback
    }
"""

# ---------------- Chapter 3.7 Collaboration ----------------
D["fig_3_7_1_collaboration"] = """flowchart LR
    SCH["1: NightlyWorkerScheduler"]
    DB[("2: PostgreSQL")]
    OPT["3: CarpoolOptimizer (DEAP GA)"]
    SCR["4: HybridScoringService"]
    NS["5: NotificationService"]
    RAPP["6: Rider App"]
    DAPP["7: Driver App"]
    SCH -- "1.1 load confirmed roster (22:15)" --> DB
    SCH -- "1.2 dispatch GA (120 s watchdog)" --> OPT
    OPT -- "1.3 read precomputed scores" --> SCR
    OPT -- "1.4 commit assignments" --> DB
    OPT -- "1.5 fallback: greedy matcher on failure" --> DB
    SCH -- "1.6 push assignments before 22:30" --> NS
    NS -- "1.7 FCM assignment notice" --> RAPP
    NS -- "1.8 FCM assignment notice" --> DAPP
"""

# ---------------- Chapter 5.1 WBS + Gantt ----------------
D["fig_5_1_1_wbs"] = """flowchart TD
    ROOT["SmartRide FYP<br/>Aug 2026 - May 2027"]
    ROOT --> P1["1. Analysis and Design<br/>Aug - Sep 2026"]
    ROOT --> P2["2. Core Backend and Data<br/>Sep - Nov 2026"]
    ROOT --> P3["3. Mobile Application<br/>Oct 2026 - Feb 2027"]
    ROOT --> P4["4. AI and Optimization Engine<br/>Nov 2026 - Mar 2027"]
    ROOT --> P5["5. Web Admin and Integration<br/>Mar - Apr 2027"]
    ROOT --> P6["6. Testing and Documentation<br/>Apr - May 2027"]
    P1 --> P1a["1.1 Literature survey and SRS"]
    P1 --> P1b["1.2 UML system design"]
    P1 --> P1c["1.3 Database schema design"]
    P2 --> P2a["2.1 Auth and gender verification module"]
    P2 --> P2b["2.2 Subscription and availability APIs"]
    P2 --> P2c["2.3 Data logging pipeline"]
    P3 --> P3a["3.1 Rider and Driver UI components"]
    P3 --> P3b["3.2 Subscription dashboard"]
    P3 --> P3c["3.3 Live tracking and SOS screens"]
    P4 --> P4a["4.1 Hybrid scoring and risk models"]
    P4 --> P4b["4.2 Anomaly detection corridor engine"]
    P4 --> P4c["4.3 Probabilistic ETA model"]
    P4 --> P4d["4.4 DEAP carpool optimization"]
    P5 --> P5a["5.1 Fare negotiation module"]
    P5 --> P5b["5.2 REST API integration"]
    P5 --> P5c["5.3 Admin monitoring dashboard"]
    P6 --> P6a["6.1 Unit and integration testing"]
    P6 --> P6b["6.2 Beta testing and UI refinement"]
    P6 --> P6c["6.3 Final report and deployment"]
"""

D["fig_5_1_2_gantt"] = """gantt
    title SmartRide Project Timeline (Aug 2026 - May 2027)
    dateFormat YYYY-MM-DD
    axisFormat %b %Y
    section Daniyal (Backend)
    Literature survey and SRS            :a1, 2026-08-01, 31d
    Database schema design               :a2, 2026-09-01, 30d
    Auth and gender verification module  :a3, 2026-10-01, 31d
    Hybrid scoring and risk models       :a4, 2026-11-01, 30d
    Anomaly detection module             :a5, 2027-01-01, 31d
    REST API endpoints                   :a6, 2027-03-01, 31d
    Unit and integration testing         :a7, 2027-04-01, 30d
    Final report and deployment          :a8, 2027-05-01, 31d
    section Umer (Mobile and AI)
    UI/UX analysis and UML design        :b1, 2026-08-01, 31d
    Rider/Driver UI components           :b2, 2026-10-01, 31d
    Subscription dashboard               :b3, 2026-11-01, 30d
    Fare negotiation module              :b4, 2026-12-01, 31d
    Probabilistic ETA integration        :b5, 2027-02-01, 28d
    DEAP carpool optimization            :b6, 2027-03-01, 31d
    Admin monitoring dashboard           :b7, 2027-04-01, 30d
    Beta testing and Turnitin reports    :b8, 2027-05-01, 31d
"""

for name, src in D.items():
    with open(os.path.join(OUT, name + ".mmd"), "w", encoding="utf-8") as f:
        f.write(src.strip() + "\n")
print(f"Wrote {len(D)} .mmd files to {OUT}")
