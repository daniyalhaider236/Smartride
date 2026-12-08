# Task-2.6 Fare negotiation and wallet settlement (FR09, UC09, TC-09)

Sources: final documentation FR09-01..03, UC09, activity fig 3.2.10, sequence fig 3.3.9, TC-09; genesis Q1.11
(audit view, >30 % deviation flag), Q2.9 (bottom-sheet slider, +50/+100/+150 PKR chips, Market-Fair range bar),
Q3.5 (transparent baseline: "Base Fuel: 320 PKR | Suggested Fair Range: 380-480 PKR"), Q3.6 Revision D4 (simulated
wallet, weekly cash-settlement ledger, no banking API).

## Market-Fair baseline (FR09-01)

- Rider distance = the rider's stretch of the driver's route: route length x (locate(drop-off) - locate(pickup)),
  on geography (metres). Straight-line pickup-to-drop-off if the trip has no route line.
- Fuel use from engine size (Q3.5 "engine displacement"): new optional `vehicles.engine_cc`, default 1000 cc.
  L/100 km: <=1000 cc 6.5, <=1300 cc 7.5, <=1800 cc 9.0, larger 11.0.
- Fuel price: setting `fuel_price_pkr_per_litre` (the "fuel index", TC-09 precondition).
- Base fuel = distance x L/100km / 100 x price. Fair range = 1.2x-1.5x base fuel (the ratios of the Q3.5 example,
  380/320 and 480/320); Market-Fair baseline = midpoint, 1.35x. Amounts round to 10 PKR, minimum 50 PKR.
- The consumption figures and default fuel price are configurable estimates, not sourced values: marked
  `[TBD - source needed]` in the report.

## Bidding (FR09-02, UC09)

One session per assigned ride (rider <-> the trip's driver), opened when either side first looks at it.
Turn-taking: rider offers -> driver accepts, counters or rejects -> rider accepts the counter or offers again.
Either party may let the baseline stand at any time (UC09 alternative). Every offer or counter whose amount
deviates more than 30 % from the Market-Fair baseline is flagged (Q1.11); a session with any flagged bid shows in
the console audit view. A driver reject returns the ride to the pool (activity diagram): the member is removed and
the seat released under the trip row lock, the ride goes back to `confirmed` with no trip, the rider is told.
Bidding closes once the trip starts. Transport: REST + push through the outbox (`fare` kind) and polling, as for
the rest of the app (ADR-0010 proposal); the WebSocket gateway is not built.

## Wallet and settlement (FR09-03)

- Agreement writes `fare_agreed_pkr` on the ride instance, closes the session and appends two simulated escrow
  entries: rider `escrow_hold` (-fare) and driver `escrow_credit` (+fare), plus adds the fare to the weekly
  settlement row (week starting Monday PKT, one row per driver/rider pair).
- The driver marks a week's row "cash received": row `settled`, entries `cash_settled` appended for both sides.
- `wallet_entries` and `fare_bids` reject UPDATE (trigger); an agreed fare cannot change (service check, and the
  ride's fare column is written once). Rows go only when the account is deleted (cascade).

## Console

"Fare audit" section (Q1.11): sessions with rider offers, driver counters and deviation per bid; flagged only by
default. Read-only.

## Data

`vehicles.engine_cc`; `daily_ride_instances.fare_agreed_pkr`, `fare_agreed_at`; `fare_sessions`; `fare_bids`;
`wallet_entries`; `weekly_settlements`; outbox kind `fare`.

## Change during implementation

- `fare_bids.seq` (unique per session) orders the history. Bids written within the same
  second (and every bid under the test clock) cannot be ordered by `created_at`. The
  number is assigned under the fare session's `FOR UPDATE` lock.
