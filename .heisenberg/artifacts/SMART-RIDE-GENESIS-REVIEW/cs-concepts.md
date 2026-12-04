# CS Domain Learning & First-Principles Analysis — SmartRide Genesis Review

**Task ID:** `SMART-RIDE-GENESIS-REVIEW`  
**Date:** 2026-09-28  
**Artifact:** `.heisenberg/artifacts/SMART-RIDE-GENESIS-REVIEW/cs-concepts.md`  
**Skill ID:** `cs-domain-learning`  
**Skill source:** `skills/core/cs-domain-learning/SKILL.md`  
**Skill version:** `2.1.0`  
**Registry source/version:** `.heisenberg/skills.json` / `3.0.0`  
**Task type:** `architecture`  
**Primary CS vectors:** data structures and algorithms; databases and geospatial indexing; temporal systems; concurrency; networking; distributed systems; machine learning; security and privacy; reliability; observability; domain-driven architecture  
**Edit scope:** This review creates this artifact only. It does not edit product code or Genesis documents.

## Evidence contract

### Evidence tiers

| Tier | Meaning | Use in this artifact |
|---|---|---|
| **E1 — Direct repository evidence** | Explicitly stated in the proposal, Genesis documents, task manifest, skill, or ADR index. | Used to describe proposed requirements and decisions. An E1 statement is evidence of what the repository says, not proof that the design is correct or implemented. |
| **E2 — Derived engineering analysis** | A conclusion derived from E1 requirements using established computer-science principles. | Used for invariants, complexity, threat models, feasibility limits, and recommendations. |
| **E3 — Unknown or unresolved** | Contradictory, absent, unverified, or dependent on measurements that do not yet exist. | Kept visibly unresolved; no invented implementation or performance proof. |

### Seven scoped Genesis files inspected in full

1. `docs/genesis/README.md`
2. `docs/genesis/01-frontend-web-genesis.md`
3. `docs/genesis/02-mobile-app-genesis.md`
4. `docs/genesis/03-user-perspective-genesis.md`
5. `docs/genesis/04-ai-ml-integration-genesis.md`
6. `docs/genesis/05-system-backend-design-genesis.md`
7. `docs/genesis/06-ui-ux-hci-genesis.md`

### Supporting evidence inspected

- `SmartRide (Final Version).docx`: all 338 document paragraphs, tables represented in the document XML, footnotes, endnotes, footer text, and the inventory of seven embedded images were inspected. The images have no embedded descriptions. OCR was unavailable, so any meaning present only inside those figures is **E3 UNKNOWN** rather than inferred.
- `docs/adr/ADR-INDEX.md`: inspected in full. Every listed ADR, DDR, AIDR, and FDR is `PROPOSED`, not `ACCEPTED`.
- `.heisenberg/tasks/SMART-RIDE-GENESIS-REVIEW.json`: establishes the seven files in scope and states that GrapeRoot is not required.
- `.heisenberg/policy.json`: version `3.0.0`, guarded mode.
- GrapeRoot graph evidence and code-symbol anchors: **E3 UNKNOWN**. The task does not require GrapeRoot, graph tools are unavailable, and this is a proposal/document review rather than an implementation review.

### Authority warning

All six Genesis domain documents are marked **“DRAFTED BY HEISENBERG OS (PENDING HUMAN REVIEW)”**, and the ADR ledger contains only proposed records. Therefore, their “Selected Decision” wording is not equivalent to an accepted architectural contract. Contradictions must be resolved through accepted decision records before implementation.

---

## 1. Executive first-principles synthesis

SmartRide is not fundamentally “an AI ride app.” Its core problem is a **temporal resource-allocation system under physical and safety constraints**. A recurring schedule generates dated ride obligations; each obligation must be assigned to an eligible driver and vehicle without exceeding capacity, violating time windows, exposing protected preferences, or losing state when phones and networks fail. The operational value exists even if every machine-learning component is removed: a rider defines a schedule once, confirms or skips tomorrow’s occurrence, and receives a safe, auditable assignment.

A useful beginner analogy is a school transport coordinator. The coordinator owns a calendar, a list of vehicles and seats, driver availability sheets, and a map. Each evening, the coordinator expands tomorrow’s recurring schedules, removes absences, checks hard rules, assigns seats, and prepares backups. Statistical models may advise the coordinator, but they do not create seats, change a person’s verified eligibility, or make a stale GPS coordinate current.

At Staff/Principal depth, SmartRide combines several hard systems problems:

- **Recurrence compilation:** turn schedule templates into unique dated occurrences with explicit exceptions and idempotency.
- **Constraint satisfaction:** eliminate candidates that violate capacity, temporal, route, verification, or safety predicates.
- **Optimization:** choose a good feasible assignment from a combinatorial search space; the full pickup-and-delivery/vehicle-routing form is NP-hard.
- **Concurrency control:** serialize competing seat reservations and assignment changes while tolerating retries and duplicate messages.
- **Geospatial computation:** use spatial reference systems, broad-phase indexes, exact predicates, uncertainty, and map matching correctly.
- **Event semantics:** distinguish event time from arrival time so delayed GPS packets do not rewrite history or regress live state.
- **Statistical validation:** prove discrimination and calibration on representative held-out data before models influence operations.
- **Safety and privacy:** treat identity documents and continuous location as high-impact data with narrow access, short retention, and auditable use.

### First-principles rules

1. **A recurring subscription is a template, not a trip.** Trips are dated instances generated from that template.
2. **Hard constraints are predicates, not score weights.** Capacity and safety eligibility must be true before ranking begins.
3. **A GPS point is a noisy observation, not ground truth.** It has uncertainty, event time, source, and possible delay or spoofing.
4. **A prediction is evidence, not authority.** Machine learning may rank or prompt; it must not bypass deterministic policy.
5. **Physical state changes require transactions.** A seat cannot be “mostly reserved,” and two riders cannot both own the last seat.
6. **Notifications are hints, not durable state.** Firebase Cloud Messaging (FCM), WebSockets, and SMS may be delayed, duplicated, or dropped.
7. **Safety claims require error-cost analysis.** “95% accuracy” is insufficient without false-positive, false-negative, and latency distributions.
8. **The two-person team is a system constraint.** Every service, model, SDK, and datastore consumes development and operational capacity.

### Repository-level contradictions requiring decisions

