# 🤖 Domain 04: AI & ML Integration Genesis Interview

> **HEISENBERG OS GENESIS SUITE — ARCHITECTURAL SPECIFICATIONS**  
> **Target Surface:** Optimization Algorithms, Machine Learning Classifiers, and Spatial Anomaly Engines  
> **Downstream Decision Records:** `AIDR-0001` (DEAP Carpool Optimizer), `AIDR-0002` (Hybrid Driver Scoring & Risk Model)  
> **Status:** REVISED BY ARCHITECT (see `00-architect-recommendations.md`) — PENDING HUMAN APPROVAL

---

### Questions & Synthesized Engineering Decisions

#### 1. Genetic Algorithm: Chromosome Representation (DEAP)
*How is a carpool matching candidate encoded into a chromosome in the DEAP genetic algorithm?*
- **Selected Decision:** **Option A: Integer-encoded chromosome of length $N$ (number of riders), where gene $i$ represents the ID of the assigned driver/vehicle.**
- **Rationale & Specification:** For $N$ recurring commuters and $M$ active vehicles, an individual is represented as a list of integers $C = [v_1, v_2, \dots, v_N]$ where $v_i \in \{0, 1, \dots, M\}$ ($0$ denotes unassigned/solo). This representation enables standard, mathematically sound two-point crossover and integer swap mutation without combinatorial explosion.

#### 2. Genetic Algorithm: Multi-Objective Fitness Function Formulation
*What exact mathematical objective function should the GA maximize/minimize?*
- **Selected Decision:** **Option A: Weighted Multi-Objective Fitness Function:**
  $$\max F = w_1 \cdot (\text{Shared Route Overlap km}) - w_2 \cdot (\text{Total Added Detour Minutes}) - w_3 \cdot (\text{Vehicle Empty Seats}) - \sum \text{Penalty}_{\text{violated}}$$
- **Rationale & Specification:** Maximizes travel efficiency and commuter savings while heavily penalizing circuitous detours. Weights: $w_1 = 1.0$, $w_2 = 0.5$, $w_3 = 0.2$. Infeasible chromosomes (e.g. capacity exceeded) receive a massive penalty ($\text{Penalty} = 10,000$).

#### 3. Genetic Algorithm: Handling Hard vs. Soft Constraints
*How are vehicle capacity, gender preferences, and maximum detour limits enforced in DEAP?*
- **Selected Decision:** **Option A: Strict Feasibility Filtering (Hard constraints evaluated in initial population generation and crossover repair; infeasible chromosomes receive infinite penalty $-\infty$).**
- **Rationale & Specification:** Vehicle physical capacity (e.g., 4 seats in a sedan) and gender-security preferences are **non-negotiable hard boundaries**. Allowing infeasible carpool solutions to survive risks catastrophic real-world failures (e.g. placing 5 passengers in a 4-seater car).

#### 4. Genetic Algorithm: Genetic Operators & Hyperparameters
*What are the baseline genetic operators and population parameters?*
- **Selected Decision:** **Option A: Two-Point Crossover ($P_c = 0.8$), Swap Mutation ($P_m = 0.15$), Tournament Selection ($k=3$), Population size $P = 100$, Generations $G = 50$.**
- **Rationale & Specification:** Empirically proven for Vehicle Routing Problems (VRP). Tournament selection maintains strong selection pressure while preventing premature convergence on local optima. With $P=100$ and $G=50$, execution completes in under 2.5 seconds on modern multi-core CPUs.

#### 5. Hybrid Scoring Blending Weight Decay Formula
*How does the blending parameter $\alpha$ dynamically decay as training samples $N$ accumulate?*
- **Selected Decision:** **Option A: Inverse Exponential Decay:**
  $$\alpha(N) = \alpha_{\min} + (\alpha_0 - \alpha_{\min}) \cdot e^{-\lambda N}, \quad \text{where } \alpha_0 = 1.0, \alpha_{\min} = 0.15, \lambda = 0.005$$
- **Rationale & Specification:** At launch ($N = 0$), $\alpha = 1.0$ (100% rule-based heuristic, safe cold-start). As logged trip samples grow to $N = 500$, $\alpha$ decays smoothly toward $0.15$, smoothly transferring authority to the supervised machine learning model while retaining a 15% heuristic sanity floor.

