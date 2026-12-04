# Open Questions and Risks

Prepared 2026-12-03. Source codes are defined in [README.md](README.md). IDs here are referenced by the other knowledge-base documents.

Every entry is a finding of this audit. The cited text is documented fact; the **Consequence** is analysis.

Severity: **S1** blocks correct implementation or threatens safety. **S2** must be settled before the affected feature is built. **S3** hygiene or documentation defect.

## 1. Blocking decisions (S1)

| ID | Finding | Evidence | Consequence | Decision needed |
|---|---|---|---|---|
| B-01 | **No approved functional specification exists.** The only FDR (FDR-0001) is about design tokens. FR01–FR14 exist only in the final documentation, a derived deliverable dated 2026-11-12 that is not a ratified record. | ADR-INDEX; FINAL ch.2; RECON | There is no authority for functional behaviour. Anything built from FR01–FR14 rests on unratified text, parts of which contradict ratified records (C-01 to C-04). | Ratify a corrected FR set, or name another functional authority. |
| B-02 | **How a ride gets its driver is undefined.** Four mechanisms are described and never composed: hybrid-score assignment to the top driver; nightly GA carpool assignment; rider/driver fare bargaining; rider-initiated seat booking under row lock. | PROP "Operational Logic"; ADR-0005; Genesis Q2.9, Q3.5; DDR-0001 §2.1 | Core data model, API and screens cannot be designed. Bargaining needs a known driver, but the binding driver is known only after 22:15. | Define one booking lifecycle: who chooses, when, and what each mechanism is for. Also: how a non-carpool (solo) ride is assigned, since carpooling is "optional" in PROP. |
| B-03 | **Payment rules are mostly undocumented.** Documented: simulated wallet plus weekly cash-settlement ledger, no real money (Genesis Q3.6 D4); skip returns a day or prorated credit (Q3.8). Not found in any document: a 22:00 fare payment deadline, fare locking, driver balance release, campus geofence verification, cancellation or refund policy, subscription pricing, carpool fare split, no-show charges. | Search of ADRs, genesis, proposal, final doc | The payment rules discussed previously cannot be treated as requirements. A cash ledger and an "escrow" are also different models: cash cannot be held in escrow. | State the money model and approve each rule explicitly, ideally as a new decision record. |
| B-04 | **Zero-action SOS cannot reliably reach emergency contacts.** Contacts who are not app users have no FCM token. Server SMS is conditional on "a free tier exists". The profile lists `TwilioAdapter` (paid) or the on-device intent. | Genesis Q2.11, domain 02 Q11 R2; PROFILE §12; amendment A1 | Mandatory amendment A1 may be unsatisfiable. An incapacitated rider's family may receive nothing. | Choose and fund a server-side channel (SMS gateway, email, app-install requirement), or formally narrow A1. |
| B-05 | **The offline SOS claim is overstated.** An Android SMS intent opens a pre-filled composer; the user must press send. The documents say the dual vector "guarantees distress signalling even without data connectivity". A live tracking URL also needs a token issued before connectivity is lost. | ADR-0003 §2.3; FINAL abstract and UC12 | With no data and an incapacitated rider, no vector fires. The claim should not be made at defense. | Accept the limitation in writing, or adopt a silent-send design and check its Android permission and store-policy cost. Issue the share token at trip start. |
| B-06 | **A 30-second "I'm safe" countdown was moved onto SOS.** Genesis Q3.14 defines it for the **route-deviation prompt**. FR12-03, UC12 and TC-12 attach it to the SOS trigger, and UC11 (anomaly) has no prompt at all. | Genesis Q3.14; FINAL FR12-03, UC11, UC12 | Delays or lets a deliberate SOS be downgraded (a coercion risk), contradicting A1, and drops the rider check-in from anomaly handling. | Confirm: countdown belongs to anomaly prompts; SOS persists and escalates immediately. |
| B-07 | **"No rider left unassigned" cannot be guaranteed.** ADR-0005 guarantees it; AIDR-0001 allows allele `-1` (unassigned). Greedy fallback cannot create seats or eligible women-only drivers. | ADR-0005 §2.3; AIDR-0001 §2.1; VALIDATION item 1 (recorded unresolved) | False promise to riders; no defined behaviour for the infeasible case. | Define an `UNFULFILLED` outcome, rider notification, and refund/credit behaviour. |
| B-08 | **Riders have no documented gender or identity verification.** Document review (FR02) covers drivers only. D12 says university affiliation is proven by a student-ID/CNIC document flow, but no requirement, screen or table covers riders. | FINAL FR02; domain 02 Q13 D12; Genesis Q3.7 | Women-only matching could rest on self-declaration. This defeats the main safety differentiator. | Specify rider verification, who approves it, and behaviour while unverified. |
| B-09 | S2 | **Visual authority: resolved 2026-12-03 by FDR-0002** (light teal riders, dark driver night mode). Still open: Stitch content conflicts (password and social login, USD, miles, US places, 911, cards, bank deposits), and when driver night mode activates. | FDR-0002; STITCH `code.html`; ADR-0001 §2.3 | Stitch screens cannot be copied as drawn. | Correct Stitch content; decide the night-mode trigger. |
| B-10 | **Schedule: a "30% working prototype" is stated as due 14 December** (11 days after this audit). No product code, git repository or tokens file exists, and Task-1.1 is only READY. | FYP1 §8; ROADMAP | The documented vertical slice (login, role switch, map commute picker, live tracking, auth and subscription APIs, WebSocket telemetry, PostGIS with locking, matcher demo) is at high risk. Task order and the 300-line cap add overhead. | Confirm the date and agree a cut-down demo scope. |