| Topic | Conflicting E1 evidence | Engineering consequence |
|---|---|---|
| Persistence | Proposal names Firebase/MongoDB; Genesis selects PostgreSQL 16 + PostGIS. | Data modeling, transactions, spatial indexes, migrations, and deployment differ fundamentally. PostgreSQL/PostGIS is the coherent operational choice. |
| Backend | Proposal leaves Python/Node.js open; Genesis selects Python/FastAPI. | One accepted stack is required before contracts and deployment are built. |
| Mobile | Proposal leaves Flutter/React Native open; Genesis selects Flutter. | Select once; a two-person team cannot maintain parallel client strategies. |
| Telemetry cadence | Mobile says 3 s moving and 10 s stationary; backend assumes 1 ping/s; backend rate limit permits 60/min. | Capacity estimates and anomaly windows cannot rely on a fixed ping count. |
| Anomaly persistence | AI document says 3 consecutive pings and also “>45 seconds.” | Three pings mean 9 s at a 3 s cadence or 30 s at a 10 s cadence, not 45 s. Use elapsed event time. |
| Nightly freeze | User flow permits confirmation/skip until 22:00; GA batch is stated as 20:00. | Final optimization cannot precede the final confirmation cutoff unless a second reconciliation run exists. |
| Architecture granularity | Genesis selects a modular monolith; proposal roadmap refers to backend microservices. | Microservices would add deployment, tracing, consistency, and ownership costs without FYP-scale benefit. |
| Web framework | ADR-0004 summary says Next.js/Vite; web Genesis selects Vite SPA. | ADR must settle the choice; the dispatcher portal has little need for server-side rendering. |

**Recommended decision posture (E2):** PostgreSQL/PostGIS + FastAPI modular monolith + one Flutter app + one small web operations portal. Treat Redis, Celery, road snapping, genetic optimization, and predictive models as separately justified additions rather than default infrastructure.

---

## 2. Domain topology and evidence map

```mermaid
graph TD
    P[SmartRide proposal] --> R[Recurring commute problem]
    G0[Genesis README] --> G1[Web operations]
    G0 --> G2[Mobile app]
    G0 --> G3[User and safety]
    G0 --> G4[AI and optimization]
    G0 --> G5[Backend and data]
    G0 --> G6[HCI and accessibility]
    A[ADR index: all proposed] --> D[Unresolved decision authority]

    R --> S[Subscription template]
    S --> I[Daily ride instance]
    I --> F[Hard feasibility filter]
    F --> M[Deterministic matching]
    M --> T[Trip execution]
    T --> E[Telemetry events]
    E --> O[Operational alerts]

    G4 --> X[Experimental AI]
    X -. advisory only .-> M
    X -. advisory only .-> O

    G5 --> DB[(PostgreSQL and PostGIS)]
    G5 --> Q[Optional Redis and worker]
    G1 --> O
    G2 --> T
    G3 --> F
    G6 --> G1
    G6 --> G2
```

### Operational data path

1. A user creates a recurring subscription in local civil time.
2. A recurrence generator materializes a unique `DailyRideInstance` for each service date and leg.
3. Confirmation and exception events determine whether that instance is eligible for assignment.
4. A hard filter removes drivers/vehicles failing time, capacity, route corridor, verification, role, or opt-in policy.
5. A deterministic scorer ranks the feasible set and records an explainable assignment.
6. A transactional seat reservation commits capacity and assignment together.
7. During the trip, GPS samples are validated, deduplicated, and used to update ephemeral live state; durable samples may be retained at a lower rate.
8. Rule-based anomaly logic opens an alert only after time-based persistence and hysteresis.
9. Experimental models can produce shadow predictions for later evaluation without changing production decisions.

### Representative five-tier under-the-hood trace

| Layer | “Confirm tomorrow’s ride” mechanics | Real constraint |
|---|---|---|
| **Tier 1 — Product/user** | Rider taps `Confirm`; UI immediately enters `submitting`, then `confirmed` or recoverable `error`. | Feedback should appear quickly, but visible success must not precede durable server acceptance. |
| **Tier 2 — Application/framework** | Flutter sends an authenticated command with an idempotency key; FastAPI validates identity, deadline, and current state. | Mobile retries and double taps are normal. The command must be safe to repeat. |
| **Tier 3 — Runtime** | Dart and Python runtimes serialize JSON, schedule asynchronous socket I/O, and allocate request objects. | Blocking optimization or large geometry work on the API event loop raises latency for every connection. |
| **Tier 4 — OS/kernel** | TLS-protected TCP packets enter socket buffers; the server runtime wakes through the platform’s I/O completion mechanism; PostgreSQL writes transaction records. | Network delivery is not guaranteed; database commit, not socket receipt, is the durable boundary. |
| **Tier 5 — hardware/network** | Cellular radio, NIC, RAM, CPU caches, and SSD persistence move and store bytes. | Radio dropout, clock skew, cache misses, disk flush latency, and power loss exist below framework abstractions. |

---

## 3. Domain deep dives

### 3.1 Domain entities, aggregates, and state machines

#### Entity model

| Entity/value object | Purpose | Key invariants |
|---|---|---|
| `User` | Authenticated person with one or more allowed roles. | Identity is stable; authorization is server-side; sensitive claims are minimized. |
| `RiderProfile` | Rider preferences and reliability history. | Preferences cannot override hard policy; ratings are not treated as objective truth. |
| `DriverProfile` | Driver eligibility, operating corridor, availability, and verification status. | Only verified, non-suspended drivers may receive active assignments. |
| `Vehicle` | Capacity and identifying vehicle facts. | Occupied/reserved seats never exceed verified capacity. |
| `VerificationCase` | Auditable review of identity, license, and vehicle evidence. | Approval requires an authorized reviewer; document access is logged. |
| `RoutePlan` | Origin, destination, polyline/corridor, and version. | Coordinates carry a spatial reference identifier; route changes create a new version. |
| `RecurringSubscription` | Schedule template, rider, route, active date range, weekdays, and policy preferences. | It does not itself consume a seat; date range and timezone are explicit. |
| `RecurrenceException` | Skip, temporary time change, holiday, or cancellation for a service date. | At most one effective exception per subscription/date/leg after conflict resolution. |
| `DailyRideInstance` | Concrete ride obligation for a date and leg. | Unique by `(subscription_id, service_date, leg)`; lifecycle is monotonic except defined recovery transitions. |
| `AvailabilityWindow` | Driver’s dated or recurring operating interval. | Matching uses interval overlap, not equal clock strings. |
| `CarpoolGroup` | Driver, vehicle, route plan, service window, and grouped ride instances. | Every member satisfies all hard constraints; capacity is transactional. |
| `SeatReservation` | Ownership of one seat for one ride/group occurrence. | One active reservation per rider occurrence; count never exceeds capacity. |
| `Assignment` | Versioned driver/group selection and reason. | At most one active assignment per ride instance; reassignment preserves history. |
| `BiddingSession` / `FareAgreement` | Offer/counter-offer workflow and accepted amount. | Only legal state transitions; accepted terms are immutable and currency uses integers/decimal, never binary float. |
| `Trip` | Actual execution of an assigned ride. | Cannot start without a valid assignment; completion records actor and event time. |
| `TelemetrySample` | Device observation with position, accuracy, speed, heading, event time, sequence, and receipt time. | Deduplicated; late samples do not regress the live cursor. |
| `AnomalyEvent` | Evidence-backed route/stop concern. | Detection and human response are separate states; a model score alone is not an incident. |
| `EmergencyIncident` | SOS or escalated anomaly case. | Acknowledgment, actions, and closure are auditable; access is least-privilege. |
| `PaymentLedgerEntry` | Append-only financial fact if payments are retained in scope. | Never update balances without immutable compensating entries and reconciliation. |
| `ModelArtifact` / `Prediction` | Versioned experimental model and its output. | Feature schema, training provenance, model version, threshold, and decision effect are recorded. |