#### 6. Cold-Start Rule-Based Scoring Formula ($RuleScore$)
*What factors and weights constitute the baseline heuristic score when $N = 0$?*
- **Selected Decision:** **Option A: Weighted Multi-Factor Heuristic:**
  $$RuleScore = 0.40 \cdot (\text{Route Overlap \%}) + 0.30 \cdot \left(1 - \frac{\text{Detour Dist}}{\text{Max Detour}}\right) + 0.20 \cdot \text{Driver Rating} + 0.10 \cdot \text{Punctuality Rate}$$
- **Rationale & Specification:** Anchors driver scoring in direct route efficiency ($70\%$ combined weight on route match and minimal detour) while rewarding driver reliability ($30\%$ combined weight on rating and historical punctuality).

#### 7. Supervised ML Classifier Architecture for Driver Scoring ($MLScore$)
*Which machine learning model will predict the probability of a successful, completed ride match?*
- **Selected Decision:** **Option A: Calibrated Logistic Regression (production default) with Random Forest as offline challenger.**
- **Rationale & Specification:** Logistic Regression is explainable, robust on small tabular datasets, and — with probability calibration — yields the meaningful probabilities that the `α·RuleScore + (1−α)·MLScore` blend and the `P(No-Show) ≥ 0.65` threshold require. Random Forest is retained as a comparison model to demonstrate non-linear capacity (`feature_importances_`) at the defense.
- **⟳ Architect revision (D2):** Ship **Logistic Regression as the production `MLScore`** and **add probability calibration (isotonic or Platt)**. Raw RF probabilities are poorly calibrated and RF overfits the small beta dataset; since downstream thresholds consume *probabilities*, calibration is mandatory, not optional. Evaluate both with cross-validated ROC-AUC **and Brier score**.

#### 8. Training Data Acquisition & Cold-Start Simulation
*Since SmartRide is starting greenfield, how will initial training data be collected or simulated for the ML models?*
- **Selected Decision:** **Option A: Synthetic Trajectory & Interaction Generator (Python simulation script).**
- **Rationale & Specification:** Generates 1,000 realistic commuter trips in Lahore based on real university corridors (Wapda Town $\to$ COMSATS, DHA $\to$ COMSATS, Gulberg $\to$ COMSATS). Simulates driver acceptance behaviors, cancellations, and traffic delays to train and validate models prior to live beta testing.

#### 9. Rider Cancellation & No-Show Risk Classifier Architecture
*What algorithm and feature set will predict whether a scheduled commuter will cancel or fail to show up?*
- **Selected Decision:** **Option A: Binary Classifier (Scikit-Learn Logistic Regression / Random Forest):**
  - *Features:* `booking_lead_time_hours`, `rider_historical_cancellation_rate`, `past_no_shows_count`, `day_of_week`, `time_of_day`, `is_rain_forecast`, `subscription_tenure_weeks`.
- **Rationale & Specification:** Evaluates behavioral signals. Commuters with a high past no-show rate or late booking modifications receive higher risk scores $P(\text{No-Show}) \in [0, 1]$.

#### 10. Proactive Mitigation Trigger for High-Risk No-Shows
*When the No-Show model outputs $P(\text{No-Show}) \ge 0.65$, what automated system actions execute?*
- **Selected Decision:** **Option A: Two-Stage Mitigation: 1) High-priority interactive push notification 60 mins before pickup requiring 1-tap confirmation; 2) Pre-alerting nearest standby driver in the backup pool.**
- **Rationale & Specification:** Transforms passive reactive cancellation into proactive resource protection. If the commuter confirms, the ride proceeds; if they do not confirm within 15 minutes, the standby backup is engaged and the driver's schedule is protected.

#### 11. Automated Driver Reassignment State Machine
*What is the failover logic when an assigned subscription driver cancels or fails to start the morning route?*
- **Selected Decision:** **Option A: 3-Tier Escalation:**
  1. Primary Driver fails to confirm trip 45 mins before pickup $\to$ alert driver.
  2. Inactive at 30 mins before pickup $\to$ system queries top-3 ranked backup drivers from the hybrid scoring pool.
  3. First backup to accept takes the subscription for the day; if none accept by 20 mins, convert to surge single broadcast.
- **Rationale & Specification:** Guarantees commuter arrival time. A 45-minute trigger gives ample buffer for backup drivers to arrive without leaving students stranded on the road.

#### 12. Probabilistic ETA & Traffic Buffer Prediction Model
*How will SmartRide calculate pick-up buffers to ensure university students arrive before the bell?*
- **Selected Decision:** **Option A: Historical Statistical Distribution:**
  $$\text{Target Departure} = \text{Desired Arrival} - (\mu_{\text{travel\_time}} + 1.65 \cdot \sigma_{\text{travel\_time}})$$
