# 👥 Domain 03: User Perspective & Stakeholder Experience Genesis Interview

> **HEISENBERG OS GENESIS SUITE — ARCHITECTURAL SPECIFICATIONS**  
> **Target Surface:** User Personas, Commuter & Driver Psychology, Safety Dynamics, and PACT Framework  
> **Downstream Deliverables:** Persona Specifications, Context Scenarios, Acceptance Criteria  
> **Status:** REVISED BY ARCHITECT (see `00-architect-recommendations.md`) — PENDING HUMAN APPROVAL

---

### Questions & Synthesized Engineering Decisions

#### 1. Primary Target Commuter Archetypes
*Who are the exact primary users adopting SmartRide during the initial launch/evaluation?*
- **Selected Decision:** **Option C: Dual Focus: University Students (Morning/Afternoon peak) + Corporate Commuters (Standard 9-to-5).**
- **Rationale & Specification:** Both groups share the core pain point: repetitive daily bookings and fare volatility on Uber/Careem. Initial pilot focuses on COMSATS Lahore students commuting from suburban corridors (Wapda Town, Johar Town, DHA) and corporate workers traveling along Canal Road / Ferozepur Road.

#### 2. Driver Persona & Fleet Incentives
*Who are the drivers providing recurring rides on SmartRide?*
- **Selected Decision:** **Option D: Hybrid: Peer commuters (fellow students/faculty offsetting fuel) + Professional Captains seeking guaranteed monthly income.**
- **Rationale & Specification:** Peer carpooling provides organic vehicle supply and built-in community trust on campus, while commercial drivers provide high vehicle capacity and dedicated morning van/car availability.

#### 3. The Recurring Subscription Contract & Duration
*What subscription models should the platform support for commuters?*
- **Selected Decision:** **Option A: Flexible Weekly & Monthly Subscriptions (User selects specific weekdays: Mon–Fri or custom Mon/Wed/Fri).**
- **Rationale & Specification:** University timetables in Pakistan are not always 5 days a week. Allowing riders to select custom recurring days (e.g., Monday and Thursday only) prevents paying for unused days and accurately reflects university schedules.

