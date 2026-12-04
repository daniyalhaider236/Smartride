# Internal Change Matrix — SMART-RIDE-PROPOSAL-UPDATE

**Selected skills:** concept-to-code-bridge; narrsistic-pluto; codebase-design; cs-domain-learning; testing-verification.  
**Evidence:** Original `P###` indexes are direct body paragraphs; `T2` is the team-activity table. All sources below are ACCEPTED records.  
**Files in scope:** Only the updated DOCX copy and requested reports.

| ID | Location | Existing statement or fragment | Authoritative source | Why change is necessary | Smallest replacement |
|---|---|---|---|---|---|
| C01 | P27 Abstract | maximizing the sharing of the routes in the booking | AIDR-0001 §2.2 | GA objective drifted | minimizing cumulative detour while accounting for cost savings and driver safety ratings |
| C02 | P31 Introduction | Logistic Regression or Random Forests | AIDR-0002 §2.2 | Random Forest is not accepted | Logistic Regression or Gradient Boosting |
| C03 | P40 Objectives | and then switch to the supervised machine-learning approach | AIDR-0002 §2.1 | Accepted scoring remains blended | and then blend it with the supervised machine-learning approach |
| C04 | P42 Objectives | which will maximize the route overlap (groups) | AIDR-0001 §2.2 | Accepted objective is detour/cost/safety | which will minimize cumulative detour while accounting for cost savings and driver safety ratings |
| C05 | P45 Objectives | General anomaly objective only | AIDR-0003 §§2.1–2.3; ADR-0003 §2.3; ADR-0002 §2.3 | Add accepted thresholds and SOS durability/fallback in existing safety objective | Append three concise sentences; no new section/bullet |
| C06 | P63 Architecture | Flutter or React Native; equal platform wording | ADR-0003 §§2.1, 3 | Flutter selected; Android prioritized for trials | Flutter 3.24+ (Dart 3.5+) with Riverpod 2.x; shared codebase, Android-first trials |
| C07 | P64 Architecture | Python or Node.js server | ADR-0001 §§2.1, 3 | Backend and topology selected | Python 3.12 + FastAPI modular monolith |
| C08 | P65 Architecture | Firebase or MongoDB real-time database | ADR-0002 §§2.1–2.2 | Primary database selected | PostgreSQL 16 with PostGIS 3.4 |
| C09 | P68 Algorithms | Rule-Based AI Scoring Mechanism | AIDR-0002 §2 | System is hybrid, not rule-only | Hybrid AI-Driven Scoring Mechanism |
| C10 | P70 Algorithms | Logistic Regression or Random Forest | AIDR-0002 §2.2 | Classifier and calibration drift | calibrated Logistic Regression or Gradient Boosting |
| C11 | P72 Algorithms | weight diminishes with training samples | AIDR-0002 §2.1 | Accepted decay uses completed trips and 0.2 floor | alpha = max(0.2, 1.0 - N_trips/30) wording |
| C12 | P73 Algorithms | maximize route overlap and minimize added distance | AIDR-0001 §2.2 | Objective drift | minimize detour; maximize cost savings and safety ratings |
| C13 | P77 Roadmap | AI matching and fare chat only | ADR-0005 §§2.1–2.2 | Worker and approved schedule absent | Add APScheduler worker, 20:00, 22:00, 22:15 |
| C14 | P86 Success | Functional matching only | AIDR-0002 §2.2 | Accepted calibration benchmark absent | Append Brier Score <0.15 and reliability diagrams |
| C15 | P89 Success | Functional grouping only | AIDR-0001 §2.3 | Accepted empirical comparison absent | Append ≥65% overlap-efficiency improvement and lower mean detour vs greedy |
| C16 | T2 R3 C1 | Firebase/Identity logic | ADR-0001 §2.3 | Authentication contract imprecise | Firebase Phone OTP with FastAPI JWT exchange |
| C17 | T2 R7 C1 | backend micro-services | ADR-0001 §§2, 3 | Contradicts modular monolith | backend modular-monolith modules |
| C18 | T2 R15 C1 | Admin Monitoring Dashboard | ADR-0004 §§2.1–2.3 | Accepted portal stack/role absent | Web Admin & Operations Dispatcher Portal (Vite + React + MapLibre GL JS) |
| C19 | T2 R15 C2 | April 2027 | ADR-0004 §2.4 | Accepted phasing says March 2027 | March 2027 |
| C20 | P110 Tools | Flutter / React Native | ADR-0003 §2.1 | Flutter selected | Flutter 3.24+ (Dart 3.5+) |
| C21 | P111 Tools | Node.js / Python | ADR-0001 §2.1 | FastAPI/Python selected | Python 3.12 + FastAPI |
| C22 | P112 Tools | Dart / JavaScript; frontend/backend languages | ADR-0001 §2.1; ADR-0004 §2.1; ADR-0005 §2.1 | Backend is Python; web admin is TypeScript/React | Dart / Python / TypeScript with existing-style explanatory sentence |
| C23 | P113 Tools | Machine Learning heading; TensorFlow Lite anomaly; generic Scikit-Learn | AIDR-0003 §2; AIDR-0002 §2.2 | Anomaly engine and classifier decisions changed | Geospatial Analysis & Machine Learning; Shapely/PostGIS; calibrated LR/GB |
| C24 | P115 Tools | Roads API enhances anomaly detection | AIDR-0003 §2.2 | Roads snapping is deferred, not hot-path | Deferred background trip-evidence enrichment only |
| C25 | P117 Tools | Firebase / MongoDB real-time database | ADR-0002 §§2.1–2.3 | Database selected; Redis scope must be bounded | PostgreSQL/PostGIS plus two-role Redis sentence |
| C26 | P118 Tools | Google Maps real-time location tracking | `config/project-profile.json` §6; AIDR-0003 §2.2 | Approved external API role is initial route generation | Initial distance, compatibility, and polyline generation |

**Explicitly retained:** Cover and student details; certificates; general problem/scope/related work; comparison table and images; FCM; references; appendices; all styling and structure. Proposed-only payment, survey, and other Genesis additions are excluded.
