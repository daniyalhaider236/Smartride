# Task-5.2: GA versus greedy baseline benchmark (defence package)

Blueprints: documentation NFR-02 ("GA shall beat the greedy baseline by at least 65 percent route-overlap
efficiency with lower mean detour"), TC-06 step 4, AIDR-0001 §2.3, genesis 04 D23 ("demonstrated, not asserted";
greedy one-by-one real-time insertions; weight-sensitivity; convergence plots; Route Overlap %, Detour Ratio).

## Baseline
`greedy_insertion`: riders are placed one at a time in the order their requests arrived (seeded order), each into the
least-detour feasible vehicle that still has a seat, never revisited. This is the real-time insertion that the
genesis record compares against. It is not the fallback matcher (`greedy_baseline_matcher`, hardest-first), which
uses the whole night's roster and is a stronger baseline; it is reported as a second column so nothing is hidden.

## Metrics (per roster, both engines, identical inputs)
- Route Overlap % = shared km of placed riders / direct trip km of all riders who asked (unplaced riders count 0).
- Overlap improvement = (GA - greedy) / greedy on Route Overlap %.
- Mean detour km and Detour Ratio = detour / direct trip distance, over placed riders.
- Riders placed, vehicles used, seat occupancy, runtime.

## Rosters
Synthetic Lahore commutes to COMSATS Lahore from the documented feeder corridors (Wapda Town, Johar Town, DHA,
Gulberg, Model Town, Township). Planar metres from an equirectangular projection centred on Lahore (no degree
buffering). Feasibility is the same as production: both rider ends within 1.5 km of the driver's straight route,
pickup before drop-off along it, pickup time inside the driver's window +/- 15 min. Sizes: the TC-06 roster
(20 commuters, 5 drivers, seed 42), plus 50x10, 100x20 and 300x60, each over 10 seeds.

## Outputs
`python -m app.domain.matching.benchmark` writes `docs/evaluation/ga-benchmark/`: results.csv, summary.md,
convergence.csv, convergence.png, sensitivity.csv. Weights become an optional argument of `ga.optimise` (default
the documented 1.0/0.5/0.2) for the sensitivity sweep. matplotlib is added as a dev-only dependency for the PNG.

## Honesty rule
The summary states the measured numbers and whether NFR-02 is met. Hyperparameters stay at Appendix A.2; nothing is
tuned to the benchmark without saying so.

## Change to the Task-5.1 GA found by this benchmark
The first run showed the GA no better than its greedy seed and insensitive to weights: most random offspring broke a
hard constraint and were discarded by the penalty. Offspring are now repaired before scoring (Lamarckian repair, which
AIDR-0001 §2.2 allows: "heavily penalized via death-penalty fitness or repaired"). Appendix A.2 settings unchanged.

## Exact optimum (added)
`max_overlap_bound` computes the maximum Route Overlap % any matcher can reach on a roster (min-cost flow over all
capacity-respecting assignments). It turns "is +65% reachable?" into a fact per roster and gives "% of optimum".
