# Task-5.7 verification (documentation FR07, TC-07)

| Check (TC-07 step) | Result |
|---|---|
| `python -m app.ml.train_noshow_model` (seed 42): shipped LR + Platt on 5 fresh draws Brier 0.1207 (sd 0.0011); constant guess 0.1312; oracle 0.1130; skill 8.0%; reliability diagram in docs/evaluation/noshow/; rule fallback Brier 0.140 | See report |
| Step 1 (`tests/test_noshow.py`): fresh draw Brier < 0.15 and below the constant guess, calibration error < 0.03; more past no-shows, rain or cancellations raise P | Passed |
| UC07 exception: missing model file -> rule-based risk | Passed |
| Step 2: rider injected at P = 0.70 -> reminder at 60 minutes before pickup (not at 61), sent once; ride list shows `coming_check: true` | Passed |
| Step 3: 15 minutes without an answer -> standby pre-alert (not at 14) to the nearest other driver on that weekday (never the assigned driver); recorded on the risk row | Passed |
| Step 4: "I'm coming" (POST /rides/{id}/coming) within 15 minutes -> no standby alert, flag cleared | Passed |
| Low-risk ride (P = 0.30) -> no reminder | Passed |
| Worker: score_noshow at 22:41 PKT, noshow_tick every 60 s; migration `a7c3e9f1b5d8` up/down/up | Passed / clean |
| Full backend suite 139 passed; mobile analyze clean, 38 tests (new: "I'm coming" card) | All passed |
| A first version of the step 3 test assumed which of two same-route drivers matching would pick (flaked 2 in 6); the test now takes the standby as the driver who is not assigned | 6 of 6 repeat runs pass |

Honest notes:
- NFR-02 Brier < 0.15 is met (0.121), but with no-shows around 16% even a constant guess scores 0.131, so the
  threshold proves little; the skill over the constant guess (8%) and the calibration are the meaningful checks.
- Synthetic data, not tuned to pass. The rain feature has no live source (a weather service is a new external
  dependency: owner decision); risk rows record `rain_known = false`.
- Not checked on the phone (needs a high-risk ride inside its 60-minute window); covered by widget and API tests.
- The standby driver is only alerted; moving the rider to them is FR08 (reassignment, not built).