## 2. Contradictions between documents

| ID | Sev | Conflict | Authority and status |
|---|---|---|---|
| C-01 | S2 | **GA fitness.** AIDR-0001: minimise detour time minus cost savings minus safety rating, weights summing to 1. Genesis Q4.2: maximise overlap minus detour minus empty seats minus penalty, weights 1.0/0.5/0.2. FYP1 gives 0.45/0.35/0.20. | AIDR-0001 wins. RECON C3 calls the two "sign-equivalent"; **they are not** (different terms). FR06-02 and FINAL appendix A use the lower-authority formula. Actual weights unresolved. |
| C-02 | S2 | **Classifier family.** AIDR-0002 §2.2 ratifies "Regularized Logistic Regression / Gradient Boosting". RECON B2 states Gradient Boosting is not in the ratified record; **that is incorrect**. Genesis D2 and FR04-02 use LR with a Random Forest challenger. | AIDR-0002 wins. Choose the production model and challenger. |
| C-03 | S2 | **Heuristic score inputs.** AIDR-0002: on-time rate, completion rate, verified ratings. Genesis Q4.6 and FR04-01: route overlap 0.40, detour 0.30, rating 0.20, punctuality 0.10. | AIDR-0002 wins on inputs but gives no weights. Unresolved. |
| C-04 | S2 | **Skip deadline.** "Skip up to 12 hours before pickup with zero penalty" versus a 22:00 lock the night before. For an 08:00 pickup, 12 hours is 20:00; for a 16:30 return it is 04:30, after the 22:15 binding run. | D10 (22:00) is ratified in ADR-0005; the 12-hour rule (Genesis Q3.8, FR03-04) is not. Unresolved, especially for return legs. |
| C-05 | S2 | **Deviation trigger.** AIDR-0003: 60 s outside (20 pings at 3 s). Genesis Q4.13: 3 pings / over 45 s. | AIDR-0003 wins: 60 s. Implement on elapsed event time, never ping count (cadence is adaptive). |
| C-06 | S2 | **Score decay.** AIDR-0002: α = max(0.2, 1 − N/30) per driver. Genesis Q4.5: exponential, floor 0.15. | AIDR-0002 wins. |
| C-07 | S3 | **Design tokens.** FDR-0001, Genesis Q6 and STITCH give different palettes and fonts. | Resolved for mobile by FDR-0002; FDR-0001 governs the web admin. Genesis Q6 is superseded. |
| C-08 | S2 | **Redis scope.** ADR-0002: exactly two uses (GPS cursor, rate limiting), yet the same ADR mentions Pub/Sub fanout; Genesis adds token revocation; D11 adds a ping buffer stream. | Needs an ADR amendment listing all Redis uses. |
| C-09 | S2 | **Authentication.** ADR-0001/FR01: phone OTP only. D12 and domain 00: Google Sign-In and email-link fallback. STITCH: password, Google, Apple. | ADR-0001 wins; fallback for failed SMS is unresolved. |
| C-10 | S2 | **Platform parity.** ADR-0003: Android first, iOS best effort. FYP1 §6: "100% cross-platform parity". | ADR-0003 wins; FYP1 claim should be removed. |
| C-11 | S2 | **Team ownership.** PROP assigns DEAP to Umer and anomaly detection to Daniyal; ROADMAP assigns DEAP core (5.1) to Daniyal and several AI tasks differently. | Team to confirm. |
| C-12 | S3 | **Two different "Updated" proposals.** Root copy matches the verified hash `a2d67313…`. `docs/` copy (hash `091dc08d…`) differs and reintroduces Random Forest, "micro-services", "Dart / JavaScript", "Rule-Based AI Scoring", "switch to" ML, a broken parenthetical and a duplicated success criterion; it also adds simulated-escrow and SUS text. | Root copy is the verified one. Do not submit the `docs/` copy. |
| C-13 | S3 | **Roadmap size.** RECON F and FINAL §5.1 say 36 leaf tasks; ROADMAP contains 38. | Fix the generator text. |
| C-14 | S3 | **Genesis traceability numbering** does not match ADR-INDEX; FDR-0002 to FDR-0004 do not exist. | ADR-INDEX wins. |
| C-15 | S3 | **Traceability is mechanical.** FINAL forces FRnn = UCnn = TC-nn. So FR04 (scoring) maps to "Configure Driver Availability", and TC-05 does not test FR05 seat locking. Driver availability has no FR at all. | Re-map requirements, use cases and tests individually. |
| C-16 | S3 | **Anomaly method.** Genesis says corridor plus Fréchet distance; AIDR-0003 specifies corridor and stop rules only. | AIDR-0003 wins; Fréchet is not required. |
| C-17 | S3 | **Error envelope.** Genesis Q5.14 puts `timestamp` inside `error`; ADR-0001 and PROFILE put it in `meta`. Request ID format is `req_…` in one and UUIDv4 in the other. | ADR-0001 wins on shape; ID format open. |
| C-18 | S3 | **GA runtime budget.** Under 2.5 s (Q4.4), under 3.0 s (Q4.15, NFR-01), under 60 s for 500+ pairs (AIDR-0001), 120 s watchdog (ADR-0005). | Watchdog is firm. State the budget with its problem size. |
| C-19 | S3 | **"Zero-cost" versus paid items.** NFR-06 claims free tiers, but the target is a paid VPS, Google Maps APIs and Firebase phone SMS are billing-linked, and Twilio appears in PROFILE. | Confirm the actual budget. |

