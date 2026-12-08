"""Calibrated driver classifier at run time (Task-5.3; FR04-02, AIDR-0002 §2.2). Plain Python, no scikit-learn.

The model is trained offline (app/ml/train_driver_model.py) and exported as JSON: per-feature standardisation,
logistic-regression weights, and a Platt sigmoid fitted on a separate calibration set. predict() returns the
calibrated probability that a trip with this driver goes well (completed, on time, no safety incident).
"""

import json
import math
from functools import lru_cache
from pathlib import Path

MODEL_PATH = Path(__file__).with_name("driver_model_v1.json")
FEATURES = ("log_trips", "completion_rate", "punctuality", "rating", "incidents_per_10", "late_cancels_per_10")


def features(n_trips: int, completion_rate: float, punctuality: float, rating: float, incidents_per_10: float,
             late_cancels_per_10: float) -> list[float]:
    return [math.log1p(n_trips), completion_rate, punctuality, rating, incidents_per_10, late_cancels_per_10]


def _sigmoid(z: float) -> float:
    return 1.0 / (1.0 + math.exp(-z)) if z >= 0 else math.exp(z) / (1.0 + math.exp(z))


class DriverModel:
    def __init__(self, spec: dict):
        if tuple(spec["features"]) != FEATURES:
            raise ValueError("model was trained on different features")
        self.version = spec["version"]
        self.mean, self.scale = spec["mean"], spec["scale"]
        self.coef, self.intercept = spec["coef"], spec["intercept"]
        self.platt_a, self.platt_b = spec["platt_a"], spec["platt_b"]

    def logit(self, x: list[float]) -> float:
        return self.intercept + sum(c * (v - m) / s for c, v, m, s in zip(self.coef, x, self.mean, self.scale,
                                                                            strict=True))

    def predict(self, x: list[float]) -> float:
        """Calibrated probability (Platt scaling on the raw logit)."""
        return _sigmoid(self.platt_a * self.logit(x) + self.platt_b)


@lru_cache
def load(path: str = str(MODEL_PATH)) -> DriverModel:
    return DriverModel(json.loads(Path(path).read_text(encoding="utf-8")))