#### Aggregate/transaction boundaries

- **Subscription aggregate:** `RecurringSubscription` plus dated exceptions. Materialization is idempotent and separate from editing the template.
- **Capacity aggregate:** one dated `CarpoolGroup`/vehicle capacity plus active seat reservations. This is the lock boundary for the last-seat race.
- **Ride aggregate:** `DailyRideInstance`, active assignment, and lifecycle events. Assignment history is append-only even when the active pointer changes.
- **Bidding aggregate:** one session with optimistic versioning; two competing counter-offers cannot both become accepted.
- **Safety aggregate:** one anomaly/emergency incident with explicit acknowledgment and closure; telemetry remains evidence, not mutable incident state.

#### State machines

**Subscription**

```text
DRAFT -> ACTIVE -> PAUSED -> ACTIVE
  |         |          |
  +------> CANCELLED <-+
ACTIVE -> EXPIRED
```

- `ACTIVE` requires valid dates, route, recurrence, rider, and policy consent.
- `CANCELLED` and `EXPIRED` generate no new occurrences; existing dated instances follow explicit cancellation policy.

**Daily ride instance**

```text
PLANNED -> AWAITING_CONFIRMATION -> CONFIRMED -> ASSIGNMENT_PENDING
ASSIGNMENT_PENDING -> ASSIGNED -> DRIVER_EN_ROUTE -> ARRIVED
ARRIVED -> ONBOARD -> IN_PROGRESS -> COMPLETED

AWAITING_CONFIRMATION -> SKIPPED
PLANNED/CONFIRMED/ASSIGNED -> CANCELLED
ASSIGNED -> REASSIGNMENT_PENDING -> ASSIGNED
ASSIGNMENT_PENDING/REASSIGNMENT_PENDING -> UNFULFILLED
ARRIVED -> NO_SHOW
```

Illegal examples: `COMPLETED -> ASSIGNED`, `SKIPPED -> IN_PROGRESS`, or `CANCELLED -> ONBOARD`.

**Bidding**

```text
OPEN -> RIDER_OFFERED -> DRIVER_COUNTERED -> RIDER_OFFERED
RIDER_OFFERED/DRIVER_COUNTERED -> ACCEPTED
OPEN/RIDER_OFFERED/DRIVER_COUNTERED -> EXPIRED or WITHDRAWN
```

Acceptance uses compare-and-swap on a version number or a row lock so that a stale client cannot accept an obsolete offer.

**Anomaly/incident**

```text
NORMAL -> SUSPECTED -> CONFIRMED_ALERT -> ACKNOWLEDGED -> RESOLVED
              |                |
              +-> CLEARED      +-> ESCALATED -> RESOLVED
```

A corridor excursion first becomes `SUSPECTED`. Time persistence, poor GPS accuracy, known traffic stops, and re-entry hysteresis determine whether it clears or becomes an alert. This separation prevents every noisy point from becoming an emergency.

### 3.2 Temporal recurrence and scheduling semantics

**Plain-English analogy:** A subscription is a rubber stamp for a calendar. The stamp says “Monday, Wednesday, Friday at 08:00,” but each stamped date is a separate appointment that can be confirmed, skipped, reassigned, or audited.

#### Required semantics

- Store the schedule’s named timezone, expected here to be `Asia/Karachi`, even though Pakistan currently has no daylight-saving transition. Political timezone rules can change, and UTC alone does not express “08:00 local every Monday.”
- Represent intervals as half-open ranges `[start, end)` so adjacent windows do not overlap twice.
- Materialize a bounded horizon, such as the next 7–14 days, rather than an infinite recurrence.
- Use a database uniqueness constraint on `(subscription_id, service_date, leg)` to make repeated scheduler runs safe.
- Preserve the original local schedule and store generated instants in UTC for ordering and transport.
- Model outbound and return legs explicitly; a single days bitmask is not enough when morning and evening times differ.
- Treat skips, exam-mode changes, holidays, and temporary times as dated exceptions rather than destructive edits to the base pattern.
- Use event time for deadlines: confirmation cutoff, assignment freeze, driver check-in at `T-45`, backup query at `T-30`, and surge fallback at `T-20`.

#### Cutoff reconciliation

Genesis says riders can confirm/skip between 20:00 and 22:00, while the genetic optimizer runs at 20:00 and freezes assignments. Those cannot both be final. A realistic baseline is:

1. Generate tomorrow’s instances before 20:00.
2. Send reminders at 20:00.
3. Accept confirmation/skip changes until 22:00.
4. Run final deterministic matching shortly after 22:00.
5. Send assignments after commit.
6. Use bounded incremental reassignment for later exceptions.

A preliminary 20:00 plan may be computed for visibility, but it must not be called frozen.

#### Complexity

For `S` active subscriptions and a horizon of `h` days, bounded materialization is `O(S × h)` time and at most `O(S × h)` new instances. With `h` fixed at 7 or 14, this behaves linearly in subscriptions. Uniqueness checks are approximately `O(log N)` through a B-tree index. The scheduler must claim work through a database lease/advisory lock so two worker processes do not both dispatch the same batch.

### 3.3 Geospatial representation, indexing, and anomaly geometry

**Plain-English analogy:** A spatial index is an atlas divided into nested rectangles. The database first opens only the pages near Lahore, then performs precise geometry on the small candidate set instead of measuring every point on Earth.

#### Coordinate correctness

- Raw GPS normally arrives as longitude/latitude in World Geodetic System 1984 (`EPSG:4326`). Degrees are angular units, not meters.
- PostgreSQL/PostGIS `geography` is convenient for meter-based distances over the Earth; `geometry` is faster and richer for planar operations when a suitable projected coordinate reference system is chosen.
- Buffering a route by “300 meters” must not mean buffering `EPSG:4326` by `300` degrees. Transform to a verified local metric projection suitable for Lahore—potentially WGS 84 / UTM zone 43N (`EPSG:32643`)—or use a carefully tested geography operation.
- Store route polylines as `LINESTRING`/`MULTILINESTRING`, pickup/drop-off as points, and retain route/version provenance.

