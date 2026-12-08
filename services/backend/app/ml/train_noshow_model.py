"""Train and evaluate the rider no-show classifier (Task-5.7; FR07-01, TC-07 step 1, NFR-02). Dev-only.
Run: `python -m app.ml.train_noshow_model [--out DIR]`.

No labelled rider history exists yet, so the data are seeded synthetic rider histories: each rider has a hidden
flakiness; their record (past no-shows, cancellation rate, tenure) reflects it noisily, and each ride's outcome also
depends on lead time, early pickups, Fridays and rain. Split 60/20/20, seed 42. Writes app/ml/noshow_model_v1.json and
docs/evaluation/noshow/ (summary.md, reliability.csv, reliability.png).
"""

import argparse
import csv
import json
from pathlib import Path

import numpy as np
from sklearn.calibration import calibration_curve
from sklearn.ensemble import RandomForestClassifier
from sklearn.isotonic import IsotonicRegression
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import brier_score_loss, log_loss, roc_auc_score
from sklearn.preprocessing import StandardScaler

from app.ml import noshow_model as nm

SEED = 42
VERSION = "noshow_lr_platt_v1"


def _logit(p):
    return np.log(p / (1 - p))


def synthetic(n: int, seed: int = SEED, return_p: bool = False):
    rng = np.random.default_rng(seed)
    flaky = rng.beta(1.2, 9.0, n)  # hidden tendency to not show, mean ~0.12
    rides_so_far = rng.geometric(1 / 40, n) - 1
    past_ns = rng.poisson(flaky * rides_so_far * 0.6)
    cancel = np.clip(rng.beta(1 + 6 * flaky * 4, 12, n), 0, 1)
    tenure_weeks = rides_so_far / rng.uniform(4, 10, n)
    lead = rng.lognormal(np.log(10), 0.8, n)  # hours between the last change to the ride and pickup
    dow = rng.integers(0, 6, n)  # Mon-Sat commuting days
    hour = rng.choice([6.5, 7.0, 7.5, 8.0, 8.5, 16.0, 17.0, 18.0], n)
    rain = rng.random(n) < 0.12
    z = (_logit(np.clip(flaky, 1e-3, 0.95)) + 0.9 * rain + 0.5 * (hour < 7.25) + 0.35 * (dow == 4)
         - 0.25 * np.log1p(lead) + 0.6)
    p = 1 / (1 + np.exp(-z))
    y = (rng.random(n) < p).astype(int)
    x = np.array([nm.features(lead[i], cancel[i], int(past_ns[i]), int(dow[i]), float(hour[i]), bool(rain[i]),
                              float(tenure_weeks[i])) for i in range(n)])
    return (x, y, p) if return_p else (x, y)


def _metrics(y, p) -> dict:
    return {"brier": round(float(brier_score_loss(y, p)), 4), "log_loss": round(float(log_loss(y, p)), 4),
            "auc": round(float(roc_auc_score(y, p)), 4)}


