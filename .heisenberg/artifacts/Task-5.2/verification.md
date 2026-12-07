# Task-5.2 verification

Command: `python -m app.domain.matching.benchmark` (10 seeds per size, seed 42 first). Output committed in
`docs/evaluation/ga-benchmark/` (summary.md, results.csv, convergence.csv, convergence.png, sensitivity.csv).

| Roster (riders x drivers) | GA Route Overlap % | Greedy insertion % | GA % of proven optimum | Greedy % of optimum | GA gain vs greedy | Ceiling for any matcher |
|---|---|---|---|---|---|---|
| 20x5 (TC-06 size) | 43.69 | 40.13 | 100.0 | 92.4 | +8.9% | +8.9% |
| 50x10 | 47.53 | 38.82 | 99.9 | 82.0 | +22.4% | +22.5% |
| 100x20 | 53.71 | 42.59 | 99.5 | 78.9 | +26.1% | +26.7% |
| 300x60 | 62.33 | 47.73 | 98.2 | 75.3 | +30.6% | +32.9% |

- NFR-02 as worded ("at least 65 percent better route overlap than greedy, with lower mean detour"): **not met**, and
  shown unreachable on these rosters: the exact optimum is at most +8.9% to +32.9% above greedy.
- Mean detour per seated rider is higher for the GA (0.95-1.11 km vs 0.72-0.90 km) because it seats 3-14% more
  riders, the extra ones having longer (still within 1.5 km) detours.
- GA runtime 0.18-4.1 s, far inside the 120 s watchdog. Convergence plateaus by generation 20-40 (convergence.png).
- Weight sensitivity (100x20): documented weights 53.71%; overlap-only 53.86% with longer detour; detour-heavy 53.71%
  with shorter detour; pooling-heavy 53.72%.
- Tests: `tests/test_benchmark.py` (4: reproducible rosters, greedy capacity, exact bound on a hand case, no engine
  above the bound and GA >= greedy and >= 95% of optimum on the TC-06 roster); full backend suite 91 passed.

Not verified: real campus rosters (none exist yet); benchmark against the development database roster.