#### Broad phase and narrow phase

A Generalized Search Tree (GiST) index uses bounding boxes for a cheap broad-phase search. It does not prove exact distance or intersection. The database then runs an exact predicate on candidates.

Prefer an index-aware predicate such as:

```sql
ST_DWithin(driver_location, pickup_point, radius_meters)
```

rather than computing `ST_Distance(...) < radius` for every row. A typical query cost is approximately `O(log N + k)` for index traversal plus exact checks over `k` candidates, though real R-tree behavior depends on overlap and data distribution.

#### Redis geospatial limits

Redis `GEOADD`/`GEOSEARCH` can maintain ephemeral current positions, but it is not the durable trip history or the authority for assignments. It stores points, not full route-corridor topology, and Pub/Sub has no durable replay. For an FYP-scale pilot, PostgreSQL may already be sufficient for durable state; Redis should be retained only if live fan-out and ephemeral position lookups demonstrate a need.

#### Map matching and external APIs

Google Roads `snapToRoads` can improve visualization, but it introduces network latency, quotas/cost, vendor dependency, and location-data disclosure. It cannot be on the critical safety path without a fallback. The baseline anomaly detector should accept raw validated GPS with accuracy-aware thresholds; road snapping can be an enhancement or offline comparison.

#### Robust deterministic anomaly baseline

A defensible baseline uses:

1. reject impossible or malformed samples;
2. retain reported horizontal accuracy;
3. order by device event time and sequence number;
4. compute distance from the planned route/corridor;
5. enter `SUSPECTED` only when outside by more than corridor radius plus uncertainty;
6. require elapsed event-time persistence, for example 45 seconds, not “three pings”;
7. clear only after sustained re-entry using a smaller inner threshold (hysteresis);
8. classify stationary behavior using a time window and displacement, not exact `speed == 0`;
9. show evidence and uncertainty to the dispatcher.

Fréchet distance compares whole curves and is useful for post-trip route similarity, but per-ping corridor distance is simpler and cheaper for live detection. Claiming `<10 ms` or `95% accuracy` is **E3** until measured on representative hardware and labeled scenarios.

### 3.4 Matching, assignment, and optimization complexity

#### Separate feasibility from preference

Let rider occurrence `r` and driver/vehicle occurrence `d` be feasible only if:

```text
verified(d)
AND available_window(d) overlaps requested_window(r)
AND remaining_capacity(d) >= seats(r)
AND route_detour(r, d) <= configured_limit
AND all explicit safety/eligibility policies hold
AND neither account nor vehicle is suspended
```

Only then compute a preference score. A high rating must never compensate for insufficient seats or failed verification.

#### Complexity reality

- Candidate lookup with temporal and spatial indexes: approximately `O(log D + k)` per rider, where `D` is drivers and `k` is the returned candidate count.
- Deterministic feature scoring: `O(kf)` for `f` features, effectively `O(k)` when `f` is fixed.
- Sorting candidates: `O(k log k)`.
- Simple one-to-one global assignment can use the Hungarian algorithm in `O(n³)`.
- Capacitated pickup-and-delivery with time windows, route order, detour, and grouping is a Vehicle Routing Problem variant and is NP-hard. Exact search grows exponentially in the worst case.
- A genetic algorithm with population `P`, generations `G`, `N` rider genes, and fitness cost `C_f` costs roughly `O(G × P × (N + C_f))`. If route simulation in fitness is `O(N²)`, that term dominates.

#### Genetic representation concern

The proposed chromosome assigns one driver ID to each rider. That represents membership but not pickup order, route construction, separate ride legs, or time-window scheduling. Two-point crossover and swap mutation can also create capacity and eligibility violations. Repair functions or feasibility-preserving operators are therefore not optional. The claim that this encoding avoids combinatorial explosion is **E3**; it changes the search representation but does not remove NP-hardness.

#### Baseline versus experiment

| Capability | Operational baseline | Experimental AI/research track |
|---|---|---|
| Candidate generation | PostGIS/SQL hard filters over verification, time, route radius, and capacity. | Learned retrieval is out of scope. |
| Driver ranking | Explainable weighted rule score with normalized features and recorded reasons. | Logistic regression and random forest in shadow mode, then limited advisory ranking if validated. |
| Seat assignment | Transactional greedy assignment with deterministic tie-breakers and a bounded backup list. | Compare against Hungarian/min-cost-flow for simplified cases or DEAP for small grouped cases. |
| Carpool grouping | Small candidate groups, explicit capacity/time/detour checks, deterministic insertion heuristic. | Nightly genetic algorithm benchmarked against the heuristic on identical instances. |
| Safety eligibility | Database-enforced predicate and authorization policy. | Never learned and never softened. |
| Anomaly detection | Accuracy-aware corridor, duration, stop, and hysteresis rules. | Offline curve-similarity or learned anomaly comparison only. |
| ETA buffer | Historical empirical travel-time quantile by route/time bucket plus conservative fallback. | Quantile regression or other predictive model after real data exists. |
| Cancellation risk | Reminder to every relevant user; backup process based on explicit non-confirmation. | Calibrated probability used only to prioritize reminders/standby preparation. |

This separation guarantees a demonstrable product even if experimental models fail to outperform simple rules.

### 3.5 Concurrency and distributed-state invariants

**Plain-English analogy:** The last seat is a single airplane boarding pass. Two ticket agents may click at the same time, but the database must print only one valid pass.

#### Invariants enforced by database constraints and transactions

1. `0 <= active_seats <= vehicle_capacity` for each dated group.
2. One active seat reservation per `(daily_ride_instance_id, rider_id)`.
3. One active assignment per `daily_ride_instance_id`.
4. One materialized occurrence per `(subscription_id, service_date, leg)`.
5. A women-only or other consent-based eligibility policy is satisfied by every active group member and assigned driver.
6. A completed/cancelled/skipped ride cannot accept a new active assignment.
7. Fare acceptance references the latest bidding-session version.
8. Every command with external retry potential has a scoped idempotency key.
9. Notification dispatch cannot occur before the corresponding state commit.
10. Late telemetry may enrich history but cannot move the live vehicle cursor backward.

#### Mechanisms

- Use `SELECT ... FOR UPDATE` on the capacity-owning row for low-contention last-seat operations, plus database check/unique constraints as the final defense.
- Use optimistic versions for workflows commonly edited from stale mobile screens, such as bids and subscription settings.
- Write state and an outbox event in one transaction; a worker later sends FCM/WebSocket/SMS. This avoids “notification sent, transaction rolled back.”
- Consumers deduplicate by event ID. “Exactly once” delivery across database, Redis, FCM, and mobile devices is unrealistic; implement at-least-once delivery with idempotent effects.
- Use timeouts and deterministic lock order to reduce deadlocks.
- A batch optimizer works on a snapshot and commits only if assignment versions still match; otherwise it recomputes or skips conflicted rows.