## 3. Missing specifications

| ID | Sev | Missing |
|---|---|---|
| G-01 | S1 | API contract. Only `POST /api/v1/auth/exchange-firebase-token` is ratified; `POST /api/v1/safety/sos` appears in a diagram and `/ws/driver/track` in FYP1. No OpenAPI file, no WebSocket message schema, no error-code list, no pagination or idempotency rules. |
| G-02 | S1 | Data model. See [DATA_AND_API_SPECIFICATION.md](DATA_AND_API_SPECIFICATION.md) §4: no vehicle-trip entity, no emergency contacts, verification cases, vehicles, availability windows, device tokens, chat, share tokens, skip/exam exceptions or ledger accounts. |
| G-03 | S1 | Ride, assignment, subscription, bidding and incident state machines. None is ratified; only the alert queue states are (ADR-0004). |
| G-04 | S2 | Emergency contacts: add/verify/consent screens, count (3 in Genesis, 2 in STITCH), message content. |
| G-05 | S2 | SOS without an active ride, SOS by a driver, SOS cancellation, duplicate presses, dispatcher staffing, response time, and who responds before the portal exists (March 2027). |
| G-06 | S2 | Live share link: token format, expiry, revocation, hosting of the public web view (the web admin is phased late). |
| G-07 | S2 | In-app chat and tap-to-call (Genesis Q3.16, A2) have no FR, table, API or roadmap task. |
| G-08 | S2 | Roadmap omits tasks for no-show mitigation (FR07), reassignment (FR08), bargaining (FR09-02), ETA and share link (FR10-03), ratings and grace timer (FR14), chat, emergency contacts, rider verification, and the mobile screens for driver onboarding, availability and daily confirm/skip. |
| G-09 | S2 | Fare formula: fuel index source and update, engine displacement (no column), fair-range bounds, solo versus shared pricing. |
| G-10 | S2 | No-show model has no ratified record (AIDR-0002 covers driver scoring and risk). Labels, training data, weather provider unspecified. |
| G-11 | S2 | ETA model: no decision record, segment definition, traffic data source or API. PROP requires a 20% late-arrival reduction. |
| G-12 | S2 | Driver classifier label ("successful match" is not defined) and promotion criteria. "Shadow mode" scores are also described as used for ranking. |
| G-13 | S2 | Privacy: consent, retention, deletion, account closure, location history lifetime, CNIC encryption method, backup encryption. |
| G-14 | S2 | Web admin login: no third party, but no credential method, account provisioning, or reset flow. |
| G-15 | S2 | Reassignment: how "route initiation" is detected, whole-carpool handover, "surge single broadcast", return legs, and no eligible women-only backup. |
| G-16 | S2 | Max detour: 1.5 km hard filter (AIDR-0001), driver tolerance 15 min / 3 km (Genesis Q3.15), 200 m smart corner, 300–500 m walking (ADR-0002). Relationship between them and the system maximum is unstated. |
| G-17 | S3 | Features in Genesis with no FR: ride preferences (Q3.10), CO2 badges and punctuality discounts (Q3.19), 3-slide onboarding, haptics, external navigation handoff (Q2.10). |
| G-18 | S3 | Served-area boundary ("Lahore corridors") and corporate-commuter eligibility. |

