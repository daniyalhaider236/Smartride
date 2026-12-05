"""Pure recurrence and geography rules for commutes (DDR-0001, ADR-0006). No I/O.

Weekday masks use bit 0 = Monday. Local dates and times are Asia/Karachi (PKT, UTC+5,
no daylight saving). The confirm deadline for a service date is 22:00 PKT the day before.
"""

import math
from collections.abc import Iterable, Iterator
from datetime import UTC, date, datetime, time, timedelta
from zoneinfo import ZoneInfo

PKT = ZoneInfo("Asia/Karachi")
WEEKDAYS = ("mon", "tue", "wed", "thu", "fri", "sat", "sun")
LOCK_TIME = time(22, 0)
MIN_TRIP_METRES = 300.0

# Prototype service area: greater Lahore (ADR-0006). lat_min, lat_max, lng_min, lng_max.
SERVICE_AREA = (31.20, 31.75, 74.00, 74.60)


def mask_from_weekdays(days: Iterable[str]) -> int:
    mask = 0
    for d in days:
        mask |= 1 << WEEKDAYS.index(d)
    return mask


def weekdays_from_mask(mask: int) -> list[str]:
    return [d for i, d in enumerate(WEEKDAYS) if mask & (1 << i)]


def runs_on(mask: int, day: date) -> bool:
    return bool(mask & (1 << day.weekday()))


def local_today(now: datetime) -> date:
    return now.astimezone(PKT).date()


def confirm_deadline(service_date: date) -> datetime:
    """22:00 PKT on the day before the service date, as a UTC instant."""
    local = datetime.combine(service_date - timedelta(days=1), LOCK_TIME, tzinfo=PKT)
    return local.astimezone(UTC)


def is_locked(service_date: date, now: datetime) -> bool:
    return now >= confirm_deadline(service_date)


def service_dates(mask: int, start: date, end: date | None, frm: date, to: date) -> Iterator[date]:
    """Dates in [frm, to] on which a commute with this mask and validity runs."""
    day = max(start, frm)
    last = to if end is None else min(end, to)
    while day <= last:
        if runs_on(mask, day):
            yield day
        day += timedelta(days=1)


def distance_metres(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    """Great-circle distance; used only for input validation, not matching."""
    r = 6_371_008.8
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp, dl = p2 - p1, math.radians(lng2 - lng1)
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * r * math.asin(math.sqrt(a))


def in_service_area(lat: float, lng: float) -> bool:
    lat_min, lat_max, lng_min, lng_max = SERVICE_AREA
    return lat_min <= lat <= lat_max and lng_min <= lng <= lng_max