### 3.6 Telemetry and observability semantics

A telemetry sample needs more than latitude and longitude:

```text
sample_id, ride_id, driver_id, device_id,
device_sequence, event_time, received_at,
latitude, longitude, horizontal_accuracy_m,
speed_mps, heading_deg, source, app_version
```

#### Event-time rules

- `event_time` says when the device observed the location; `received_at` says when the server saw it.
- Accept bounded out-of-order history, but update the current-location view only when `(event_time, sequence)` is newer.
- Do not trust client timestamps without bounds; record clock offset indicators and reject implausible future/ancient values.
- GPS cadence is adaptive. Safety windows must use elapsed event time, not sample count.
- A WebSocket disconnect does not mean the driver stopped. Connection state and physical movement are different facts.
- Heartbeats prove a connection is responsive, not that GPS is accurate or that a human is safe.

#### Storage and fan-out

At 10 active vehicles and one sample every 3 seconds, ingress is only about 3.3 samples/s. Even 100 vehicles at one sample/s is 100 samples/s—manageable for a carefully indexed single system. “Thousands of devices” should not drive the initial architecture.

Use separate representations:

- **Ephemeral live cursor:** newest accepted position per active trip, short time-to-live.
- **Durable telemetry history:** append-only samples or downsampled points needed for replay/evaluation.
- **Derived events:** route excursion, prolonged stop, connectivity loss, or SOS.
- **Operational metrics:** ingestion rate, rejected/duplicate/out-of-order counts, sample age, anomaly processing latency, active sockets, notification outcomes.

Structured logs should carry correlation ID, ride ID, assignment ID, and model version where relevant, but must not print tokens, CNIC values, full document URLs, or unnecessary precise coordinates.

### 3.7 Machine-learning validation, calibration, and scientific claims

#### Cold start

Synthetic data can verify that a pipeline executes and that metrics are computed. It cannot prove how real Lahore commuters cancel, accept, drive, or respond to weather. Models trained and tested on the same simulator learn the simulator’s assumptions. Any real-world performance claim from synthetic-only data is **E3 UNKNOWN**.

#### Data splits

A random row-level 80/20 split can leak the same rider, route, driver, or adjacent day into training and test sets. Prefer:

- a time-based holdout representing future operation;
- grouped splitting by rider/driver where the intended claim is generalization to unseen people;
- no fitting of encoders, imputers, calibration, or thresholds on the final test set;
- a final untouched test set and confidence intervals, not a single score.

#### Metrics by purpose

| Model/task | Required evidence | Why |
|---|---|---|
| Driver success ranking | Precision/recall or ranking metrics tied to a defined label; subgroup slices; calibration if interpreted probabilistically. | Feature importance is not causal explanation and can be unstable. |
| Cancellation/no-show | Precision-recall area under curve for imbalance, recall at the intervention budget, Brier score, reliability diagram, expected calibration error. | Receiver operating characteristic area can look strong on rare events while operational precision remains poor. |
| ETA buffer | Median/quantile absolute error, empirical on-time coverage, interval width, route/time slices. | `μ + 1.65σ` gives a one-sided 95th percentile only under assumptions such as approximate normality and stable distribution. |
| Anomaly detection | Event-level sensitivity, false alarms per trip-hour, detection delay, and scenario-specific confusion matrix. | Per-point “accuracy” is dominated by normal points and hides alert fatigue. |
| Genetic optimization | Feasibility rate, objective components, runtime distribution, convergence, and comparison with deterministic baselines on identical seeds. | A visually improving fitness curve does not prove operational superiority. |

#### Calibration and thresholding

A classifier can rank examples well but output poor probabilities. Calibration asks whether cases predicted at `0.70` fail about 70% of the time. Logistic/Platt calibration or isotonic regression must be fitted inside a validation process, not on the final test data. Threshold `0.65` is not self-justifying: choose a threshold from the cost of false alarms, missed cancellations, notification burden, and backup-driver disruption.

The proposed blend

```text
FinalScore = α(N) × RuleScore + (1 - α(N)) × MLScore
```

requires both scores to share a meaningful scale. Sample count `N` alone must not transfer authority to the model. Promotion should require preregistered gates: data quality, out-of-time performance, calibration, subgroup checks, baseline improvement, rollback capability, and drift monitoring. Keep a deterministic floor, but do not assume `15%` is the correct floor without evaluation.

#### Fairness and sensitive features

Ratings, punctuality, neighborhood, university affiliation, and cancellation history can proxy socioeconomic or gender attributes. Report performance and error rates across relevant consented groups, constrain who can inspect subgroup data, and avoid feeding protected characteristics into a general quality score merely because they are available. Safety eligibility and user-selected matching preferences belong in deterministic policy, not learned ranking.

### 3.8 Security and privacy

#### High-impact data

SmartRide proposes continuous location, home/route patterns, phone numbers, university identity, gender-related preferences, CNIC/license images, live-share links, ratings, and payment records. The combination is more sensitive than any field alone.

#### Security invariants

- Authorization is checked on every object access; knowing a ride/document ID never grants access.
- Mobile access and refresh tokens are stored using platform secure storage, but rooted/jailbroken-device resistance is not absolute.
- Web sessions use `Secure`, `HttpOnly`, appropriately scoped cookies and Cross-Site Request Forgery (CSRF) defenses; `SameSite` is useful but not a complete authorization model.
- WebSocket authentication expires and is revalidated; subscriptions are authorized per ride/channel.
- Passwords, one-time-password codes, tokens, and signatures use established cryptographic libraries and constant-time comparison where applicable.
- Uploads use content/type/size limits, malware controls where feasible, randomized keys, private buckets, and short-lived pre-signed URLs.
- CNIC/license access is restricted to verification roles, audited, encrypted in transit and at rest, and deleted under a documented retention schedule.
- Live-share links are high-entropy, short-lived, revocable, limited to one active ride, and excluded from analytics/referrer leakage.
- Exact home coordinates are not shown to unrelated users; expose only the minimum pickup information at the proper lifecycle stage.
- GPS samples are checked for impossible jumps and replay; they are still not proof against a determined spoofing attacker.
- OTP, bidding, telemetry, login, and upload endpoints have separate rate limits and abuse monitoring.

#### Privacy-by-design boundaries

