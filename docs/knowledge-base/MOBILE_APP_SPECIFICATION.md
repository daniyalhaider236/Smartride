# Mobile App Specification

Tags and source codes: [README.md](README.md).

## 1. Platform and architecture

One Flutter binary for rider and driver, switched from the profile [A][G]. Riverpod 2.x with code generation, immutable `freezed` state, feature-first `presentation/ domain/ data` (ADR-0003). Suggested features: `auth`, `recurring_rides`, `bidding`, `tracking`, plus `core/network`, `core/theme` (Genesis Q2.20). `dio` with token refresh and request ID; secure storage for tokens; `hive_ce` for cache and offline queue; Google Maps; Android foreground service. Android first; iOS best effort. Minimum Android 8.0 / iOS 14.0.

## 2. Design authority: FDR-0002 (accepted 2026-12-03)

[A] Riders use a light theme with deep teal primary; drivers have a dark night mode; typeface Plus Jakarta Sans; no glass or glow effects. One dominant action per screen and a solid red SOS. Token-only styling, six control states and 48 dp targets carry over from FDR-0001. Token values are in FDR-0002 §4.2. Reference mockups: `docs/design-comparison/recommended_design.html`.

Stitch screens remain layout references only. Their US places, USD, miles, 911, cards, bank deposits, password and social login and undocumented features are **not** adopted. Login follows ADR-0001.

Still open: when driver night mode activates, the driver daytime theme, any rider dark or high-contrast mode, and whether the mockups' timeline, SOS status list and route label become requirements.

Also expected [G]: WCAG 2.2 AA, semantics labels, font scaling, reduced motion, shaped skeletons, helpful empty states with one primary action, four-stage async feedback with retry.

## 3. Supplied Stitch screens

35 folders with HTML. "Preview" states whether a usable rendered image exists. Content was read from HTML text.

| Group | Screen folder (prefix `smartride_`) | Preview | Traces to | Notes on fit |
|---|---|---|---|---|
| Entry | `splash_screen` | yes | | |
| Entry | `welcome_screen`, `commute_booking_flow` | yes / none | Q6.12 | Identical HTML; one welcome page, not the 3-slide story |
| Auth | `login_screen` | black | FR01 | Password and social login contradict ADR-0001 |
| Auth | `sign_up_screen` | yes | FR01 | Email, password; no OTP |
| Auth | `role_selection` | partial | FR01-03 | |
| Rider | `rider_home` | black | FR03 | Mixes instant "Find a Ride" with recurring |
| Rider | `destination_search` | yes | FR03 | |
| Rider | `map_location_picker` | yes | FR03-01 | No smart-corner suggestion |
| Rider | `ride_preferences` | yes | FR03 | Vehicle tiers and cards are undocumented |
| Rider | `recurring_ride_schedule` | black | FR03-01 | No women-only or exam mode; assumes a chosen driver |
| Rider | `available_drivers_1`, `_2` | black / yes | B-02 | Rider picks a driver; variants need a choice |
| Rider | `driver_details` | black | | |
| Rider | `driver_matching` | yes | B-02 | Real-time on-demand search; documents describe nightly assignment |
| Rider | `booking_confirmation` | near blank | | QR, seat number, card billing |
| Rider | `my_rides` | black | | |
| Rider | `trip_tracking` | yes | FR10 | Cancel Ride, call button |
| Rider | `qr_verification` | near blank | none | **QR boarding is not a documented requirement** |
| Rider | `rider_notifications` | black | FR14-02 | |
| Rider | `rider_account` | black | | |
| Shared | `edit_profile` | near blank | | Institutional email, emergency contact, preferences |
| Safety | `safety_centre_1`, `_2` | yes, looks unstyled | FR12 | Hold 3 s matches; silent duress, audio PIN, campus police are undocumented; no SMS fallback |
| Shared | `help_support` | black | none | Tickets, live chat, payroll subsidy undocumented |
| Driver | `driver_home` | black | | Availability toggle, auto-accept |
| Driver | `driver_availability` | black | UC04 | Windows and days; no detour tolerance visible |
| Driver | `incoming_ride_requests`, `ride_request_details` | black | B-02 | Accept/decline model; no counter-offer |
| Driver | `accepted_bookings` | black | | Start trip, navigate |
| Driver | `driver_active_trip` | black | FR10 | In-app turn instructions conflict with external-navigation decision; has SOS |
| Driver | `driver_schedule` | black | | |
| Driver | `driver_earnings` | black | FR09 | Bank payouts conflict with cash ledger |
| Driver | `driver_notifications`, `driver_profile` | black | | Documents listed, no capture flow |
| System | `light_mobile/DESIGN.md` | n/a | | Token proposal |

