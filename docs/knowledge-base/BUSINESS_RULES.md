# Business Rules

Tags and source codes: [README.md](README.md).

## 1. Subscriptions

| Rule | Tag | Source |
|---|---|---|
| Weekly or monthly; rider picks weekdays | [D][G] | PROP; Genesis Q3.3 |
| Morning and evening times; start and end dates; one-tap exclude weekends | [G] | Q2.15 |
| Daily ride instances unique per (subscription, service date, leg), so generation is idempotent | [A] | DDR-0001 |
| Pickup suggested at a main-road corner within 200 m walking | [G] | Q3.11 |
| Exam Mode shifts times temporarily (2 weeks) without cancelling | [G] | Q3.18 |
| Geometry outside served Lahore corridors is rejected | [D] | FINAL UC03 |

## 2. Daily cycle

| Step | Rule | Tag |
|---|---|---|
| 20:00 | Push with Confirm and Skip actions; advisory provisional match | [A] time, [G] actions (D10) |
| 22:00 | Lock. **Silence = confirmed**, backstopped by the no-show model | [A] / [G] |
| 22:15 | Binding optimisation | [A] |
| by 22:30 | Assignment notifications | [A] |
| Skip | No penalty; subscription extends one day **or** prorated credit (choice not made) | [G] Q3.8 |
| Skip window | "12 hours before pickup" conflicts with 22:00 (C-04) | [OPEN] |
| Changes between runs | Handled by incremental heuristic matching | [G] domain 04 Q16 |

## 3. Matching and carpooling

| Rule | Tag |
|---|---|
| Hard constraints are predicates, never weights | [A] AIDR-0001 |
| Women-only: any non-matching driver or rider is removed before search | [A] |
| Women-only requests form a separate optimisation pool with female drivers | [G] Q4.17 |
| Male drivers never receive or see women-only requests (database/API level) | [G] Q2.12 |
| Female drivers can choose to see only female riders' requests | [D] PROP objective |
| Pickup more than 1.5 km from the driver's route is excluded | [A] |
| Vehicle capacity never exceeded; driver profile capacity 1–4 in FYP1; fleet text also mentions vans | [A] / [D] |
| Time windows must overlap | [D] PROP |
| Driver sets origin, destination, departure window, detour tolerance (example 15 min / 3 km); over-limit values clamped | [G] Q3.15; [D] UC04 |
| Greedy fallback pairs by spatial proximity along driver routes | [A] |
| Unassignable riders: undefined (B-07) | [OPEN] |

## 4. Driver ranking

- Final score = α·heuristic + (1−α)·ML on 0–100; α = max(0.2, 1 − trips/30) [A].
- Refreshed nightly; live requests read stored values [A].
- Poor behaviour: consistently late riders get lower priority; reckless drivers are suspended [G] Q3.13. No thresholds, appeal or review process [OPEN].

## 5. Ride day

| Rule | Tag |
|---|---|
| 5-minute grace with countdown shown to both; at 5:01 the driver may leave and a no-show is recorded | [G] Q3.12 |
| Consequence of no-show (fee, score, refund) | [OPEN] |
| Rider with P(no-show) ≥ 0.65: reminder at T−60; no reply in 15 min: standby pre-alerted | [G] Q4.10 |
| Driver not started at T−45: alert; T−30: top-3 backups; first acceptor takes that day; T−20: surge broadcast | [G] Q4.11 |

[I] The no-show window (T−60 to T−45) ends exactly when the driver-inactivity ladder begins. One ride state machine must own all these timers.

## 6. Fares and money

Documented:

- Show baseline fuel cost and fair range before bargaining (example "Base 320 PKR, range 380–480") [G] Q3.5.
- Slider with +50, +100, +150 PKR chips; colour gauge: fair, incentive, overpriced [G] Q2.9, Q6.15.
- Bids more than 30% from baseline are flagged for review, not blocked [G] Q1.11.
- Either party may let the baseline stand [D] UC09.
- Agreed fare is immutable after settlement [D] TC-09.
- Simulated wallet and weekly cash-settlement ledger; no bank, gateway or real money [G] D4.
- 95%+ on-time users get fare discounts [G] Q3.19 (amount undefined).

**Not documented anywhere** [OPEN] (B-03): payment deadline (including any 22:00 fare deadline), fare locking, escrow hold and release, driver balance release, campus geofence verification, trip-completion proof, cancellation charges, refunds, disputes, subscription price, billing cycle, carpool fare split, platform fee, negative balance, top-up. These must not be implemented until approved.

The Stitch designs show card charges, weekly auto-billing, a 15% recurring discount and bank deposits. These are design placeholders, not rules.

## 7. Communication and privacy

| Rule | Tag |
|---|---|
| In-app chat with canned replies | [G] D14 |
| Phone number shown only to parties confirmed on that day's ride, after lock, with consent notice, expiring at ride end | [G] A2 |
| Women-only rides never reveal numbers | [G] A2 |
| Co-riders see first name, verified badge, university badge; never CNIC or stored gender | [G] D9 |
| Every admin read of gender or CNIC is logged | [A] DDR-0001; [G] D22 |
| Preferences (chatty/quiet, AC, baggage) visible to co-riders | [G] Q3.10 |

## 8. Safety rules

| Rule | Tag |
|---|---|
| Deviation: outside 300 m corridor continuously for 60 s | [A] |
| Unplanned stop: below 3 km/h for 300 s outside scheduled pickup/dropoff zones | [A] |
| Persist incident before any broadcast | [A] |
| SOS server path needs no further rider action | [A] ADR-0003 |
| SOS trigger: 3-second hold or slide | [G] |
| Anomaly prompt to rider: 30 s to answer "I'm safe" or SOS; silence escalates to dispatcher | [G] Q3.14 |
| Alert states NEW → ACKNOWLEDGED → INVESTIGATING → RESOLVED | [A] ADR-0004 |

## 9. Rate limits

GPS 60/min per driver; bids 10/min per user; OTP 3 per 10 min per number or IP (Genesis Q5.12) [G]. See T-05.

## 10. Data integrity

- Seat changes under row lock in one short transaction [A].
- Capacity and uniqueness constraints in the database [A].
- `sensitive_access_log` is append-only [A].
- Device time and server time are stored separately [A].
- Timestamps UTC, ISO 8601, `TIMESTAMPTZ`; locale `en-PK` [P].

## 11. State machines

Ratified: only the alert queue (section 8). Subscription, daily ride, booking, bidding, reassignment and SOS lifecycles are **undefined** (G-03). The prior genesis review artifact (`SMART-RIDE-GENESIS-REVIEW/cs-concepts.md` §3.1) contains proposed versions that could seed a decision; they have no authority.
