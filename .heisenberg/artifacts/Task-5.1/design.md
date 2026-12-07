# Task-5.1: DEAP genetic-algorithm carpool optimiser

Blueprints: final documentation FR06-01, FR06-02, UC06, TC-06, Appendix A.1-A.2; AIDR-0001; ADR-0005.

## Purpose
Replace the prototype proximity matcher (`proximity_v0`) in the matching run with the documented genetic algorithm,
engine `deap_ga_v1`. The proximity matcher stays as the greedy baseline and as the fallback if the GA raises
(the full 120 s watchdog in a process pool and the SEV-2 incident path are Task-3.7).

## Contract (pure module `app/domain/matching/ga.py`, no I/O)
- Input: candidate pairs (ride, driver) that already pass the hard predicates, each with `overlap_m` (length of the
  rider's trip that runs along the driver's route) and `detour_m`; seats left per driver; seed.
- Hard predicates, applied in SQL before the search (FR06-01, A.1 "never soft weights"): both rider ends within
  1.5 km of the driver's route (measured on geography), pickup before drop-off along the route, pickup time inside
  the driver's window (+/-15 min). Gender safety: no gender data exists yet (FR03-03 not built); the predicate is
  left as a documented hook.
- Chromosome: one gene per rider, allele = index of a feasible vehicle or -1 (unassigned), AIDR-0001 §2.1.
- Fitness, maximised (FR06-02): F = 1.0 * overlap_km - 0.5 * detour_km - 0.2 * empty_seats - 10,000 * violations.
  `empty_seats` counts unused seats in vehicles that carry at least one rider (fewer, fuller cars). A violation is
  each rider over a vehicle's capacity, or a rider on a vehicle that is not a feasible candidate for them.
- Operators (Appendix A.2): population 100, 50 generations, two-point crossover Pc 0.8, swap mutation Pm 0.15,
  tournament k 3, `random.seed(42)` in tests. One individual is seeded from the greedy plan so the GA never starts
  below the baseline; a per-gene feasible reset (rate 1/n) is added to swap mutation because swapping alone cannot
  introduce alleles missing from the initial population (deviation from the documentation, noted here).
- Output: ride -> driver plan, plus a convergence log (best fitness per generation, AIDR-0001 §2.3 item 3).

## Decision: unassigned allele vs assignment guarantee (ADR-0005 vs AIDR-0001)
Settled under the owner's instruction of 2026-12-07 (agent decides doc-vs-record conflicts). The GA keeps the -1
allele during search (AIDR-0001). After the search a deterministic repair pass places every still-unassigned rider
into the feasible vehicle with free seats and the least detour (ADR-0005 / Appendix A.1 assignment guarantee). A rider
with no feasible vehicle at all stays `unassigned` after the 22:00 lock, as today: no constraint-respecting seat exists.

## Invariants and risks
- Seat locking is unchanged: the service still takes seats under `SELECT ... FOR UPDATE`; the plan never exceeds
  `seats_left`, and the database CHECK stays the last line of defence.
- The detour limit tightens from the prototype's 2 km to the documented 1.5 km. Demo data is re-checked after the change.
- Runtime: pop 100 x 50 generations = 5,000 evaluations, linear in riders; well inside 120 s for hundreds of riders.