- **Rationale & Specification:** Deterministic routing engines (e.g. standard Google Maps average time) fail to capture variance, resulting in frequent late arrivals during morning traffic jams. Using $\mu + 1.65\sigma$ provides a mathematical $95\%$ confidence guarantee of on-time arrival.
- **⟳ R2 (D18):** At launch there is **no history** to compute $\mu/\sigma$ from. Seed per-segment priors from the **synthetic trajectory generator** (doc 04·Q8), then Bayesian-update each segment toward empirical statistics as real trips accumulate ($\mu_{\text{post}} = \frac{n_0\mu_{\text{prior}} + n\bar{x}}{n_0 + n}$). Same cold-start philosophy as the α-decay blend.

#### 13. Real-Time Spatial Anomaly Detection Algorithm
*How will the system detect route deviations and unscheduled stops with the target 95% accuracy?*
- **Selected Decision:** **Option A: Spatio-Temporal Corridor & Fréchet Distance:**
  1. Pre-compute polyline buffer ($\text{Corridor Radius } R = 300\text{ meters}$).
  2. Incoming GPS points snapped to road network via Google Roads API.
  3. If point is outside corridor for $\ge 3$ consecutive GPS pings ($> 45\text{ seconds}$), flag `DEVIATION_ANOMALY`.
  4. If velocity $= 0\text{ km/h}$ outside traffic zones for $> 5\text{ minutes}$, flag `UNSCHEDULED_STOP_ANOMALY`.
- **Rationale & Specification:** Mathematically robust and computationally efficient ($< 10\text{ms}$ execution per ping using Shapely polygons). Eliminates false alarms caused by temporary GPS drift while catching unauthorized vehicle diversions instantly.
- **⟳ Architect revision (D3 — reconciles proposal §9.1):** **Drop the proposal's "TensorFlow Lite for anomaly models" requirement.** The deterministic corridor + Fréchet geometry is the primary detector: it is fully explainable to examiners, needs no labeled anomaly data, has no on-device model-serving burden, and meets the proposal's "≥95% accuracy in **simulated** tests" criterion. A learned residual model may be added **only if time permits** — it is not on the critical path.
- **⟳ R2 (D11):** The **live safety hot path runs on raw GPS + Shapely corridor math only** — a 300 m corridor dwarfs ±15 m GPS jitter, so road snapping is *not required* for deviation detection and the safety pipeline never blocks on a paid third-party API's quota, latency, or billing status. Snapped geometry is added lazily (see Q14) as evidence quality, not as a detection dependency.

#### 14. Geospatial Road Snapping & Map Matching
*Raw GPS data has jitter ($\pm 15\text{m}$). How will noisy coordinates be corrected before anomaly processing?*
- **Selected Decision:** **Option A: Google Maps Roads API (`snapToRoads`) — lazy & batched, off the live path.**
- **Rationale & Specification:** Snaps raw latitude/longitude points to the geometry of the physical road, providing an accurate spatial baseline and eliminating false deviation flags near highway overpasses or parallel service roads.
- **⟳ R2 (D11):** Snapping is **deferred and batched**: raw pings are buffered (Redis stream) during the trip and snapped **at ride end** or **on-demand when an anomaly is flagged** (evidence capture for the dispatcher view and ETA-quality enrichment). Per-ping live snapping is explicitly rejected — at 1 ping/3s per driver it would exhaust the ~10k free monthly calls within days and put a paid API inside the safety loop. If Google billing becomes a blocker, a self-hosted **OSRM/Valhalla match endpoint** in the Compose stack is the free drop-in.

#### 15. Real-Time Inference Latency Budget
*What is the maximum permissible execution latency for algorithmic tasks?*
- **Selected Decision:** **Option A: Anomaly Check per GPS ping: $< 50\text{ms}$ | Hybrid Driver Scoring for 20 candidates: $< 150\text{ms}$ | DEAP Carpooling Optimization batch run: $< 3.0\text{ seconds}$.**
- **Rationale & Specification:** Real-time safety monitoring requires immediate sub-50ms processing to alert dispatchers without queue lag, while batch optimization runs asynchronously in the background.

