# AI and Optimization

Tags and source codes: [README.md](README.md).

## 1. Inventory

| Capability | Type | Runs in | Standing |
|---|---|---|---|
| Carpool grouping | Genetic algorithm (DEAP) | Worker | [A] AIDR-0001 |
| Greedy matcher | Deterministic heuristic | Worker | [A] ADR-0005 |
| Driver scoring and risk | Heuristic + calibrated classifier | Worker, batch | [A] AIDR-0002 |
| No-show risk | Calibrated binary classifier | Worker | [G] only (G-10) |
| ETA buffer | Statistics | unspecified | [G] only (G-11) |
| Route anomaly | **Deterministic geometry, not ML** | Backend, live | [A] AIDR-0003 |

## 2. Carpool genetic algorithm

**Timing [A]:** provisional 20:00, lock 22:00, binding 22:15, 120 s watchdog.

**Inputs [I from rules]:** locked riders (pickup, dropoff, time window, women-only), available verified drivers (route, window, seats, tolerance), precomputed scores.

**Encoding [A]:** gene i = vehicle for commuter i; −1 unassigned. Genesis Q4.1 uses 0 for unassigned; AIDR wins.

**Hard filters [A]:** gender predicate; pickup within 1.5 km of driver route; seat capacity (death penalty or repair). Time-window overlap required by PROP and FR06-01.

**Fitness [A]:** min F = w1·ΣDetourTime − w2·ΣCostSavings − w3·ΣSafetyRating, Σw = 1. Weight values are not ratified (C-01). Genesis alternative: max 1.0·overlap − 0.5·detour − 0.2·empty seats − 10,000 per violation. These optimise different things.

**Operators [G] Q4.4:** population 100, generations 50, two-point crossover 0.8, swap mutation 0.15, tournament 3. Test seed 42 [A].

**Outputs [A]:** assignments plus push; `job_runs` record; convergence data exportable to CSV/PNG.

**Evaluation [A]:** greedy-insertion baseline on identical input; at least 65% overlap-efficiency improvement and lower mean detour (T-08). Also weight sensitivity (D23).

**Fallback [A]:** crash, memory failure or timeout → `greedy_baseline_matcher()` (proximity along driver routes with `ST_DWithin`), SEV-2, dispatcher alert `ALGORITHM_FALLBACK`, notices before 22:30.

**Gaps [I]:** pickup order and drop-off sequence; outbound versus return legs; solo riders; unassignable riders (B-07); empty or tiny pools; women-only pool with no driver; worker down at run time (T-13); how cost savings is computed without agreed fares; one driver with multiple waves.

[I] With a population of 100 over 50 generations on pilot-size rosters, runtime is unlikely to be the problem. Correct decoding and feasibility are.

## 3. Driver scoring [A]

S = α·S_heuristic + (1−α)·S_ML, 0–100; α = max(0.2, 1 − N_trips/30).

| Item | Content |
|---|---|
| Heuristic inputs | On-time arrival, completion, verified ratings (C-03) |
| Model | Regularised logistic regression or gradient boosting on telemetry and cancellation logs |
| Calibration | `CalibratedClassifierCV`, sigmoid or isotonic |
| Metrics | Brier below 0.15, reliability diagrams; Genesis adds ROC-AUC, precision, recall, F1 on 20% holdout |
| Execution | Nightly batch, stored; no inference on request path |
| Bootstrap | Synthetic history from `scripts/seed_db.py` / generator |
| Output use | Ranking for pairing; dispatcher risk alerts |

Open: label definition, score scale of the probability, promotion gate, fairness review, suspension policy (G-12).

## 4. No-show prediction [G]

Features: booking lead time, historical cancellation rate, past no-shows, weekday, time, rain forecast, subscription tenure. Output P in [0,1]. Threshold 0.65 triggers mitigation. Model unavailable: rule-based heuristic (UC07), which is not defined. For a recurring subscription "booking lead time" needs a definition [I].

## 5. ETA buffer [G]

Departure = desired arrival − (μ + 1.65σ). Priors from synthetic trajectories, updated μ = (n0·μ0 + n·x̄)/(n0 + n) (D18); σ update unspecified. [I] 1.65σ means about 95% on time only if travel times are near normal; traffic is usually skewed, so coverage should be measured. Target: 20% fewer late arrivals than distance/speed estimates.

## 6. Route anomaly engine [A]

| Aspect | Specification |
|---|---|
| Input | Live GPS: position, time, speed; planned route polyline; scheduled zones |
| Corridor | 300 m buffer, metric (T-01) |
| Deviation | Continuously outside for at least 60 s |
| Stop | Under 3 km/h for at least 300 s outside zones |
| Output | `DEVIATION_ANOMALY` or `UNSCHEDULED_STOP` incident |
| Sequence | Commit, then dispatcher socket and commuter push |
| External calls | None on the hot path |
| Snapping | Later, batch, for evidence |
| Latency | Under 50 ms per ping |
| Evaluation | At least 95% accuracy on simulated scenarios (T-09) |

Failure handling [I], none of it fully documented: poor GPS accuracy, gaps in pings (no data is not "safe"; raise a stale-signal condition), re-entry and repeat-alert suppression, missing route polyline, legitimate detours, restart losing timers (T-04), carpool reroute after reassignment.

## 7. Dependency rule

SOS, booking and seat integrity must never depend on a model or on the worker. The documents are consistent with this: SOS is a backend and device function, and scores are precomputed.

## 8. Defense evidence package (D23, FINAL 4.2.3)

Brier and calibration curves; anomaly confusion matrix; GA versus greedy overlap, detour and runtime; convergence plots; weight sensitivity; ETA lateness study; SUS and Likert survey. [I] Label all synthetic-data results as such.
