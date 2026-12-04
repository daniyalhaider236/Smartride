# AIDR-0002: Hybrid Driver Scoring, Risk Classifier & Calibration

- **Status:** ACCEPTED
- **Date:** 2026-10-12
- **Authors:** Daniyal Haider, Umer Khalid
- **Supervisor:** Dr. Tahir Maqsood
- **Deciders:** Architecture Review Board (Daniyal Haider, Umer Khalid)
- **Supersedes:** N/A

---

## 1. Context and Problem Statement
SmartRide requires a driver evaluation and risk prediction system to rank drivers for carpool pairing and alert dispatchers to high-risk driving behaviors. 

Two critical traps exist in academic FYPs:
1. **The Cold-Start Trap:** A purely machine-learned model has zero data for newly registered university drivers.
2. **The Uncalibrated Confidence Trap (Delta D2):** Naive classifiers output pseudo-probabilities that do not reflect true statistical frequency, leading to erratic driver suspensions.

## 2. Decision Outcome
**Chosen Architecture: Hybrid Blended Scoring with Calibrated Scikit-Learn Classifiers**

### 2.1 The Blended Scoring Formula (Cold-Start Decay)
The system calculates a composite driver quality score $S_{\text{final}} \in [0, 100]$ using an $\alpha$-decay blend:
$$S_{\text{final}} = \alpha \cdot S_{\text{heuristic}} + (1 - \alpha) \cdot S_{\text{ML}}$$
Where:
- $S_{\text{heuristic}}$ is an explainable weighted baseline derived from on-time arrival rate, completion rate, and verified commuter ratings.
- $S_{\text{ML}}$ is the calibrated statistical model output.
- The decay parameter $\alpha = \max\left(0.2, 1.0 - \frac{N_{\text{trips}}}{30}\right)$ smoothly transitions a driver from 100% heuristic evaluation ($N=0$) to 80% ML-weighted evaluation as the driver reaches 30 completed trips.

### 2.2 Model Calibration & Evaluation (Delta D2, D23)
- **Classifier:** Regularized Logistic Regression / Gradient Boosting trained on historical commute telemetry and cancellation logs.
- **Probability Calibration:** The raw model is wrapped in `CalibratedClassifierCV` using Platt scaling (sigmoid) or isotonic regression.
- **Verification Metric:** Models must report **Brier Score** ($< 0.15$) and plot empirical **Reliability Diagrams (Calibration Curves)** to ensure predicted probabilities match real observed incident rates.

### 2.3 Shadow-Mode Batch Execution
To protect real-time ride dispatching from ML latency or regressions:
- Driver risk scoring runs in **shadow mode** via the nightly worker (`services/worker/app/jobs/batch_scoring.py`).
- The scores are written to the database cache and refreshed nightly. Live ride requests read precomputed scores via fast indexed database lookups with zero model runtime latency.

## 3. Consequences
- **Positive:** Smooth handling of new drivers; mathematically calibrated risk probabilities; zero runtime inference latency on the API hot path.
- **Negative:** Requires synthetic driver history generators (`scripts/seed_db.py`) to bootstrap initial offline model training before live campus deployment.
