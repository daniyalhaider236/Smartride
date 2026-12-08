"""Rider no-show classifier at run time (Task-5.7; documentation FR07-01, UC07). Plain Python, no scikit-learn.

Logistic regression + Platt sigmoid trained offline (app/ml/train_noshow_model.py) and exported as JSON. If the model
cannot be loaded, the documented rule-based risk heuristic is used instead (UC07 exception).
"""

import json
import math
from functools import lru_cache
from pathlib import Path

MODEL_PATH = Path(__file__).with_name("noshow_model_v1.json")
FEATURES = ("lead_time_log_hours", "cancellation_rate", "past_no_shows", "dow_sin", "dow_cos", "hour_sin",
            "hour_cos", "rain_forecast", "tenure_log_weeks")
THRESHOLD = 0.65  # FR07-02


def features(lead_time_hours: float, cancellation_rate: float, past_no_shows: int, day_of_week: int,
             pickup_hour: float, rain_forecast: bool, tenure_weeks: float) -> list[float]:
    """day_of_week 0 = Monday; cyclic encodings so Sunday sits next to Monday and 23:00 next to 00:00."""
    return [math.log1p(max(lead_time_hours, 0.0)), cancellation_rate, float(min(past_no_shows, 10)),
            math.sin(2 * math.pi * day_of_week / 7), math.cos(2 * math.pi * day_of_week / 7),
            math.sin(2 * math.pi * pickup_hour / 24), math.cos(2 * math.pi * pickup_hour / 24),
            1.0 if rain_forecast else 0.0, math.log1p(max(tenure_weeks, 0.0))]


def rule_risk(cancellation_rate: float, past_no_shows: int) -> float:
    """Fallback when no model is available (UC07 exception)."""
    return min(0.95, 0.05 + 0.25 * cancellation_rate + 0.10 * min(past_no_shows, 3))


def _sigmoid(z: float) -> float:
    return 1.0 / (1.0 + math.exp(-z)) if z >= 0 else math.exp(z) / (1.0 + math.exp(z))


class NoShowModel:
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
        return _sigmoid(self.platt_a * self.logit(x) + self.platt_b)


@lru_cache
def load(path: str = str(MODEL_PATH)) -> NoShowModel | None:
    try:
        return NoShowModel(json.loads(Path(path).read_text(encoding="utf-8")))
    except (OSError, ValueError, KeyError):
        return None  # caller falls back to rule_risk