#### 16. Batch vs. Real-Time Carpool Clustering Execution
*When does the DEAP Genetic Algorithm run to form carpool clusters?*
- **Selected Decision:** **Option A: Daily Batch Window: provisional run at 20:00, confirmation lock at 22:00, final run at 22:15 for the next day's recurring trips, freezing assignments and notifying passengers. On-demand changes use incremental heuristic matching.**
- **Rationale & Specification:** Global optimization yields significantly higher route overlap ($> 65\%$) than greedy one-by-one real-time insertions. Nightly batch execution locks vehicle rosters before morning departure.
- **⟳ R2 (D10):** Fixes a real contradiction in the prior draft: the GA ran at 20:00 while riders could skip until 22:00 (doc 03·Q4) — the optimizer consumed stale rosters. New sequence: **20:00 provisional run** (preview for dispatch), **22:00 lock** (silence = confirmed), **22:15 final run** on the locked roster, notifications immediately after. Skips between runs are exactly what the final run re-optimizes.
- **⟳ R2 (D23):** The ">65% overlap vs greedy" claim must be **demonstrated, not asserted**: the defense package includes a **greedy-insertion baseline** run over identical nightly inputs, with overlap/detour/runtime compared side by side.

#### 17. Multi-Constraint Gender Safety Enforcement in Optimization
*How does the carpool optimizer handle mixed-gender vehicles?*
- **Selected Decision:** **Option A: Partitioned Optimization: All female riders requesting "Women-Only" are isolated into a separate optimization pool with female drivers; never mixed in the same chromosome population.**
- **Rationale & Specification:** Enforcing gender safety via mathematical partitioning completely prevents infeasible cross-gender matchings by construction, reducing search space complexity and accelerating GA convergence by $\approx 40\%$.

#### 18. Model Persistence, Serialization & Retraining Seams
*How are trained Scikit-Learn models and feature scalers stored and reloaded in production?*
- **Selected Decision:** **Option A: `joblib` serialization stored in versioned model registry (`models/v1/driver_scorer.joblib`) with metadata JSON detailing training date, accuracy, and feature list.**
- **Rationale & Specification:** Standard industry serialization for Python scientific stacks. Models are loaded into FastAPI memory on startup and refreshed via zero-downtime hot reloading.

#### 19. Evaluation Metrics & Validation Protocol
*How will the AI and ML models be rigorously evaluated for the FYP defense?*
- **Selected Decision:** **Option A: Comprehensive Academic Evaluation Suite:**
  - Scoring & Cancellation Classifier: ROC-AUC, Precision, Recall, F1-Score, and Brier Score on a 20% holdout test set.
  - GA Carpooling: Route Overlap %, Detour Ratio ($\frac{\text{Actual Detour}}{\text{Direct Distance}}$), and Runtime Convergence curves across generations.
  - Anomaly Detection: Confusion Matrix on simulated deviation scenarios verifying $\ge 95\%$ accuracy.
- **Rationale & Specification:** Provides the rigorous scientific and empirical evidence demanded by university project examination rubrics.
- **⟳ R2 (D23):** Defense package additions: **greedy-insertion baseline comparison** for the GA (Q16), **weight-sensitivity analysis** across $(w_1, w_2, w_3)$ perturbations showing fitness-ranking stability, **calibration curves** (reliability diagrams) for the calibrated LR scorer and the no-show classifier (supports D2), and **generation-wise convergence plots** (best/mean fitness vs generation) for the GA.

#### 20. Python ML Libraries & Worker Infrastructure
*What Python environment and asynchronous worker setup will host the AI engine?*
- **Selected Decision:** **Option A: Python 3.12 (pinned) with `scikit-learn`, `deap`, `numpy`, `pandas`, `shapely`, `geopandas`, running background tasks via APScheduler + a `ProcessPoolExecutor` in a dedicated worker container.**
- **Rationale & Specification:** Isolates CPU-intensive genetic algorithms and ML training pipelines from the main asynchronous FastAPI event loop, ensuring real-time REST endpoints and WebSockets never experience latency spikes.
- **⟳ R2 (D17 + A3):** Deliberate team call — **APScheduler replaces Celery** to shrink the operational surface (no broker semantics to learn/debug for a 2-person team; Redis stays for cache/geo/queue). Mandatory conditions: the scheduler lives in a **dedicated worker container, never inside the FastAPI process** (an API restart must not cancel the nightly GA); job retries and observability are manual (structured logs + a `job_runs` table); the tradeoff is recorded in `ADR-0005` (Background Task Runner). Python is pinned to **3.12** (not "3.11/3.12").

---
