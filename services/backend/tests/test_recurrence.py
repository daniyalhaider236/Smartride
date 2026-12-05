from datetime import UTC, date, datetime

from app.domain.commutes import recurrence as r


def test_mask_round_trip():
    m = r.mask_from_weekdays(["mon", "wed", "fri"])
    assert m == 0b10101 and r.weekdays_from_mask(m) == ["mon", "wed", "fri"]


def test_deadline_is_22_pkt_previous_day():
    # 2026-12-08 service -> 2026-12-07 22:00 PKT = 17:00 UTC
    assert r.confirm_deadline(date(2026, 12, 8)) == datetime(2026, 12, 7, 17, 0, tzinfo=UTC)
    assert not r.is_locked(date(2026, 12, 8), datetime(2026, 12, 7, 16, 59, tzinfo=UTC))
    assert r.is_locked(date(2026, 12, 8), datetime(2026, 12, 7, 17, 0, tzinfo=UTC))


def test_local_today_crosses_midnight_in_pkt():
    assert r.local_today(datetime(2026, 12, 7, 19, 30, tzinfo=UTC)) == date(2026, 12, 8)


def test_service_dates_respect_mask_and_validity():
    mask = r.mask_from_weekdays(["mon", "tue"])  # 2026-12-07 is a Monday
    got = list(r.service_dates(mask, date(2026, 12, 8), date(2026, 12, 14), date(2026, 12, 1), date(2026, 12, 31)))
    assert got == [date(2026, 12, 8), date(2026, 12, 14)]


def test_distance_and_area():
    # Liberty Market to COMSATS Lahore is several km
    assert 5_000 < r.distance_metres(31.5104, 74.3436, 31.4005, 74.2101) < 20_000
    assert r.in_service_area(31.52, 74.35) and not r.in_service_area(33.68, 73.04)