def main(argv=None) -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--out", default="../../docs/evaluation/noshow")
    ap.add_argument("--n", type=int, default=20_000)
    args = ap.parse_args(argv)
    x, y = synthetic(args.n)
    i1, i2 = int(0.6 * len(y)), int(0.8 * len(y))
    xtr, ytr, xca, yca, xte, yte = x[:i1], y[:i1], x[i1:i2], y[i1:i2], x[i2:], y[i2:]
    scaler = StandardScaler().fit(xtr)
    lr = LogisticRegression(C=1.0, max_iter=2000).fit(scaler.transform(xtr), ytr)
    raw = lambda a: lr.decision_function(scaler.transform(a))  # noqa: E731
    platt = LogisticRegression(C=1e6, max_iter=1000).fit(raw(xca).reshape(-1, 1), yca)
    iso = IsotonicRegression(out_of_bounds="clip").fit(1 / (1 + np.exp(-raw(xca))), yca)
    rf = RandomForestClassifier(n_estimators=300, min_samples_leaf=20, random_state=SEED, n_jobs=-1).fit(xtr, ytr)
    preds = {
        "Logistic regression (raw)": 1 / (1 + np.exp(-raw(xte))),
        "Logistic regression + Platt (shipped)": platt.predict_proba(raw(xte).reshape(-1, 1))[:, 1],
        "Logistic regression + isotonic": iso.predict(1 / (1 + np.exp(-raw(xte)))),
        "Random forest (challenger)": rf.predict_proba(xte)[:, 1],
        "Rule-based fallback (UC07)": np.array([nm.rule_risk(r[1], int(r[2])) for r in xte]),
    }
    results = {k: _metrics(yte, p) for k, p in preds.items()}
    spec = {"version": VERSION, "features": list(nm.FEATURES), "mean": scaler.mean_.tolist(),
            "scale": scaler.scale_.tolist(), "coef": lr.coef_[0].tolist(), "intercept": float(lr.intercept_[0]),
            "platt_a": float(platt.coef_[0][0]), "platt_b": float(platt.intercept_[0]),
            "trained_on": f"synthetic n={args.n} seed={SEED}"}
    nm.MODEL_PATH.write_text(json.dumps(spec, indent=2) + "\n", encoding="utf-8")
    shipped = nm.NoShowModel(spec)
    assert np.allclose([shipped.predict(list(r)) for r in xte[:200]],
                       preds["Logistic regression + Platt (shipped)"][:200], atol=1e-9), "export mismatch"

    fresh, oracle, base_b, flagged, rates = [], [], [], [], []
    for s in range(1, 6):
        xf, yf, pf = synthetic(args.n, seed=1000 + s, return_p=True)
        pp = np.array([shipped.predict(list(r)) for r in xf])
        fresh.append(float(brier_score_loss(yf, pp)))
        oracle.append(float(np.mean(pf * (1 - pf))))
        base_b.append(float(yf.mean() * (1 - yf.mean())))
        rates.append(float(yf.mean()))
        hi = pp >= nm.THRESHOLD
        flagged.append((float(hi.mean()), float(yf[hi].mean()) if hi.any() else float("nan")))
    mb, sb, mo, mbase = np.mean(fresh), np.std(fresh), np.mean(oracle), np.mean(base_b)
    skill = 1 - mb / mbase
    share_hi, rate_hi = np.nanmean([f[0] for f in flagged]), np.nanmean([f[1] for f in flagged])

    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    curves = {}
    with (out / "reliability.csv").open("w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["model", "mean_predicted", "observed_rate"])
        for k, p in preds.items():
            obs, pred = calibration_curve(yte, p, n_bins=10, strategy="quantile")
            curves[k] = (pred, obs)
            for a, b in zip(pred, obs, strict=True):
                w.writerow([k, round(float(a), 4), round(float(b), 4)])
    _plot(out, curves)
    weights = ", ".join(f"{k} {v:+.2f}" for k, v in zip(nm.FEATURES, lr.coef_[0], strict=True))
    lines = [
        "# Rider no-show classifier: calibration report (Task-5.7, FR07)", "",
        f"Generated by `python -m app.ml.train_noshow_model`: {args.n} synthetic rides (seed {SEED}), split 60/20/20 "
        f"train / calibrate / test; metrics on {len(yte)} held-out rides. No-show rate in the test set: "
        f"{yte.mean():.3f}.", "",
        "| Model | Brier (target < 0.15) | Log loss | AUC |", "|---|---|---|---|",
        *[f"| {k} | {v['brier']} | {v['log_loss']} | {v['auc']} |" for k, v in results.items()], "",
        f"Shipped model on 5 fresh draws (seeds 1001-1005): Brier {mb:.4f} (sd {sb:.4f}); always predicting the "
        f"average no-show rate scores {mbase:.4f}; the best any model could reach (oracle knowing each ride's true "
        f"probability) is {mo:.4f}. Skill over the constant guess: {skill:.1%}.", "",
        f"NFR-02 Brier < 0.15: **{'met' if mb < 0.15 else 'not met'}** ({mb:.3f}). Note: with a no-show rate near "
        f"{np.mean(rates):.0%} even a constant guess scores about {mbase:.3f}, so the documented threshold says "
        "little on its own; the skill score and the reliability diagram are the meaningful checks.", "",
        f"At the FR07-02 threshold (P >= {nm.THRESHOLD}): {share_hi:.1%} of rides are flagged for a reminder, and "
        f"{rate_hi:.0%} of the flagged rides are real no-shows.", "",
        f"Logistic-regression weights (standardised; positive = more likely to no-show): {weights}.", "",
        "Synthetic data, not tuned to pass; rain is part of the model but has no live source yet (weather adapter "
        "not chosen). Re-check on real ride logs.",
    ]
    (out / "summary.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print((out / "summary.md").read_text(encoding="utf-8"))


def _plot(out: Path, curves: dict) -> None:
    try:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
    except ImportError:
        return
    fig, ax = plt.subplots(figsize=(6.4, 5.4))
    ax.plot([0, 1], [0, 1], linestyle=":", color="grey", label="perfectly calibrated")
    for k, (pred, obs) in curves.items():
        ax.plot(pred, obs, marker="o", markersize=3, label=k)
    ax.set_xlabel("mean predicted probability of a no-show")
    ax.set_ylabel("observed share of no-shows")
    ax.set_title("Reliability diagram (held-out synthetic rides)")
    ax.legend(fontsize=7, loc="upper left")
    fig.tight_layout()
    fig.savefig(out / "reliability.png", dpi=120)
    plt.close(fig)


if __name__ == "__main__":
    main()
