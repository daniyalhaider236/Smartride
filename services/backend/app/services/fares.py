"""Fare negotiation and the simulated wallet (Task-2.6; documentation FR09-01..03, UC09, TC-09).

A session per assigned ride: Market-Fair baseline first (FR09-01), then rider offer / driver accept-counter-reject /
rider accept-or-offer-again; either side may let the baseline stand (UC09 alternative). Bids more than 30 % off the
baseline are flagged for the console audit view (FR09-02, Q1.11). Agreement writes the fare once on the ride and
appends escrow entries plus the weekly cash-settlement row (FR09-03). A driver reject returns the ride to the pool
(activity fig 3.2.10): the seat is released under the trip row lock.
"""

import uuid
from datetime import datetime

from sqlalchemy import func, select, text
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.envelope import AppError, ErrorCode
from app.db.models import (DailyRideInstance, FareBid, FareSession, Trip, TripMember, User, Vehicle, WalletEntry,
                           WeeklySettlement)
from app.domain.billing import fare as fx
from app.domain.commutes import recurrence as rec
from app.services import outbox
from app.services.trips import first_name

MAX_FARE = 20_000

# The rider's stretch of the driver's route (geography, metres); straight line if the trip has no route.
_DISTANCE = text("""
SELECT CASE WHEN t.route_line IS NULL THEN ST_Distance(p::geography, d::geography)
            ELSE greatest(ST_Length(t.route_line::geography)
                          * (ST_LineLocatePoint(t.route_line, d) - ST_LineLocatePoint(t.route_line, p)),
                          ST_Distance(p::geography, d::geography) * 0.5) END AS metres
FROM daily_ride_instances r
JOIN trips t ON t.id = r.trip_id
JOIN recurring_subscriptions s ON s.id = r.subscription_id,
LATERAL (SELECT CASE WHEN r.leg = 'return' THEN s.dropoff_geom ELSE s.pickup_geom END AS p,
                CASE WHEN r.leg = 'return' THEN s.pickup_geom ELSE s.dropoff_geom END AS d) x
WHERE r.id = :ride
""")


def _bid_view(b: FareBid) -> dict:
    return {"by": b.by_role, "action": b.action, "amount_pkr": b.amount_pkr,
            "deviation_pct": None if b.deviation is None else round(b.deviation * 100, 1), "flagged": b.flagged,
            "at": b.created_at.isoformat()}


async def view(session: AsyncSession, s: FareSession, viewer: uuid.UUID) -> dict:
    bids = (await session.execute(select(FareBid).where(FareBid.session_id == s.id)
                                  .order_by(FareBid.seq))).scalars().all()
    ride = await session.get(DailyRideInstance, s.ride_id)
    other = await session.get(User, s.driver_id if viewer == s.rider_id else s.rider_id)
    return {
        "id": str(s.id), "ride_id": str(s.ride_id), "trip_id": str(s.trip_id),
        "role": "rider" if viewer == s.rider_id else "driver", "with": first_name(other),
        "service_date": ride.service_date.isoformat(), "leg": ride.leg, "pickup_time": ride.pickup_time.strftime("%H:%M"),
        "distance_km": round(s.distance_m / 1000, 1), "fuel_price": s.fuel_price,
        "fuel_cost_pkr": s.fuel_cost_pkr, "fair_low_pkr": s.fair_low_pkr, "fair_high_pkr": s.fair_high_pkr,
        "market_fair_pkr": s.market_fair_pkr, "status": s.status, "agreed_pkr": s.agreed_pkr,
        "turn": _turn(s, bids), "bids": [_bid_view(b) for b in bids],
    }


def _turn(s: FareSession, bids: list[FareBid]) -> str | None:
    """Who acts next: the driver answers a rider offer; the rider answers a counter or opens."""
    if s.status != "open":
        return None
    last = next((b for b in reversed(bids) if b.action in ("offer", "counter")), None)
    return "driver" if last is not None and last.action == "offer" else "rider"


async def _lock(session: AsyncSession, session_id: uuid.UUID) -> FareSession:
    s = (await session.execute(select(FareSession).where(FareSession.id == session_id).with_for_update())
         ).scalar_one_or_none()
    if s is None:
        raise AppError(ErrorCode.NOT_FOUND, "Fare not found.")
    return s


