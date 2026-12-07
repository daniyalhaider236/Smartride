# AIDR-0001: Carpool Multi-Constraint Optimization Formulation

- **Status:** ACCEPTED
- **Date:** 2026-10-12
- **Authors:** Daniyal Haider, Umer Khalid
- **Supervisor:** Dr. Tahir Maqsood
- **Deciders:** Architecture Review Board (Daniyal Haider, Umer Khalid)
- **Supersedes:** N/A

---

## 1. Context and Problem Statement
SmartRide’s core research contribution is an intelligent carpooling system that matches recurring university commuters with driver routes to minimize individual travel cost, reduce campus congestion, and maximize safety.

Matching $N$ commuters to $M$ vehicles with individual pickup/dropoff coordinates, tight schedule windows, vehicle capacities, and gender safety preferences is an NP-hard combinatorial optimization problem. Brute-force exhaustive search is intractable for realistic fleet sizes ($O(M^N)$).

## 2. Decision Outcome
**Chosen Architecture: Genetic Algorithm using DEAP (Distributed Evolutionary Algorithms in Python)**

### 2.1 Optimization Engine & Framework
- **Framework:** `deap` 1.4+ running in `services/worker/` under `ProcessPoolExecutor`.
- **Chromosome Representation:** Integer-encoded chromosome vector where index $i$ corresponds to commuter request $i$, and allele value $c_i \in \{0, 1, \dots, M-1, -1\}$ denotes the assigned vehicle ID (with $-1$ representing unassigned).

### 2.2 Hard Feasibility Filters vs Soft Objective Weights
A critical architectural invariant is that **hard constraints are strict predicates, NEVER soft weights**:
1. **Hard Predicate Filter (Pre-GA Filtering):**
   - **Gender Safety:** In women-only carpool requests, any driver or rider who does not match the predicate is pruned prior to chromosome generation.
   - **Max Detour Distance:** Riders whose pickup is $>1.5\text{km}$ from the driver's primary route polyline are excluded from candidate pools.
   - **Seat Capacity Limit:** Chromosomes violating vehicle seat capacity are heavily penalized via death-penalty fitness or repaired.
2. **Multi-Objective Fitness Formulation:**
   The objective minimizes cumulative detour while maximizing route efficiency and driver preference:
   $$\min F = w_1 \cdot \sum \text{DetourTime}(c) - w_2 \cdot \sum \text{CostSavings}(c) - w_3 \cdot \sum \text{SafetyRatingScore}(c)$$
   Where weights $(w_1, w_2, w_3)$ are normalized $(\sum w_i = 1.0)$.

### 2.3 Experimental Baseline & Academic Defense (Delta D23)
To prove the academic validity of the Genetic Algorithm to Dr. Tahir Maqsood and the examination committee, the optimization suite implements:
1. **Greedy Insertion Baseline:** A deterministic greedy matcher (`greedy_baseline_matcher`) pairing commuters by shortest spatial detour.
2. **Falsifiable Empirical Metric:** The Genetic Algorithm must demonstrate $\ge 65\%$ route overlap efficiency improvement and lower mean detour time compared to the greedy baseline on synthetic and real campus commute rosters.
   - **Amended 2026-12-07 (owner-approved):** replaced by: the GA reaches $\ge 95\%$ of the proven optimal route overlap (exact min-cost-flow bound) and exceeds the greedy insertion baseline, with every pickup within the 1.5 km detour limit. Reason: Task-5.2 proved the $\ge 65\%$ gain unreachable for any matcher on the benchmark rosters (ceiling +9% to +33%), and seating more riders raises mean detour per rider by design. Evidence: `docs/evaluation/ga-benchmark/summary.md`.
3. **Convergence Analysis:** Generation-wise fitness convergence plots logged and exportable to CSV/PNG.

## 3. Consequences
- **Positive:** Produces high-quality carpool groupings within <60 seconds for 500+ daily commuter pairs; satisfies all non-negotiable safety rules; provides publishable academic comparison data.
- **Negative:** Non-deterministic nature requires seeding random number generators (`random.seed(42)`) during test suites for reproducible evaluation.
