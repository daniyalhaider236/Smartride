# Task-5.1 verification

| Check | Result |
|---|---|
| `tests/test_ga.py` (10): hyperparameters equal Appendix A.2; capacity and candidate predicates never broken; same seed gives the same plan; never worse than the greedy baseline; every rider with a free feasible seat placed; rider with no candidate stays unassigned; pools riders into one car where greedy spreads them; empty instances; global `random` state untouched | 10 passed |
| `tests/test_matching.py` new test: run uses `deap_ga_v1`; with the GA forced to raise, `proximity_v0` plans, the second rider still gets a seat, job run logged SEV-2 | Passed |
| Full backend suite | 81 passed (one existing assertion updated: engine name `proximity_v0` -> `deap_ga_v1`) |
| Demo data at the documented 1.5 km limit vs the prototype's 2 km (read-only query, outbound, Tue-Sun 8-13 Dec) | Same riders have candidates: 12/12/12/12/9/0 at both limits |
| Run time, seed 42 (TC-06 roster 20x5; larger synthetic 200x40, 500x100) | 0.15 s / 0.70 s / 1.76 s, far inside the 120 s watchdog |
| Quality vs greedy, same rosters (overlap km, mean detour km) | 20x5: 145.8 vs 107.7 overlap (+35%), detour 0.85 vs 0.78. 200x40: 802.6 vs 796.0. 500x100: 2101.0 vs 2093.8, equal detour. Same riders placed in all cases |

Not verified: the documented ">= 65% route-overlap improvement over greedy" (NFR-02, TC-06 step 4). The measured gain is
+35% on the TC-06-sized roster and about +1% on large ones. Measuring and, if needed, tuning this against seeded
Lahore rosters is Task-5.2. Gender predicate untested: no gender data exists yet (FR03-03).