The HTML pages contain no links between screens, so **no navigation graph is supplied**. Bottom bars suggest rider tabs Home, Rides, Account and driver tabs Home, Requests, Schedule, Account [I]. Several headers are wrong (for example "Booking Confirmation" on safety and tracking pages).

## 4. Required screens with no Stitch design

| Needed surface | Basis |
|---|---|
| Phone number and OTP entry | FR01-01 |
| Onboarding slides | Q6.12 |
| Driver document capture with overlay, upload status, rejection and resubmit | FR02-01 |
| Rider verification | B-08 (requirement undefined) |
| OEM battery exemption and location permission gate | ADR-0003 |
| Women-only toggle and verified shield | FR03-03, Q6.14 |
| Smart-corner suggestion | FR03-02 |
| Exam Mode; skip day | FR03-04 |
| Daily confirm/skip (notification actions plus in-app fallback) | D10 |
| Fare bargaining sheet with market-fair gauge | FR09 |
| Wallet and weekly ledger | FR09-03 |
| No-show reminder confirmation | FR07-02 |
| Backup driver offer; reassigned-driver notice | FR08 |
| Grace countdown | FR14-03 |
| "Are you safe?" anomaly prompt | Q3.14 |
| SOS active state, delivery status, SMS fallback, police dial | FR12 |
| Emergency contact management | G-04 |
| Chat with canned replies | D14 |
| Live share link creation | Q3.17 |
| Two-way rating with tags | FR14-01 |

## 5. Logical navigation [I]

Not documented; a working proposal to confirm.

- Launch → session check → onboarding/auth → role.
- Rider: Home (next ride, confirm state) → subscriptions → schedule and map → verification; Rides → ride detail → tracking → safety; Account → profile, wallet, contacts, preferences.
- Driver: verification gate → permissions gate → Home → availability; Requests; Schedule → active trip; Account → documents, ledger.
- SOS reachable from every active-trip screen.

## 6. Forms and validation

| Form | Documented validation |
|---|---|
| OTP | 3 requests per 10 min; invalid or expired code restarts (UC01) |
| Subscription | Weekdays, times, dates; inside served area; geometry required |
| Availability | Origin, destination, window, detour; clamp above maximum |
| Documents | Legibility check; under 500 KB; PROFILE types PNG, JPEG, WebP, PDF, 15 MB ceiling |
| Bid | Positive amount; over 30% deviation flagged; rate limited |
| Rating | One per ride and rater; skippable |
| General | Unknown keys stripped; strings up to 5000 characters [P] |

Password rules in the Stitch sign-up form have no documented basis. Phone format, name rules and required fields per role are [OPEN].

## 7. Screen states and API dependencies

Every networked screen needs loading (shaped skeleton), empty, error with retry, offline, and success; safety and permission screens also need denied states. Endpoints are mostly **undefined** (G-01); names below are needs, not contracts.

| Area | API need | Real time |
|---|---|---|
| Auth | exchange token (ratified), refresh, logout, profile | |
| Verification | signed upload URL, submit, status | push on decision |
| Subscription | create, list, update, skip, exam mode | |
| Ride | upcoming, confirm/skip, assignment, cancel | push 20:00 and 22:30 |
| Bidding | session, offer, counter, accept | WebSocket |
| Tracking | start trip, telemetry upload, subscribe, ETA, share link | WebSocket |
| Safety | SOS, prompt response, contacts | WebSocket plus push |
| Ratings, wallet | submit, history, ledger | |

## 8. Real time and offline behaviour

- WebSocket for active trips and bargaining; ping/pong 15 s; exponential backoff (ADR-0003).
- FCM data messages with local notifications for background wake (Q2.8).
- Critical events (arrived, onboarded, emergency) queued encrypted and flushed in order (Q2.7). [I] SOS must not wait behind other queued events.
- Marker update under 1 s (TC-10).
- Haptics and sounds for incoming bid, driver arrived, anomaly (Q2.18).

## 9. Permissions

[I] derived from features: location including background (driver), foreground service type, notifications, battery optimisation exemption, camera (documents), SMS composer and dialler intents. Permission rationale and denied behaviour are not specified. Rider-side location for SOS needs an explicit decision.

## 10. Governance for UI tasks

A native mobile UI task needs pre-edit artifacts (`ui-brief.md`, `mobile-flow.md`, `pact-analysis.md`, `mobile-reference-manifest.json`, `mobile-implementation-plan.md`, `design.md`, `backend-requirements.md`) and verification (`.heisenberg/ui-workflow.json`). The template shows `react-native`; it must say `flutter`.
