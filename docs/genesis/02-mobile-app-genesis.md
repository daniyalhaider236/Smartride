# 📱 Domain 02: Mobile Application Genesis Interview

> **HEISENBERG OS GENESIS SUITE — ARCHITECTURAL SPECIFICATIONS**  
> **Target Surface:** Native Cross-Platform Mobile Application (Rider & Driver Experiences)  
> **Downstream Decision Records:** `ADR-0002` (Mobile Framework & State Architecture), `FDR-0003` (Mobile Design System)  
> **Status:** REVISED BY ARCHITECT (see `00-architect-recommendations.md`) — PENDING HUMAN APPROVAL

---

### Questions & Synthesized Engineering Decisions

#### 1. Mobile Framework & Single vs. Dual Codebase
*How should the mobile applications be developed and distributed?*
- **Selected Decision:** **Option A: Single Flutter app with dynamic Role Switching (Rider mode vs. Driver mode toggled from user profile, single Dart codebase).**
- **Rationale & Specification:** Maintaining two completely separate mobile repositories (Rider app and Driver app) for a 2-person FYP team doubles maintenance cost and causes UI drift. A unified Flutter codebase allows shared domain models, networking layers, design tokens, and authentication logic. A verified driver can toggle into "Driver Mode" from their profile drawer, unlocking the driver dashboard and route corridors.

#### 2. Architecture & State Management Pattern
*What architectural pattern and state management framework will govern the mobile app?*
- **Selected Decision:** **Option A: Flutter Riverpod (2.x) with Clean Architecture (Domain, Data, Presentation layers, immutable models via Freezed).**
- **Rationale & Specification:** Riverpod offers compile-time safety, zero build-context dependencies, seamless testing mocks, and auto-disposal of socket streams. Clean Architecture enforces strict boundaries: UI controllers never talk directly to HTTP clients; all data flows through typed Repositories and Use Cases.

#### 3. Map Rendering & Geospatial SDK
*Which mobile mapping SDK will handle polyline rendering, live driver marker rotation, and smooth animations?*
- **Selected Decision:** **Option A: Google Maps Flutter Plugin (`google_maps_flutter`) using official Google vector tiles.**
- **Rationale & Specification:** Industry standard in Pakistan with 100% address accuracy, local landmark coverage, and native Google Roads API integration. Smooth marker rotation and camera tracking are handled via native hardware acceleration.

#### 4. Background GPS Location Tracking (Driver App)
*How will the driver's location be broadcasted reliably when the phone is locked or the app is in the background?*
- **Selected Decision:** **Option A: `flutter_background_service` + `geolocator` with Android Foreground Service notification.**
- **Rationale & Specification:** Android kills background apps aggressively unless tied to a persistent Foreground Service notification ("SmartRide Captain is Active — Broadcasting Location"). This setup guarantees reliable GPS pings while complying with Google Play battery policies.
- **⟳ Architect revision (D5):** Declare **Android Foreground Service the primary, fully-supported tracking target**; treat **iOS background location as best-effort** within Apple's OS limits (significant-change / restricted background modes). The Lahore beta/demo fleet is Android-dominant, and stating this explicitly prevents an iOS limitation from derailing demo day.
- **⟳ R2 (D15):** Ship an **in-app OEM battery-optimization exemption screen**: `ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` plus guided deep links into Xiaomi/OPPO/Infinix/Tecno autostart & battery settings (dontkillmyapp-style). A foreground-service notification alone does **not** survive aggressive OEM process killers — without this screen, driver tracking silently dies on the exact devices the beta fleet uses.
- **⟳ R2 (D21):** Verify the foreground-service plugin choice at implementation time (`flutter_background_service` vs `flutter_foreground_task`) against current maintenance status; pin the winner in the monorepo lockfile.

#### 5. GPS Transmission Throttling & Battery Conservation
*At what frequency and distance delta should the driver's phone transmit GPS coordinates to the server?*
- **Selected Decision:** **Option A: Dynamic adaptive throttling: Every 3 seconds if moving ($> 20\text{ km/h}$); every 10 seconds if stationary; or whenever heading changes by $> 15^\circ$.**
- **Rationale & Specification:** Fixed 1-second pings drain phone batteries in 90 minutes. Dynamic throttling reduces cellular battery drain by $\approx 65\%$ while maintaining high polyline fidelity for real-time anomaly detection.