- Collect verification documents only if the team can actually secure, review, and delete them. For an FYP demo, synthetic/redacted documents are safer than real CNIC data.
- Retain raw high-frequency telemetry only as long as required for active safety handling and a clearly defined evaluation window; downsample or delete afterward.
- Separate consent for recurring scheduling, continuous background location, women-only matching preferences, research/model training, and guardian live sharing.
- Avoid claiming “100% verified female” or “100% positive perception.” Verification has false acceptance/rejection risk, and perception is an empirical user-research result.
- Gender-based matching requires human, institutional, ethical, and potentially legal review. The technical design must implement user consent and restricted visibility without turning sensitive identity data into a public badge database.

### 3.9 Reliability and graceful degradation

| Dependency/failure | Baseline behavior |
|---|---|
| Mobile network drops | Queue idempotent critical commands locally with bounded storage; show pending state; preserve event time; retry with exponential backoff and jitter. |
| WebSocket disconnects | Fall back to REST refresh/FCM where appropriate; reconnect with backoff; do not infer trip state solely from socket presence. |
| FCM/SMS delayed or dropped | Durable in-app state remains authoritative; reminders are retried within a deadline; operations portal shows delivery status. |
| Redis unavailable | Durable assignments and subscriptions remain in PostgreSQL; live fan-out may degrade to polling or single-process delivery. |
| Google Roads/Maps unavailable | Use stored route geometry/raw GPS uncertainty; show reduced map/snap quality; do not disable core scheduling. |
| Optimizer exceeds deadline | Cancel it and use the deterministic feasible baseline; never delay tomorrow’s roster indefinitely. |
| Model missing/drifted | Return to rule score; record the fallback reason; no hard constraint depends on model availability. |
| Duplicate request/event | Return the existing result through idempotency key/event ID. |
| Worker crashes after commit | Transactional outbox allows unsent notifications/jobs to resume. |
| Database backup exists but restore fails | Treat backup as unproven; perform a scripted restore rehearsal before the defense. |
| Device sends stale GPS | Keep for bounded history if valid, but do not replace the current live cursor or trigger a retroactive live alert without explicit semantics. |

#### Backpressure

If telemetry arrives faster than it can be processed, unbounded queues will consume memory. Cap per-connection and worker queues, coalesce superseded live-position updates, preserve safety-critical events, and expose queue age. The physical analogy is a dishwasher asking waiters to stop sending plates when the rack is full; ignoring the signal causes breakage rather than greater throughput.

### 3.10 Maintenance boundaries and two-person ownership

Use a modular monolith with clear ports rather than microservices:

```text
auth_identity
verification
subscriptions_recurrence
availability_matching
carpool_capacity
bidding_fares
trips_telemetry
safety_incidents
notifications
experiments_ml
```

- Domain modules own their tables and invariants; cross-module access uses application services/interfaces rather than arbitrary ORM joins from presentation code.
- `experiments_ml` depends on exported, versioned feature/event contracts. Core booking and safety modules do not depend on model availability.
- Web and mobile consume one versioned API/error contract.
- External providers—maps, FCM, SMS, object storage—sit behind narrow adapters so demo substitutes and failure tests are possible.
- Keep one relational source of truth. Redis is a cache/broker, not a second authority.
- Prefer one deployable backend plus, if needed, one worker process from the same repository/image. Separate services are justified only by measured isolation needs.
- Feature flags distinguish baseline from experiments and allow instant rollback.

---

## 4. Cross-domain intersections and system collisions

| Intersection | Failure mode | Required defense |
|---|---|---|
| Recurrence × concurrency | Two schedulers materialize or notify the same daily ride. | Unique occurrence key, scheduler lease, idempotent outbox. |
| Geospatial × privacy | Exact home/route data leaks through APIs, logs, map links, or model exports. | Field-level minimization, access control, coarse views, log redaction, retention. |
| Telemetry × temporal semantics | Late samples regress vehicle location or create false deviation alerts. | Event/receipt time separation, sequence numbers, watermarks, live-cursor monotonicity. |
| Matching × safety | A soft score outweighs a hard eligibility constraint. | Feasibility filter by construction; database/policy checks at commit. |
| Optimization × concurrency | Nightly plan overwrites a user’s late skip or manual dispatcher reassignment. | Snapshot/version checks and conflict-aware commit. |
| ML × operations | Poorly calibrated `0.65` risk scores over-alert backups and erode trust. | Shadow mode, calibration, cost-based threshold, intervention budget. |
| Offline queue × state machine | A delayed `ARRIVED` command is replayed after a trip is cancelled. | Server validates current version/state and rejects stale transitions safely. |
| Notifications × transactions | User receives an assignment that rolled back. | Transactional outbox after durable commit. |
| Redis Pub/Sub × reliability | Disconnected clients miss safety events because Pub/Sub has no replay. | Durable incident/event state and resume/poll path. |
| UI speed × truth | Optimistic “confirmed” state is shown before server durability. | Distinguish pending from confirmed; reconcile by command ID. |
| External road snapping × safety | API outage or quota prevents anomaly processing. | Accuracy-aware local corridor fallback. |
| Ratings × fairness | Sparse or biased ratings suppress certain riders/drivers. | Minimum evidence thresholds, uncertainty, appeals, and no hard exclusion from vanity scores. |

---

## 5. Concept evolution timeline

| Level | Initial mental model | More accurate SmartRide model |
|---|---|---|
| **Beginner** | “A monthly booking is one database row, and AI finds a driver.” | A schedule template creates many dated rides. Rules first remove impossible drivers; ranking selects among feasible ones. |
| **Intermediate** | “Async and WebSockets make everything real time.” | Async multiplexes waiting I/O; CPU-heavy optimization can still freeze an event loop, and sockets can disconnect or deliver late data. |
| **Advanced** | “PostGIS/Redis/Celery solve scale.” | Every component has semantics and failure modes. GiST narrows candidates, Redis is ephemeral, and queues require idempotency/backpressure. |
| **Staff/Principal** | “Maximize model accuracy and optimizer fitness.” | Optimize the whole socio-technical system: invariant preservation, calibration, false-alarm cost, privacy, rollback, operational simplicity, and team capacity. |

---

## 6. Technical vocabulary

