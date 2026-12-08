"""Two-way ratings and punctuality (Task-5.9; documentation FR14-01, UC14, genesis Q3.13). Pure: no I/O.

Scores are smoothed means with a prior, so one rating cannot swing a score:
    driver rating       = (sum of stars + 5 * 4.5) / (n + 5)
    driver punctuality  = (on-time ratings + 5 * 0.9) / (n + 5)        late = tagged "late_to_pickup"
    rider punctuality   = (on-time events + 3 * 0.9) / (events + 3)    events = driver ratings + no-shows
With no data each equals its prior, which is the default the hybrid score used before FR14 (4.5 stars, 0.9).
Matching priority (Q3.13): min(1, punctuality / 0.9), floored at 0.5; a new or punctual rider is exactly 1.0.
"""

from app.domain.scoring.driver_score import DEFAULT_PUNCTUALITY, DEFAULT_RATING

RATING_WINDOW_DAYS = 90
RATE_WITHIN_DAYS = 7
DRIVER_PRIOR_N = 5
RIDER_PRIOR_N = 3
PRIORITY_FLOOR = 0.5
LATE = "late_to_pickup"

# Allowed tags per direction (genesis Q3.13 examples first). Keys are stored; labels are shown.
TAGS_FOR_DRIVER = {
    "always_on_time": "Always on time",
    "clean_vehicle": "Clean vehicle",
    "safe_driving": "Safe driving",
    "friendly": "Friendly",
    LATE: "Late to pickup",
    "reckless_driving": "Reckless driving",
}
TAGS_FOR_RIDER = {
    "always_on_time": "Always on time",
    "polite": "Polite",
    LATE: "Late to pickup",
}


def allowed_tags(rater_role: str) -> dict[str, str]:
    """Tags a rider may give a driver, or a driver may give a rider."""
    return TAGS_FOR_DRIVER if rater_role == "rider" else TAGS_FOR_RIDER


def driver_rating(star_sum: float, n: int) -> float:
    return (star_sum + DRIVER_PRIOR_N * DEFAULT_RATING) / (n + DRIVER_PRIOR_N)


def driver_punctuality(n: int, late: int) -> float:
    return ((n - late) + DRIVER_PRIOR_N * DEFAULT_PUNCTUALITY) / (n + DRIVER_PRIOR_N)


def rider_punctuality(rated: int, rated_late: int, no_shows: int) -> float:
    events = rated + no_shows
    on_time = rated - rated_late
    return (on_time + RIDER_PRIOR_N * DEFAULT_PUNCTUALITY) / (events + RIDER_PRIOR_N)


def priority(punctuality: float) -> float:
    return max(PRIORITY_FLOOR, min(1.0, punctuality / DEFAULT_PUNCTUALITY))