#### 6. Real-Time Bidirectional Communication Channel
*How will live ride status updates, fare negotiations, and real-time pings be pushed to the mobile device?*
- **Selected Decision:** **Option C: Hybrid: WebSockets (`web_socket_channel`) for active trips/bidding; Firebase Cloud Messaging (FCM) for passive ride requests.**
- **Rationale & Specification:** WebSockets provide sub-50ms latency when the app is foregrounded during active rides and fare bargaining. FCM handles background wake-ups, schedule reminders, and assignment notifications when the app is terminated.

#### 7. Offline Resilience & Network Dropout Handling
*What happens if a rider or driver enters a tunnel, low-signal basement, or experiences temporary cellular drop?*
- **Selected Decision:** **Option A: Local storage queuing via `Hive` with automatic exponential backoff retry.**
- **Rationale & Specification:** Critical events (e.g. "Captain arrived at pickup", "Passenger onboarded", "Emergency alert") are written immediately to a local encrypted queue. Once network connectivity is detected by `connectivity_plus`, the queue flushes in strict chronological order.
- **⟳ R2 (D21):** Use **`hive_ce`** (maintained community edition) instead of the unmaintained original `hive` package; re-verify fork health at implementation time.

#### 8. Push Notifications & Background Wake-Up
*How will upcoming daily rides, schedule reminders, and driver assignments be delivered?*
- **Selected Decision:** **Option A: FCM High-Priority Data Messages with local custom notifications (`flutter_local_notifications`).**
- **Rationale & Specification:** High-priority FCM messages bypass OS battery-saver doze modes, waking the device to schedule upcoming daily rides and play distinct audio alerts for scheduled commutes.

#### 9. Fare Negotiation & Bidding Mobile Interaction UX
*How does the inDrive-style fare counter-offer interface work on the mobile screen?*
- **Selected Decision:** **Option A: Bottom-sheet slider with quick-increment chips ($+50$, $+100$, $+150$ PKR) and a visual "Market-Fair Range" bar based on fuel index.**
- **Rationale & Specification:** Minimizes typing friction during rush hour. Commuters see the estimated fuel cost baseline and can adjust their bid via quick-tap chips or fine-tune with a tactile slider.

#### 10. In-App Navigation vs. External Navigation Handoff (Driver)
*How does the driver navigate from the passenger pickup point to the drop-off destination?*
- **Selected Decision:** **Option A: 1-tap deep-link handoff to external Google Maps / Waze with in-app floating overlay.**
- **Rationale & Specification:** Embedding full turn-by-turn voice navigation natively requires costly enterprise SDKs (Mapbox Navigation SDK). A 1-tap intent handoff to native Google Maps is free, familiar to drivers, and reliable across Lahore traffic.

#### 11. Emergency SOS Button & Safety Trigger Architecture
*How is the Safety / SOS Emergency trigger implemented on the Rider mobile screen?*
- **Selected Decision:** **Option A: Floating high-contrast red SOS button with a 3-second hold / slide confirmation to prevent pocket misclicks.**
- **Rationale & Specification:** Triggers 3 simultaneous safety vectors: 1) Sends emergency distress payload with live GPS coordinates to backend dispatcher; 2) Dispatches automated SMS to 3 pre-saved emergency contacts with live tracking link; 3) Prompts 1-tap speed-dial to Police (15).
- **⟳ R2 (D13 + A1):** Vector 2 becomes a **rider-side OS SMS intent** pre-filled with the live-tracking link, sent from the rider's own SIM — zero platform SMS cost. **Mandatory:** the server-side vector works with **zero rider action** — the SOS is persisted to Postgres *before* fan-out (D16), pushes to the dispatcher console, and the backend sends FCM (and, only if a free tier exists, SMS) links to emergency contacts. An incapacitated rider or confiscated phone must not disable the safety pipeline.

#### 12. Gender-Specific Security Verification UI
*How does the app enforce and visually indicate the Gender-Specific Security Constraint?*
- **Selected Decision:** **Option A: Strict verified gender badge on profile; female riders/drivers see a dedicated "Women-Only Commute" toggle; requests filtered at database level.**
- **Rationale & Specification:** Male drivers are physically blocked at the database API query level from seeing or bidding on "Women-Only" rides. Female users see an unmistakable purple shield badge indicating 100% verified female co-passengers.