async def open_for_ride(session: AsyncSession, user: User, ride_id: uuid.UUID, now: datetime) -> dict:
    """The rider's session for this ride, created with its baseline on first look (TC-09 step 1)."""
    ride = await session.get(DailyRideInstance, ride_id)
    if ride is None or ride.rider_id != user.id:
        raise AppError(ErrorCode.NOT_FOUND, "Ride not found.")
    existing = (await session.execute(select(FareSession).where(FareSession.ride_id == ride.id))).scalar_one_or_none()
    if existing is not None:
        return await view(session, existing, user.id)
    if ride.status != "assigned" or ride.trip_id is None:
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "The fare opens once you are matched with a driver.")
    trip = await session.get(Trip, ride.trip_id)
    vehicle = await session.get(Vehicle, trip.vehicle_id)
    metres = float((await session.execute(_DISTANCE, {"ride": ride.id})).scalar_one())
    price = get_settings().fuel_price_pkr_per_litre
    b = fx.baseline(metres, vehicle.engine_cc, price)
    await session.execute(insert(FareSession).values(
        id=uuid.uuid4(), ride_id=ride.id, trip_id=trip.id, rider_id=ride.rider_id, driver_id=trip.driver_id,
        distance_m=metres, fuel_cost_pkr=b.fuel_cost, fair_low_pkr=b.fair_low, fair_high_pkr=b.fair_high,
        market_fair_pkr=b.market_fair, fuel_price=price, created_at=now,
    ).on_conflict_do_nothing(index_elements=["ride_id"]))
    s = (await session.execute(select(FareSession).where(FareSession.ride_id == ride.id))).scalar_one()
    return await view(session, s, user.id)


async def mine(session: AsyncSession, user: User, status: str | None) -> list[dict]:
    col = FareSession.driver_id if user.active_role == "driver" else FareSession.rider_id
    q = select(FareSession).where(col == user.id)
    if status:
        q = q.where(FareSession.status == status)
    rows = (await session.execute(q.order_by(FareSession.created_at.desc()).limit(50))).scalars().all()
    return [await view(session, s, user.id) for s in rows]


async def get(session: AsyncSession, user: User, session_id: uuid.UUID) -> dict:
    s = await session.get(FareSession, session_id)
    if s is None or user.id not in (s.rider_id, s.driver_id):
        raise AppError(ErrorCode.NOT_FOUND, "Fare not found.")
    return await view(session, s, user.id)


async def act(session: AsyncSession, user: User, session_id: uuid.UUID, action: str, amount: int | None,
              now: datetime) -> dict:
    s = await _lock(session, session_id)
    if user.id not in (s.rider_id, s.driver_id):
        raise AppError(ErrorCode.NOT_FOUND, "Fare not found.")
    role = "rider" if user.id == s.rider_id else "driver"
    if s.status != "open":
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "This fare is already settled.", {"status": s.status})
    trip = await session.get(Trip, s.trip_id)
    if trip.status != "planned" or trip.driver_id != s.driver_id:
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "Bidding is closed for this trip.")
    bids = (await session.execute(select(FareBid).where(FareBid.session_id == s.id)
                                  .order_by(FareBid.seq))).scalars().all()
    turn = _turn(s, bids)
    last = next((b for b in reversed(bids) if b.action in ("offer", "counter")), None)
    allowed = {"rider": {"offer", "accept", "baseline"}, "driver": {"counter", "accept", "reject", "baseline"}}[role]
    if action not in allowed:
        raise AppError(ErrorCode.VALIDATION_ERROR, f"A {role} cannot '{action}' here.")
    if action != "baseline" and turn != role:
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "Waiting for the other side to answer.", {"turn": turn})
    if action == "accept" and (last is None or last.by_role == role):
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "There is nothing to accept yet.")

    if action in ("offer", "counter"):
        if amount is None or not fx.MIN_FARE <= amount <= MAX_FARE:
            raise AppError(ErrorCode.VALIDATION_ERROR, f"Enter an amount between {fx.MIN_FARE} and {MAX_FARE} PKR.")
        dev = fx.deviation(amount, s.market_fair_pkr)
        flag = fx.flagged(amount, s.market_fair_pkr)
        session.add(FareBid(id=uuid.uuid4(), session_id=s.id, seq=len(bids) + 1, by_role=role, action=action,
                            amount_pkr=amount, deviation=dev, flagged=flag, created_at=now))
        s.flagged = s.flagged or flag
        to = s.driver_id if role == "rider" else s.rider_id
        word = "offers" if action == "offer" else "counters with"
        await outbox.enqueue(session, to, "fare", f"{first_name(user)} {word} PKR {amount}",
                             f"Fair range PKR {s.fair_low_pkr}-{s.fair_high_pkr}. Open SmartRide to answer.",
                             f"fare:{s.id}:{len(bids)}", {"fare_id": str(s.id), "route": "/rides"})
    elif action == "reject":
        session.add(FareBid(id=uuid.uuid4(), session_id=s.id, seq=len(bids) + 1, by_role=role, action="reject",
                            created_at=now))
        await _return_to_pool(session, s, trip, now)
    else:  # accept the other side's last amount, or let the baseline stand
        agreed = last.amount_pkr if action == "accept" else s.market_fair_pkr
        dev = fx.deviation(agreed, s.market_fair_pkr)
        session.add(FareBid(id=uuid.uuid4(), session_id=s.id, seq=len(bids) + 1, by_role=role, action=action,
                            amount_pkr=agreed, deviation=dev, flagged=fx.flagged(agreed, s.market_fair_pkr),
                            created_at=now))
        await _agree(session, s, agreed, now)
    await session.flush()
    return await view(session, s, user.id)


