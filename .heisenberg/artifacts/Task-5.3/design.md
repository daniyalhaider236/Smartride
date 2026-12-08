# Task-5.3: hybrid driver scoring with a calibrated classifier

Blueprints: documentation FR04-01..03, NFR-01 (20 candidates < 150 ms), NFR-02 (Brier < 0.15 with reliability
diagrams), AIDR-0002 (alpha-decay blend, CalibratedClassifierCV-style Platt/isotonic, shadow-mode nightly batch),
genesis 04 RuleScore weights.

## Scores (pure module `app/domain/scoring/driver_score.py`)
- RuleScore (FR04-01, genesis weights) in 0..100 for a driver and a rider's trip:
  100 * (0.40 * route_overlap + 0.30 * (1 - detour / 1.5 km) + 0.20 * rating / 5 + 0.10 * punctuality).
- MLScore = 100 * P(trip goes well), the calibrated probability from the classifier.
- Blend (FR04-03): S = a * Rule + (1 - a) * ML, a = max(0.2, 1 - N_trips / 30).
- Runtime needs no scikit-learn: the trained model is exported as JSON (feature scaling, logistic-regression
  weights, Platt sigmoid) and evaluated in plain Python, so scoring is microseconds per candidate.

## Model (`app/ml/driver_model.py`, `python -m app.ml.train_driver_model`)
- Label: a matched trip "goes well" = completed, driver on time, no safety incident.
- Driver features: completed trips (log), completion rate, punctuality rate, mean rating, safety incidents per 10
  trips, late cancellations per 10 trips.
- No real history exists yet (FR14 ratings and pickup punctuality are not built), so, as AIDR-0002 §3 says, the
  model is bootstrapped on seeded synthetic driver histories over Lahore commuting behaviour. Train/calibrate/test
  split 60/20/20, seed 42. Reported, all on the held-out test set: raw logistic regression, Platt (sigmoid) and
  isotonic calibration, and a random forest challenger (FR04-02). The shipped model is logistic regression + Platt.
- Outputs in `docs/evaluation/driver-scoring/`: summary.md (Brier, log loss, AUC per model), reliability.csv and
  reliability.png (calibration curves). scikit-learn is a dev-only dependency (training and report).

## Nightly shadow scoring (AIDR-0002 §2.3; documentation worker table "after binding run")
- Table `driver_scores` (one row per driver): n_trips, completion_rate, punctuality, rating, incidents, ml_p, alpha,
  driver-level rule part, model_version, computed_at. Worker job 22:40 PKT (after the 22:15 binding run).
- Until FR14 exists: rating defaults to 4.5/5 and punctuality to 0.9 (stated priors), completion rate and
  incidents come from real trips and safety_events.
- `rank_candidates(session, rider pair metrics)` reads stored scores and returns drivers by S: the lookup FR08
  (reassignment to the top-3 backups) will use. NFR-01 timed in a test.

## Not changed
The matcher (Tasks 5.1/3.7) is not altered: FR06-02's documented fitness has no driver-score term. Feeding S into the
GA (AIDR-0001's safety-rating term) is a later, measured change.