| Term | Meaning in SmartRide |
|---|---|
| **ACID** | Atomicity, Consistency, Isolation, Durability: database transaction properties protecting seats, assignments, and ledger facts. |
| **Calibration** | Agreement between predicted probabilities and observed frequencies. |
| **CSRF** | Cross-Site Request Forgery: tricking a browser into sending an authenticated unwanted request. |
| **FCM** | Firebase Cloud Messaging: best-effort push notification delivery, not the source of truth. |
| **Fréchet distance** | A curve-to-curve distance sensitive to ordering, often explained by a person and dog walking along two paths. |
| **GiST** | Generalized Search Tree: PostgreSQL index framework used by PostGIS for spatial broad-phase filtering. |
| **Hysteresis** | Different enter/exit thresholds preventing noisy state flapping near a boundary. |
| **Idempotency** | Repeating the same command has the same intended effect as applying it once. |
| **JWT** | JSON Web Token: a signed claims container; signing does not encrypt its contents. |
| **NP-hard** | A problem class for which no polynomial-time exact algorithm is known; vehicle-routing variants grow combinatorially. |
| **Outbox pattern** | State change and pending event are committed together, then delivered asynchronously. |
| **PostGIS** | PostgreSQL extension providing spatial types, indexes, and predicates. |
| **PR-AUC** | Area under the precision-recall curve, useful for rare positive events such as no-shows/anomalies. |
| **RBAC** | Role-Based Access Control: permissions assigned through roles such as dispatcher or verification reviewer. |
| **Spatial reference identifier** | Code describing the coordinate reference system, such as `EPSG:4326`. |
| **Telemetry** | Time-stamped observations about a running trip/device, including provenance and uncertainty. |
| **Time window** | Allowed interval for pickup/service; overlap should be computed as intervals, not matching text times. |
| **Transactional lock** | Database mechanism serializing conflicting changes, such as claims on the last seat. |
| **WebSocket** | Persistent full-duplex connection; low latency does not imply durable delivery. |
| **WGS 84** | Global latitude/longitude reference system commonly used by GPS. |

---

## 7. Catastrophic “what if” scenarios

### Scenario 1: Double-booked last seat

- **What breaks:** Two requests read one remaining seat and both confirm.
- **Root principle:** A check followed by an update is not atomic under concurrency.
- **Defense:** Lock the capacity row or atomically update with a capacity predicate; enforce unique reservations and capacity checks in the same transaction.

### Scenario 2: False SOS storm from cadence mismatch

- **What breaks:** “Three outside pings” triggers after 9 seconds while the design assumes 45 seconds, flooding dispatchers with false alarms.
- **Root principle:** Sample count is not elapsed time when sampling is adaptive.
- **Defense:** Event-time duration, GPS-accuracy margin, hysteresis, known-stop logic, and alert-rate monitoring.

### Scenario 3: Nightly optimizer overwrites a skip

- **What breaks:** The optimizer snapshots at 20:00; a rider skips at 21:30; the stale plan commits later and sends a driver.
- **Root principle:** Long-running computation races with mutable operational state.
- **Defense:** Final run after cutoff, snapshot versioning, compare-and-swap commit, and conflict reconciliation.

### Scenario 4: Synthetic model appears excellent and fails live

- **What breaks:** A random-forest no-show model scores highly on simulator data but over-alerts real students and wastes backup-driver time.
- **Root principle:** Synthetic train/test data share assumptions and do not establish external validity.
- **Defense:** Shadow predictions on real consented beta data, temporal/grouped holdout, calibration, confidence intervals, and deterministic fallback.

### Scenario 5: Live-share token leaks

- **What breaks:** A guardian URL appears in browser history, analytics, screenshots, or referrer headers and exposes a rider’s real-time route.
- **Root principle:** A bearer link grants access to anyone who possesses it.
- **Defense:** High-entropy short-lived token, no third-party scripts, restrictive referrer policy, one-ride scope, revocation, and access logging.

### Scenario 6: Notification sent for rolled-back assignment

- **What breaks:** FCM is sent before commit; database transaction fails; rider and driver see an assignment that does not exist.
- **Root principle:** External side effects cannot be atomically rolled back with a relational transaction.
- **Defense:** Transactional outbox and idempotent notification worker.

### Scenario 7: Redis or network outage erases “real-time” safety context

- **What breaks:** Pub/Sub messages disappear and dashboards show stale positions without an explicit stale indicator.
- **Root principle:** Ephemeral messaging has no durable replay, and absence of updates is ambiguous.
- **Defense:** Durable incident state, last-observed timestamp, stale-state UI, polling/reconnect fallback, and a defined degraded mode.

### Scenario 8: Identity-document exposure

- **What breaks:** A predictable object key or overbroad pre-signed URL exposes CNIC/license scans.
- **Root principle:** Object storage privacy depends on authorization and key/token handling, not obscurity.
- **Defense:** Private bucket, randomized keys, server-side authorization before short-lived URL creation, role isolation, audit logs, redaction, and deletion policy.

---

## 8. Asymptotic complexity and resource budget

| Operation | Expected complexity | FYP implication |
|---|---|---|
| Generate `h` days of occurrences for `S` subscriptions | `O(S × h)` time/space worst case | Keep `h` bounded; unique key makes reruns safe. |
| Find drivers within radius | Approx. `O(log D + k)` with healthy GiST selectivity | Measure with realistic Lahore distributions; index presence alone does not guarantee `<10 ms`. |
| Score `k` candidates with `f` fixed features | `O(kf) ≈ O(k)` | Cheap and explainable. |
| Sort candidates | `O(k log k)` | Fine for tens/hundreds of candidates. |
| Greedy assignment for `R` rides | Roughly `O(R × (lookup + k log k))` | Strong baseline for pilot scale. |
| Hungarian assignment | `O(n³)` | Useful only for a simplified one-to-one cost matrix. |
| Full capacitated route grouping | NP-hard | Use bounded heuristics; do not promise global optimality. |
| GA | `O(G × P × fitness_cost)` | Benchmark runtime distribution and feasibility, not one laptop claim. |
| Per-ping route distance with indexed/prepared route | Typically near constant for one active route but geometry-dependent | Keep geometry complexity bounded/simplified. |
| Web table without virtualization | `O(N)` mounted rows | Server pagination and virtualization avoid browser memory/layout growth. |
| Telemetry storage | `O(V × rate × duration)` | At 10 vehicles and 3 s cadence: 288,000 points/day before downsampling. Retention matters more than ingress scale. |

### Concrete pilot budget

A defensible two-person FYP target is:

- 20–50 test users;
- 5–10 active vehicles;
- one campus/corridor family in Lahore;
- one outbound and one return leg per day;
- 7–14 day materialization horizon;
- adaptive 3–10 second telemetry only during active test trips;
- one Linux host or local Docker Compose environment;
- PostgreSQL/PostGIS as the authority;
- Redis/worker only if needed by demonstrated live fan-out or scheduled-job reliability;
- small, bounded optimization instances with reproducible seeds.

This scale is sufficient to demonstrate correctness and research methodology. Claims about thousands of sockets, city-wide availability, 100% address accuracy, sub-50 ms end-to-end latency, or production-grade emergency dispatch remain **E3** until measured and operationally supported.

---

## 9. Hardware and operating-system synergies