## 4. Technical risks

| ID | Sev | Risk | Explanation | Suggested direction (needs approval) |
|---|---|---|---|---|
| T-01 | S1 | **EPSG:3857 is not true metres.** ADR-0002 and AIDR-0003 allow it for the 300 m corridor. | Web Mercator inflates distance by about 1.17 at Lahore's latitude, so a "300 m" buffer is about 256 m on the ground. | Use `geography` or UTM zone 43N (EPSG:32643); amend the ADR wording. |
| T-02 | S2 | **Redis `GEOADD` has no per-member TTL.** | A 30 s expiry on the shared `active_drivers` key either never fires (refreshed by any driver) or removes everyone. Stale drivers would look live. | Per-driver key with TTL, or last-seen sorted set with pruning. |
| T-03 | S1 | **Telemetry durability is contradictory.** No PostgreSQL write per ping (TC-10), batch persist at trip end (sequence diagram), 30 s ephemeral cursor, yet records need `event_time`/`received_at` and anomaly evidence. | Where pings live during a trip is unspecified; a crash loses the trace behind an incident. | Define a durable or buffered store and flush policy. |
| T-04 | S2 | Anomaly timers evaluated "in memory". | A restart resets the 60 s and 300 s windows; multiple API processes would split them. | Persist or rebuild window state; declare single-process. |
| T-05 | S2 | Offline flush of queued pings versus the 60 per minute rate limit. | Replay after a dropout is throttled or rejected, and late points may trigger stale alerts. | Batch upload endpoint with its own limit and late-event rules. |
| T-06 | S2 | Cross-process notification. The worker must reach dispatcher sockets held by the API; D7 makes the Redis backplane optional. Task-3.8 mentions an outbox that no ADR defines. | Alerts or assignment events can be lost or sent for rolled-back data. | Ratify a transactional outbox. |
| T-07 | S2 | GA chromosome encodes membership only, not pickup order, legs or time windows. AIDR-0001's hard-constraint list also omits time windows (PROP requires them). | Feasibility and detour cannot be computed without an ordering step; crossover produces infeasible children. | Specify decoding and repair before coding. |
| T-08 | S1 | **The 65% target may be unattainable.** It is phrased as at least 65% overlap-efficiency improvement **over** the greedy baseline; Genesis Q4.16 reads it as an overlap level. "Overlap efficiency" is undefined. | A ratified, falsifiable success criterion could fail even with a working GA. | Define the metric and baseline with the supervisor now. |
| T-09 | S2 | 95% anomaly "accuracy" on simulated data. | Accuracy hides missed events and false alarms; synthetic tests of a deterministic rule are close to circular. | Report recall, false alarms per trip-hour and detection delay. |
| T-10 | S2 | Calibrated Brier below 0.15 on synthetic data only. | Proves the pipeline, not real behaviour; Brier is trivially low for rare events. | Report against a base-rate baseline; label as synthetic. |
| T-11 | S2 | Seat model naming: `available_seats` in code, `active_seats` in the CHECK. `UNIQUE (ride_instance_id, rider_id)` blocks rebooking after cancellation. | Constraint bugs. | Settle column semantics; partial unique index on active rows. |
| T-12 | S2 | "Database lock trigger" at 22:00 and the 20:00 run coinciding with the 20:00 push; skips racing the 22:15 run. | Stale roster or conflicting writes. | Enforce the deadline server-side and version the roster snapshot. |
| T-13 | S2 | No missed-run handling if the worker is down at 22:15. | Fallback covers a failed GA, not a dead scheduler. | Misfire policy, health alert, manual trigger. |
| T-14 | S2 | FCM and Android background execution are best effort. | Silence = confirmed means an undelivered push yields an unwanted booking. | Track delivery; show in-app state; define dispute rule. |
| T-15 | S2 | Adaptive cadence gives 10 s when stationary; 300 s stop rule must tolerate gaps, traffic jams and GPS speed noise. | False stop alerts in Lahore traffic. | Add accuracy threshold and hysteresis. |