async def _agree(session: AsyncSession, s: FareSession, amount: int, now: datetime) -> None:
    ride = (await session.execute(select(DailyRideInstance).where(DailyRideInstance.id == s.ride_id)
                                  .with_for_update())).scalar_one()
    if ride.fare_agreed_pkr is not None:
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "The fare for this ride is already agreed.")
    ride.fare_agreed_pkr, ride.fare_agreed_at = amount, now
    s.status, s.agreed_pkr, s.closed_at = "agreed", amount, now
    s.flagged = s.flagged or fx.flagged(amount, s.market_fair_pkr)
    week = fx.week_start(ride.service_date)
    res = await session.execute(insert(WeeklySettlement).values(
        id=uuid.uuid4(), week_start=week, driver_id=s.driver_id, rider_id=s.rider_id, amount_pkr=amount, rides=1,
    ).on_conflict_do_update(constraint="uq_settlement_week_pair", set_={
        "amount_pkr": WeeklySettlement.amount_pkr + amount, "rides": WeeklySettlement.rides + 1},
        where=WeeklySettlement.status == "open").returning(WeeklySettlement.id))
    settlement_id = res.scalar_one_or_none()
    if settlement_id is None:
        raise AppError(ErrorCode.CONFLICT, "That week's cash is already settled; agree the fare in person.")
    session.add_all([
        WalletEntry(id=uuid.uuid4(), user_id=s.rider_id, ride_id=ride.id, settlement_id=settlement_id,
                    entry="escrow_hold", amount_pkr=-amount, week_start=week, created_at=now),
        WalletEntry(id=uuid.uuid4(), user_id=s.driver_id, ride_id=ride.id, settlement_id=settlement_id,
                    entry="escrow_credit", amount_pkr=amount, week_start=week, created_at=now),
    ])
    for who in (s.rider_id, s.driver_id):
        await outbox.enqueue(session, who, "fare", f"Fare agreed: PKR {amount}",
                             f"For the {ride.pickup_time.strftime('%H:%M')} ride on {ride.service_date:%a %d %b}. "
                             "Pay in cash at the weekly settlement.", f"fare:{s.id}:agreed:{who}",
                             {"fare_id": str(s.id), "route": "/rides"})


async def _return_to_pool(session: AsyncSession, s: FareSession, trip: Trip, now: datetime) -> None:
    """Driver reject (activity fig 3.2.10): the ride leaves the trip; matching can place it again."""
    trip = (await session.execute(select(Trip).where(Trip.id == trip.id).with_for_update())).scalar_one()
    member = (await session.execute(select(TripMember).where(
        TripMember.trip_id == trip.id, TripMember.ride_instance_id == s.ride_id, TripMember.status != "removed")
        .with_for_update())).scalar_one_or_none()
    if member is not None:
        member.status = "removed"
        trip.active_seats -= 1
    ride = (await session.execute(select(DailyRideInstance).where(DailyRideInstance.id == s.ride_id)
                                  .with_for_update())).scalar_one()
    ride.status, ride.trip_id = "confirmed", None
    s.status, s.closed_at = "rejected", now
    await outbox.enqueue(session, s.rider_id, "fare", "Your driver could not agree a fare",
                         "Your ride is back in the pool; SmartRide will match you again.",
                         f"fare:{s.id}:rejected", {"route": "/rides"})