- FastAPI’s asynchronous event loop is effective for waiting on sockets/database I/O. Genetic optimization, large geometry operations, model training, and heavy serialization are CPU-bound and must run outside the API event-loop thread.
- Each WebSocket consumes a socket/file descriptor, kernel buffers, application state, heartbeat work, and load-balancer capacity. “Persistent” does not mean free.
- PostgreSQL transactions become durable according to its write-ahead log and configured flush behavior; application success should follow commit acknowledgment.
- Spatial indexes reduce disk pages and CPU work by narrowing candidate geometry. Poorly selective bounding boxes still produce many exact checks.
- High-frequency append-only telemetry favors batching and sequential writes. Excess indexes multiply write amplification.
- Mobile foreground GPS keeps radios and sensors active. Adaptive sampling reduces battery use, but the claimed percentage savings must be measured on target devices.
- Android/iOS background execution and high-priority push behavior are controlled by platform policies. A foreground service improves continuity on Android but does not “guarantee” delivery or survival under every device/vendor policy.
- Browser map rendering should update GPU-backed layers/source data rather than create one Document Object Model node per point. Even then, data transfer and JavaScript processing require throttling/coalescing.

---

## 10. Ten-point concept grill self-audit

- [x] **Dual audience:** plain-language analogies plus rigorous invariants and complexity.
- [x] **Acronyms explained:** core acronyms are expanded on first use or in the glossary.
- [x] **Physical grounding:** calendar stamp, atlas, boarding pass, and backpressure analogies connect abstractions to physical systems.
- [x] **Repository anchors:** all seven scoped Genesis files, proposal, ADR index, manifest, policy, and skill are named. AST symbols are correctly marked `UNKNOWN` because no implementation/graph evidence is available.
- [x] **Five-tier trace:** product through hardware trace is included.
- [x] **Asymptotic analysis:** recurrence, indexing, matching, assignment, optimization, telemetry, and rendering are analyzed.
- [x] **Cross-domain matrix:** temporal, concurrency, geospatial, ML, privacy, and reliability collisions are included.
- [x] **Concept evolution:** beginner through Staff/Principal mental models are included.
- [x] **Four or more failure scenarios:** eight scenarios include root principles and defenses.
- [x] **No implementation/testing overreach:** no product code or Genesis file was edited; no implementation tests were run. Repository policy validation passed before artifact creation.

### Evidence-quality self-check

- Performance and accuracy targets are not presented as achieved.
- Draft/proposed decisions are not presented as accepted.
- GrapeRoot and image-only figure semantics are not fabricated.
- Synthetic-data validation is not presented as real-world evidence.
- Operational baseline and experimental AI are explicitly separated.

---

## 11. Authoritative further reading

These are recommended primary references for later design/verification; they were not used as repository evidence in this review.

- PostgreSQL transaction isolation: <https://www.postgresql.org/docs/current/transaction-iso.html>
- PostgreSQL explicit locking: <https://www.postgresql.org/docs/current/explicit-locking.html>
- PostGIS `ST_DWithin`: <https://postgis.net/docs/ST_DWithin.html>
- PostGIS spatial indexes: <https://postgis.net/workshops/postgis-intro/indexing.html>
- RFC 5545, Internet Calendaring and Scheduling Core Object Specification: <https://www.rfc-editor.org/rfc/rfc5545>
- RFC 3339, date and time on the Internet: <https://www.rfc-editor.org/rfc/rfc3339>
- RFC 6455, WebSocket Protocol: <https://www.rfc-editor.org/rfc/rfc6455>
- OWASP Application Security Verification Standard: <https://owasp.org/www-project-application-security-verification-standard/>
- NIST Privacy Framework: <https://www.nist.gov/privacy-framework>
- Brier, “Verification of Forecasts Expressed in Terms of Probability” (1950).
- Niculescu-Mizil and Caruana, “Predicting Good Probabilities With Supervised Learning” (2005).
- Lundberg et al., “From Local Explanations to Global Understanding with Explainable AI for Trees” (2020), with the caveat that explanation is not causality.
- Alonso-Mora et al., “On-demand high-capacity ride-sharing via dynamic trip-vehicle assignment” (2017).
- Cormen, Leiserson, Rivest, and Stein, *Introduction to Algorithms*, for graph, matching, indexing, and complexity foundations.

The proposal’s literature list should be independently audited before academic submission: several cited titles do not visibly correspond to the surrounding Uber/Careem/inDrive claims, so citation-to-claim support is **E3 UNKNOWN**.

---

## 12. Conclusion and handover boundaries

### Operational baseline required for a credible FYP

1. One Flutter application with rider/driver role switching.
2. FastAPI modular monolith and PostgreSQL/PostGIS source of truth.
3. Identity/role authorization and a safe demo verification process using synthetic or redacted documents.
4. Recurring subscription templates, dated occurrence materialization, skips, confirmations, and exam-time exceptions.
5. Deterministic hard filters and explainable rule-based driver ranking.
6. Transaction-safe capacity, assignment, bidding, and reassignment workflows.
7. Basic live trip telemetry with event-time semantics, adaptive cadence, stale indicators, and rule-based corridor alerts.
8. Minimal dispatcher portal for verification, active trips, alert acknowledgment, and audit history.
9. Durable notification state with idempotent retries; notifications never replace database truth.
10. Reproducible tests/demonstrations around state machines, race conditions, recurrence, geometry, offline retries, and degraded dependencies.

### Experimental AI track

- Logistic-regression baseline and random forest for driver/no-show scoring in shadow mode.
- Calibration and threshold study on consented beta data.
- Empirical ETA quantiles first; predictive ETA only if it improves held-out coverage/error.
- DEAP genetic optimization compared with a deterministic feasible heuristic on bounded scenarios.
- Curve-based or learned anomaly methods evaluated offline against the transparent corridor baseline.

### Explicitly defer or reduce

- City-wide commercial ride-hailing scale.
- Claims of thousands of concurrent devices.
- Real payment escrow or broad wallet integrations; use a simulated ledger unless institutional/legal support exists.
- Production emergency-dispatch guarantees or automatic police integration.
- Real CNIC retention unless a formal security/privacy process is approved.
- Multiple backend languages, microservices, Kubernetes, custom navigation, and simultaneous Firebase/MongoDB/PostgreSQL persistence.
- Automatic model authority based only on sample count.
- Any claim of 95% safety accuracy, sub-10 ms spatial queries, sub-50 ms end-to-end alerts, 65% battery savings, or 40% GA convergence improvement until a reproducible experiment demonstrates it.

### Final engineering judgment

The strongest SmartRide thesis is not “AI everywhere.” It is **a correct recurring-ride system with auditable constraints and a disciplined experimental layer**. Build the deterministic system so it is useful, safe, and demonstrable by itself. Then evaluate whether each model or optimizer adds measurable value over that baseline. This boundary protects users, improves scientific validity, and keeps the project achievable for two students.