#### 4. The 3-Step "Cold-Start" Daily Ride Loop
*What is the ideal minimal interaction a commuter has each morning before their ride?*
- **Selected Decision:** **Option B: 1-Tap Daily Confirmation: Rider receives an evening push notification at 08:00 PM and taps "Confirm" or "Skip Tomorrow" before 10:00 PM.**
- **Rationale & Specification:** Fully automated zero-touch booking causes high no-show rates if a student has an unexpected morning off. An evening 1-tap confirmation allows the system to lock vehicle rosters at night, enabling the Genetic Algorithm to re-optimize carpool routes for riders who skip.
- **⟳ R2 (D10):** **Silence = confirmed.** At the 22:00 lock, non-responders are treated as riding (the no-show risk model backstops this). The confirmation prompt is delivered as **notification action buttons** ("Confirm" / "Skip") so the loop is literally one tap without opening the app (makes doc 06·Q9's KLM claim true). The GA final run moves to **22:15**, after this lock — see doc 04·Q16.

#### 5. Fare Negotiation UX: Commuter vs. Driver Psychology
*How should fare negotiation feel to avoid awkwardness or friction?*
- **Selected Decision:** **Option A: Transparent "Market-Fair" Benchmark: The app shows the baseline calculation (Estimated Fuel Cost, Fair Price Range) to anchor expectations before bids start.**
- **Rationale & Specification:** Anchoring prevents predatory lowballing from riders and price-gouging from drivers. SmartRide calculates fuel consumption based on distance and vehicle engine displacement, displaying: *"Base Fuel: 320 PKR | Suggested Fair Range: 380–480 PKR"*.

#### 6. Payment Collection & Financial Settlement Model
*How should recurring ride payments be processed in the Pakistani mobility context?*
- **Selected Decision:** **Option A: Hybrid Cash & Digital Wallet: simulated in-app wallet + weekly cash settlement recorded directly between rider and driver.**
- **Rationale & Specification:** Cash remains the dominant medium for transit in Pakistan. The app acts as an escrow ledger, tracking weekly balances, recording payments, and allowing riders to pay weekly in cash or via mobile wallet.
- **⟳ Architect revision (D4):** FYP scope is a **simulated** wallet and a **weekly cash-settlement ledger** — **no live JazzCash/Easypaisa/Nayapay integration and no real money movement.** Real payment rails require merchant accounts, KYC, and PCI-style obligations the team cannot realistically obtain for the defense; the proposal never promised real settlement. The escrow-ledger *simulation* fully demonstrates the concept.

#### 7. Safety & Trust for Female Commuters (Gender Preference)
*What specific user experience must be guaranteed for female riders and drivers?*
- **Selected Decision:** **Option C: Both: Dedicated female-only matching algorithm + verified university badge transparency.**
- **Rationale & Specification:** Female commuters can enable "Women-Only Commute". The system hard-filters candidate matches at the database level, ensuring they only carpool with female students or verified female captains. Passenger names and university verification badges are shown prior to pickup.
- **⟳ Architect revision (D9 — privacy):** Gender, CNIC, and location history are **sensitive personal data**. Store the minimum, encrypt at rest, restrict access, and **log every admin access** to gender/CNIC records. Women-only filtering runs at the DB/API layer; the raw gender value is **never exposed to other clients**. This is both an ethics requirement and an FYP-rubric win.

#### 8. Commuter Cancellation & "Skip a Day" Flexibility
*What happens when a university student is sick or has an exam canceled and needs to skip a day?*
- **Selected Decision:** **Option A: 1-Tap "Skip Day" up to 12 hours before pickup with zero penalty; subscription validity automatically extended by 1 day or prorated credit returned.**
- **Rationale & Specification:** Traditional van contracts charge students even when they are absent. Providing 12-hour penalty-free skips with credit rollovers provides a massive competitive advantage over existing fixed university transport.

#### 9. Driver Absence & Automated Reassignment UX
*How does a commuter feel safe that they won't be stranded in the morning if their assigned driver cancels?*
- **Selected Decision:** **Option A: Seamless Automated Backup: The system detects driver inactivity 45 minutes before pickup, alerts a pre-ranked backup driver from the pool, and notifies rider.**
- **Rationale & Specification:** If Captain A has not initiated their morning route 45 mins before pickup, the backend automated reassignment logic reassigns the trip to Captain B (the next highest-ranking driver in that corridor) and notifies the student immediately with updated vehicle details.

#### 10. Carpool Social Etiquette & In-Ride Preferences
*What co-rider preferences should be captured during rider profile creation?*
- **Selected Decision:** **Option A: Commute preferences: Silent Commute preference ("Chatty" vs. "Quiet"), AC preference, and baggage size.**
- **Rationale & Specification:** Prevents awkward in-ride social friction. Preferences are stored on the rider profile and displayed to co-riders, setting clear expectations for early morning commutes.

#### 11. Pick-Up Point Flexibility vs. Driver Route Detour
*How should pick-up points be chosen to prevent drivers from getting stuck in narrow residential alleys?*
- **Selected Decision:** **Option A: "Smart Corner Pick-Up": App recommends meeting at the nearest main road intersection / prominent landmark within a 200m walking radius.**
- **Rationale & Specification:** Driving deep into narrow residential cul-de-sacs adds 10–15 minutes of unnecessary detour for fellow carpool passengers. Meeting at the neighborhood entrance corner keeps the carpool fast and punctual.

#### 12. Punctuality Incentives & The "Waiting Time" Rule
*How long should a driver wait at a pickup location before marking a commuter as "No-Show"?*
- **Selected Decision:** **Option A: Strict 5-Minute Grace Period with a real-time countdown timer visible to both rider and driver on the live screen.**
- **Rationale & Specification:** Punctuality is the lifeblood of a carpool; if the driver waits 10 minutes for passenger 1, passengers 2 and 3 will be late for their 08:30 AM university lecture. At minute 5:01, the driver is cleared to depart and a no-show is recorded.

#### 13. Commuter Rating & Mutual Accountability System
*How will bad behavior (chronic tardiness, rude behavior, reckless driving) be addressed?*
- **Selected Decision:** **Option A: Two-way 5-star rating + specific tags ("Always on time", "Clean vehicle", "Late to pickup") feeding directly into the Hybrid Driver Scoring and Rider Matching score.**
- **Rationale & Specification:** Ratings are not passive vanity metrics; they directly adjust the scoring weight in future matchings. Consistently late riders receive lower matching priority; reckless drivers have their accounts suspended.

#### 14. Real-Time Route Anomaly: The Commuter Experience
*If the vehicle makes an unscheduled stop or deviates from the expected route, what does the rider experience?*
- **Selected Decision:** **Option A: Reassuring In-App Prompt: "We noticed you deviated from your usual route. Are you safe?" with a 30-second countdown to tap "I'm Safe" or "Trigger SOS Alert".**
- **Rationale & Specification:** Accommodates benign diversions (e.g. road construction or flat tire) without causing false panic. If the rider does not respond within 30 seconds, an alert is escalated to the safety dispatcher.

#### 15. The Driver Schedule Setup & Operating Zone UX
*How does a driver define their availability for the week?*
- **Selected Decision:** **Option A: Zone Corridor Selection: Driver defines home neighborhood (origin), university/office (destination), departure window, and max detour tolerance (e.g. 15 mins / 3 km).**
- **Rationale & Specification:** Drivers do not want to become taxi drivers wandering the entire city. They want passengers along their daily commuting path with minimal detour.

#### 16. In-App Communication (Chat & Calling)
*How should riders and drivers communicate before pickup?*
- **Selected Decision:** **Option A: In-app real-time messaging with quick-canned responses ("I'm at the gate", "Traffic delay 5 mins") + scoped tap-to-call.**
- **Rationale & Specification:** Protects user privacy by keeping personal phone numbers concealed, especially vital for female students and captains. Quick-canned chips allow instant 1-tap communication while walking or driving.
- **⟳ R2 (D14 + A2):** **Masked voice calling (paid CPaaS number-masking) is descoped** for the FYP. v1 = chat + canned responses + **tap-to-call with scoped number reveal**: a `tel:` link appears only to parties confirmed on *that day's* ride, only after booking lock, with an in-app consent notice, and it **auto-expires at ride end**. **Women-only rides never reveal numbers** — chat + canned chips only. This preserves the D9 privacy guarantee without a per-minute telecom bill.

#### 17. University Administration & Parent Perspective
*Do parents or university administrators need any level of visibility into the commute?*
- **Selected Decision:** **Option A: "Live Share Ride Link": Rider can share a live web tracking link (no app download required) with parents or guardians showing live GPS location and ETA.**
- **Rationale & Specification:** Crucial trust factor for university students in Pakistan. Parents receive an SMS link and can watch the vehicle approach campus in real time on any mobile browser.

#### 18. Handling Academic Schedule Variations (Exams & Vacations)
*How does SmartRide adapt when university class timetables fluctuate between exam weeks and regular weeks?*
- **Selected Decision:** **Option A: "Exam Mode Toggle": Commuter can temporarily adjust recurring pickup times for a 2-week period without canceling their subscription.**
- **Rationale & Specification:** Midterms and finals often shift schedules from 08:00 AM to 01:00 PM. Allowing temporary schedule shifts keeps students subscribed year-round.

#### 19. Gamification & Commuter/Driver Retention
*How can the platform encourage punctuality and continuous carpooling?*
- **Selected Decision:** **Option A: Green Commute Badges & Carbon Savings: Display kilograms of $CO_2$ saved by carpooling and grant fare discounts for maintaining a 95%+ on-time punctuality score.**
- **Rationale & Specification:** Provides emotional satisfaction and tangible economic rewards for being punctual and sharing rides.

#### 20. Definition of Done: Commuter & Driver Satisfaction Benchmarks
*What defines a successful user experience during FYP evaluation?*
- **Selected Decision:** **Option A: $\ge 80\%$ reduction in daily booking effort (measured in taps and time spent), $< 5\%$ late arrival rate, and a measurable gender-safety perception benchmark.**
- **Rationale & Specification:** Validates the core problem statement of the proposal: moving commuters from manual, unpredictable daily booking to automated, predictable recurring transport.
- **⟳ R2 (D19):** The previous "100% positive perception of the gender-safety feature" is unfalsifiable and is replaced with an operationalized metric: **≥90% agreement on a "I felt safer using SmartRide" Likert item** among female beta participants, **plus System Usability Scale (SUS) ≥ 70** (above-average usability) across all beta users. Both are collected via a short post-beta survey and reported at the defense.

---