## 5. Security and privacy risks

| ID | Sev | Risk |
|---|---|---|
| S-01 | S1 | Unverified rider gender (B-08). |
| S-02 | S1 | Real CNIC and licence images with no retention or deletion policy. Consider synthetic or redacted documents until one exists. |
| S-03 | S2 | Share links are bearer access to live location; no controls specified. |
| S-04 | S2 | HttpOnly cookies are described as immunity to XSS theft; CSRF defence is unspecified. |
| S-05 | S2 | GPS spoofing, replayed pings and WebSocket channel authorisation are unaddressed. |
| S-06 | S2 | Pre-signed uploads: no content validation or malware handling; PROFILE allows 15 MB and PDF while the app compresses below 500 KB. |
| S-07 | S2 | `sensitive_access_log` columns differ across DDR-0001, Genesis Q5.10, Q1.17 and D22; append-only enforcement must be real database grants. |
| S-08 | S3 | Tap-to-call reveals real numbers; the women-only exclusion must be enforced server-side. |

## 6. Delivery and process risks

| ID | Sev | Risk |
|---|---|---|
| R-01 | S1 | Scope (mobile, backend, worker, web admin, three AI/algorithm tracks, safety, payments) against two developers and May 2027. |
| R-02 | S2 | Proposal Gantt activities dated August to November 2026 show no product code yet. |
| R-03 | S2 | Rule 03 requires 3–5 alternatives per decision record; the ratified records mostly state one choice. Firebase, R2, maps, payments and hosting have no dedicated record. |
| R-04 | S2 | Governance overhead: 5-file / 300-line cap (Task-4.8 puts the whole web admin in 5 files); UI work needs many pre-edit artifacts; `design-system/tokens.json` does not exist. |
| R-05 | S3 | Related-work citations in the proposal do not match its reference list (RECON D1). Examiners may notice. |
| R-06 | S3 | Original proposal `.docx` is missing from the folder although reports say it is preserved. |
| R-07 | S3 | `deliverables/~$…docx` and root `~$…docx` lock files suggest Word was open; no git means no history or recovery. |

## 7. Questions to answer, in order

1. Is the 14 December prototype date real, and what must it show? (B-10)
2. What is the functional authority? (B-01)
3. What is the single booking and assignment lifecycle, including solo rides and bargaining? (B-02)
4. What are the money rules? (B-03)
5. Which login method, and when does driver night mode activate? (C-09, B-09)
6. How do SOS contacts get alerted, and is the offline limitation accepted? (B-04, B-05, B-06)
7. How are riders verified for women-only rides? (B-08)
8. What happens to a rider who cannot be assigned? (B-07)
9. Skip rule for return legs? (C-04)
10. GA objective, weights and the definition of the 65% metric? (C-01, T-08)
