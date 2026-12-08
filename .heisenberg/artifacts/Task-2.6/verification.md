# Task-2.6 verification: fare negotiation and wallet settlement (FR09)

Run on 2026-12-08 against the local PostgreSQL 16 + PostGIS database.

## Backend

- Migration `d1f7b3c5e9a4`: ran upgrade, downgrade and upgrade again. It also ran
  downgrade then upgrade a second time after `fare_bids.seq` was added. Head is now
  `d1f7b3c5e9a4`.
- `tests/test_fares.py`, 6 tests, all pass:
  - `test_baseline_formula_matches_the_genesis_example_ratios`: fuel cost, the
    1.2-1.5x range, the 1.35x fair price, the >30% flag boundary, and Monday week start.
  - `test_tc09_baseline_flagged_offer_counter_accept_ledger`, covering TC-09:
    - **Step 1:** baseline and range are returned before any bid. The distance is
      along the route, between 10 and 20 km. There is one session per ride.
    - **Step 2:** a 40% offer is flagged (deviation about 40%). Turn order is
      enforced, with 409 when it is not the caller's turn.
    - **Step 3:** driver counter, then rider accept. `fare_agreed_pkr` appears on
      the ride, and the session is closed afterwards.
    - **Step 4:** the rider gets an `escrow_hold` entry and the driver an
      `escrow_credit` entry. A weekly settlement row exists for the week of
      2026-12-07.
    - The agreed fare cannot be updated (trigger), and `wallet_entries` rows cannot
      be updated (trigger). Both were checked with direct SQL.
    - The driver can settle the week: both balances go to 0. A second settle
      returns 409; the rider gets 404.
    - The dispatcher audit lists the flagged session with bids in order
      (offer, counter, accept).
  - `test_either_side_may_let_the_baseline_stand`: the fair price is agreed and both
    sides are notified through the outbox.
  - `test_driver_reject_returns_the_ride_to_the_pool`: the ride goes back to
    `confirmed` with no trip, the seat is released, and the session is closed.
  - `test_bidding_closes_when_the_trip_starts`: 409 once the trip has started.
  - `test_only_the_two_parties_see_a_fare_and_amounts_are_checked`: a third user
    gets 404; amounts below the minimum and wrong-role actions get 422. The driver
    list shows the rider's first name.
- Full backend suite: **157 passed** in 168 s.

## Contract

- `packages/contracts/openapi.yaml` is now 0.2.1. It adds `/rides/{rideId}/fare`,
  `/fares`, `/fares/{fareId}`, `/fares/{fareId}/{action}`, `/me/wallet`,
  `/me/wallet/settlements/{id}/settle` and `/admin/fares`. New schemas: FareSession,
  FareBid, FareActionInput, Wallet, WalletEntry and WeeklySettlement. Also added
  `RideInstance.fare_agreed_pkr` and `Vehicle.engine_cc`.
- openapi-generator 7.28.0 `validate`: no issues. The Dart client was regenerated.

## Mobile (Flutter)

- `flutter analyze`: no issues.
- `flutter test`: **54 passed**. The 6 new tests are in
  `test/features/fares/fares_test.dart`:
  - the rules match the backend's 30% flag;
  - the sheet shows base fuel, range and fair price before any bid;
  - the +150 chip warns about flagging and sends the offer;
  - accepting the counter shows the agreed fare;
  - the driver offer card leads to accept, counter or decline;
  - the waiting side has no slider and only "agree at the fair price";
  - the wallet shows the weekly settlement and "Cash received" calls settle.

## Web console

- `vitest`: **9 passed**. The new `fares.test.tsx` checks:
  - the flagged session with every bid and its deviation;
  - the "Flagged only" toggle switches `?flagged=false`.
- `tsc -b`: clean. `vite build`: succeeds.

## Not verified

- **On a phone:** the bottom sheet, slider and wallet have not been tried on the
  test phone.
- **Push delivery:** delivery of the new `fare` push kind to a device. The outbox rows
  are covered by tests; real FCM delivery is not.
- **Fuel price and consumption:** the PKR 270/L price and the per-engine figures are
  estimates marked `[TBD - source needed]`.
- **Real-time updates:** there is no WebSocket. Updates come from push plus a 10 s
  poll while the sheet is open, in line with ADR-0010, which is still proposed.