#### 13. Mobile Authentication & Phone Number Verification
*What authentication mechanism provides the lowest friction for Pakistani university students and drivers?*
- **Selected Decision:** **Option A: Firebase Phone Authentication (SMS OTP) + Google Sign-In, with university affiliation as an optional enhancement.**
- **Rationale & Specification:** Eliminates password fatigue. Fast OTP verification via phone number for captains; 1-tap Google Sign-In for students.
- **⟳ R2 (D12):** Treat Phone Auth as a **metered, billing-linked service**: register **Firebase test-device OTP codes** for all development/demo handsets, and add an **email-link fallback** so auth never blocks a defense demo if SMS quota or billing fails. Do **not** gate signup on a `@cuilahore.edu.pk` Google account — many CUI students use personal Gmail; university affiliation is instead proven by the student-ID/CNIC document flow (admin-verified).

#### 14. Document & Camera Capture for Driver Onboarding
*How will drivers upload their CNIC, driving license, and vehicle registration documents?*
- **Selected Decision:** **Option A: In-app guided camera scanner with document bounding box overlay, auto-compression ($< 500\text{ KB}$), and direct upload to secure storage.**
- **Rationale & Specification:** Prevents drivers from uploading unreadable, blurry, or massive 15MB photos that burn mobile data. Guided bounding boxes ensure document corners and CNIC numbers are legible.

#### 15. Recurring Commute Schedule Selector UX
*How does a student or office worker configure a 1-month recurring commute in the app?*
- **Selected Decision:** **Option A: Weekly recurrent matrix: Select recurring days (Mon–Fri), morning pickup time (08:00 AM), evening return time (04:30 PM), recurring start/end dates, with 1-tap "Exclude Weekends".**
- **Rationale & Specification:** Captures the full commute pattern in under 30 seconds. Riders configure their standard university schedule once and never need to re-book for the entire month.

#### 16. Local Storage & Secure Storage of Credentials
*How should JWT access tokens, refresh tokens, and user profile data be stored on device?*
- **Selected Decision:** **Option A: `flutter_secure_storage` (Android Keystore / iOS Keychain) for JWT tokens + `Hive` for cached route profiles.**
- **Rationale & Specification:** Hardware-backed encryption protects user credentials against rooting/jailbreaking token theft, while Hive provides ultra-fast sub-millisecond local caching of recurring route metadata.
- **⟳ R2 (D21):** `Hive` → **`hive_ce`** (maintained fork) here as well.

---

### ⟳ R2 Addendum (D20): Mobile Test Strategy

- **Golden-path integration test** (`integration_test` package, run on an Android emulator + one physical device): onboarding → recurring subscription creation → evening 1-tap confirmation (notification action) → live tracking screen renders driver marker.
- **Unit tests** for repositories/use-cases with mocked Dio + WebSocket channels (Riverpod overrides make this trivial).
- Both plug into the shared GitHub Actions CI (see doc 05 addendum). Flaky emulator runs re-run once, then block merge.

#### 17. Minimum OS Version & Target Device Matrix
*What are the minimum target OS versions for Android and iOS?*
- **Selected Decision:** **Option A: Android 8.0 (API 26) & iOS 14.0.**
- **Rationale & Specification:** Covers over $96\%$ of active smartphones in Pakistan while supporting modern Notification Channels, Background Services, and Dart 3 memory efficiency.

#### 18. Sound, Haptic Feedback & Tactile UX
*How should the app communicate ride confirmations, counter-offers, and arrival alerts?*
- **Selected Decision:** **Option A: Custom haptic vibrations (`vibration` plugin) + distinct sound cues for: 1) Incoming bid, 2) Driver arrived, 3) Anomaly warning.**
- **Rationale & Specification:** Commuters in crowded campuses or noisy transit environments often miss visual banners. Distinct tactile haptic rhythms communicate status without looking at the screen.

#### 19. Network Error & Retry UI Architecture
*How does the mobile app inform users of server failures without causing panic?*
- **Selected Decision:** **Option A: 4-stage feedback state machines: `idle` $\to$ `loading` (custom shimmer skeleton) $\to$ `success` $\to$ `error` (user-friendly message with auto-retry and manual retry action).**
- **Rationale & Specification:** Zero jarring popup alert dialogs. In-line non-blocking shimmers preserve screen geometry (CLS = 0) and graceful error banners provide 1-tap retry buttons.

#### 20. Code Architecture & Modular Packaging
*How should the mobile repository codebase be structured?*
- **Selected Decision:** **Option A: Feature-first modular structure (`features/auth/`, `features/recurring_rides/`, `features/bidding/`, `features/tracking/`, `core/network/`, `core/theme/`).**
- **Rationale & Specification:** High cohesion and loose coupling. Enables Umer and Daniyal to build features in complete isolation without merge conflicts in giant shared folders.

---
