# Task-5.3 verification

| Check | Result |
|---|---|
| `tests/test_driver_scoring.py`: RuleScore uses the documented weights (100 / 60 / detour beyond 1.5 km earns 0, never negative) | Passed |
| alpha = max(0.2, 1 - N/30) at 0, 15, 24, 30, 300 trips; new driver scored by rules only, veteran 20/80 | Passed |
| Shipped model monotonic: lower rating or more incidents -> lower probability | Passed |
| Shipped model on a fresh synthetic draw: Brier clearly below the base-rate Brier, expected calibration error < 0.03 | Passed |
| Nightly refresh for a test driver (scoped): row written with n_trips 0, alpha 1.0, defaults for rating and punctuality, model version; ranking of 20 candidates reads stored rows, best first, new driver = rule score, under 150 ms (NFR-01) | Passed |
| Worker schedule includes score_drivers at 22:40 PKT | Passed |
| Migration `f6a2b8c4d0e9` upgrade, downgrade, upgrade | Clean |
| Full backend suite | 133 passed |
| Found while running the suite and fixed (Task-3.8 code): the relay test failed about 1 run in 3 because Windows' Python clock can trail PostgreSQL's by a few ms, so a just-queued row looked not yet due; the due check now allows 1 s of clock difference | 5 of 5 repeat runs pass |
| `python -m app.ml.train_driver_model` (deterministic, seed 42): held-out split Brier 0.1476-0.1493 for all five models; shipped model on 5 fresh draws 0.1543 (sd 0.0016); oracle 0.1353; reliability diagram close to the diagonal for all models | See docs/evaluation/driver-scoring/ |
| Runtime export matches scikit-learn's calibrated predictions to 1e-9 (asserted in the training script) | Passed |

NFR-02 / FR04-02 Brier < 0.15: **not met** on the synthetic data (0.154 average). One held-out split showed 0.148,
which I first reported as met; multi-seed evaluation showed that was sampling luck, and the report now gives the
average. The gap to the 0.135 oracle is missing information, not the model (all model types agree within 0.002).
The synthetic generator was not tuned to pass.

Not verified: any real driver data (none exists; ratings and pickup punctuality need FR14). The score is not yet
used by the matcher (FR06-02 fitness has no score term) nor by reassignment (FR08, not built).