# ---------------------------------------------------------------- wallet

async def wallet(session: AsyncSession, user: User) -> dict:
    entries = (await session.execute(select(WalletEntry).where(WalletEntry.user_id == user.id)
                                     .order_by(WalletEntry.created_at.desc(), WalletEntry.id).limit(100))).scalars().all()
    is_driver = user.active_role == "driver"
    col = WeeklySettlement.driver_id if is_driver else WeeklySettlement.rider_id
    rows = (await session.execute(select(WeeklySettlement, User)
                                  .join(User, User.id == (WeeklySettlement.rider_id if is_driver
                                                          else WeeklySettlement.driver_id))
                                  .where(col == user.id)
                                  .order_by(WeeklySettlement.week_start.desc(), WeeklySettlement.id).limit(50))).all()
    # All entries summed: rider negative = still owes; driver positive = still due. Zero once every week is settled.
    balance = (await session.execute(select(func.coalesce(func.sum(WalletEntry.amount_pkr), 0))
                                     .where(WalletEntry.user_id == user.id))).scalar_one()
    return {
        "role": "driver" if is_driver else "rider",
        "escrow_balance_pkr": int(balance),
        "entries": [{"entry": e.entry, "amount_pkr": e.amount_pkr, "week_start": e.week_start.isoformat(),
                     "at": e.created_at.isoformat()} for e in entries],
        "settlements": [{"id": str(w.id), "week_start": w.week_start.isoformat(), "with": first_name(u),
                         "amount_pkr": w.amount_pkr, "rides": w.rides, "status": w.status,
                         "settled_at": w.settled_at.isoformat() if w.settled_at else None} for w, u in rows],
    }


async def settle_week(session: AsyncSession, user: User, settlement_id: uuid.UUID, now: datetime) -> dict:
    """The driver confirms the week's cash was received: entries close both escrow sides."""
    w = (await session.execute(select(WeeklySettlement).where(WeeklySettlement.id == settlement_id)
                               .with_for_update())).scalar_one_or_none()
    if w is None or w.driver_id != user.id:
        raise AppError(ErrorCode.NOT_FOUND, "Settlement not found.")
    if w.status != "open":
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "This week is already settled.")
    if w.week_start > fx.week_start(rec.local_today(now)):
        raise AppError(ErrorCode.INVALID_STATE_TRANSITION, "This week has not started yet.")
    w.status, w.settled_at = "settled", now
    session.add_all([
        WalletEntry(id=uuid.uuid4(), user_id=w.rider_id, settlement_id=w.id, entry="cash_settled",
                    amount_pkr=w.amount_pkr, week_start=w.week_start, created_at=now),
        WalletEntry(id=uuid.uuid4(), user_id=w.driver_id, settlement_id=w.id, entry="cash_settled",
                    amount_pkr=-w.amount_pkr, week_start=w.week_start, created_at=now),
    ])
    await outbox.enqueue(session, w.rider_id, "fare", "Weekly fares settled",
                         f"{first_name(user)} confirmed PKR {w.amount_pkr} received for the week of "
                         f"{w.week_start:%d %b}.", f"settle:{w.id}", {"route": "/rides"})
    await session.flush()
    return await wallet(session, user)


# ---------------------------------------------------------------- console audit (Q1.11)

async def audit(session: AsyncSession, flagged_only: bool) -> list[dict]:
    q = select(FareSession)
    if flagged_only:
        q = q.where(FareSession.flagged.is_(True))
    rows = (await session.execute(q.order_by(FareSession.created_at.desc()).limit(300))).scalars().all()
    out = []
    for s in rows:
        rider, driver = await session.get(User, s.rider_id), await session.get(User, s.driver_id)
        bids = (await session.execute(select(FareBid).where(FareBid.session_id == s.id)
                                      .order_by(FareBid.seq))).scalars().all()
        out.append({"id": str(s.id), "rider": first_name(rider), "driver": first_name(driver),
                    "created_at": s.created_at.isoformat(), "status": s.status, "flagged": s.flagged,
                    "distance_km": round(s.distance_m / 1000, 1), "fuel_cost_pkr": s.fuel_cost_pkr,
                    "market_fair_pkr": s.market_fair_pkr, "fair_low_pkr": s.fair_low_pkr,
                    "fair_high_pkr": s.fair_high_pkr, "agreed_pkr": s.agreed_pkr,
                    "bids": [_bid_view(b) for b in bids]})
    return out
