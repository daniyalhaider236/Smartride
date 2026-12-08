"""Rider's daily ride instances: listing (Task-3.2), confirm and skip (Task-3.3)."""

import uuid
from datetime import date, datetime

from fastapi import APIRouter, Depends, Query, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import current_user, get_now, request_id
from app.api.v1.schemas import RideOut
from app.core.db import get_session
from app.core.envelope import success_body
from app.db.models import DailyRideInstance, User
from app.services import commutes as svc
from app.services import fares, noshow, relay

router = APIRouter(prefix="/rides", tags=["rides"])


def ride_out(r: DailyRideInstance, coming_check: bool = False) -> dict:
    return RideOut(id=r.id, commute_id=r.subscription_id, service_date=r.service_date, leg=r.leg,
                   status=r.status, pickup_time=svc.hhmm(r.pickup_time), confirm_deadline=r.confirm_deadline,
                   trip_id=r.trip_id, coming_check=coming_check,
                   fare_agreed_pkr=r.fare_agreed_pkr).model_dump(mode="json")


@router.get("")
async def list_rides(request: Request, frm: date | None = Query(default=None, alias="from"),
                     to: date | None = None, user: User = Depends(current_user),
                     session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    rides = await svc.list_rides(session, user.id, frm, to, now)
    open_ = await noshow.open_checks(session, [r.id for r in rides])
    data = [ride_out(r, r.id in open_) for r in rides]
    await session.commit()
    return success_body(data, request_id(request))


async def _choose(ride_id: uuid.UUID, choice: str, request: Request, user: User, session: AsyncSession,
                  now: datetime):
    try:
        ride = await svc.set_ride_choice(session, user.id, ride_id, choice, now)
    except Exception:
        await session.commit()  # keep the silence-means-confirmed update made while rejecting
        raise
    data = ride_out(ride)
    await session.commit()
    return success_body(data, request_id(request))


@router.post("/{ride_id}/confirm")
async def confirm_ride(ride_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                       session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    return await _choose(ride_id, "confirmed", request, user, session, now)


@router.post("/{ride_id}/skip")
async def skip_ride(ride_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                    session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    return await _choose(ride_id, "skipped", request, user, session, now)


@router.post("/{ride_id}/coming")
async def coming(ride_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                 session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    """The rider answers the no-show reminder: "I'm coming" (Task-5.7, FR07; closes the case, no standby alert)."""
    ride = await noshow.confirm_coming(session, user, ride_id, now)
    data = ride_out(ride)
    await session.commit()
    relay.nudge_if_queued(session)
    return success_body(data, request_id(request))


@router.get("/{ride_id}/fare")
async def ride_fare(ride_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                    session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    """The fare negotiation for this ride, opened with its Market-Fair baseline on first look (FR09-01)."""
    data = await fares.open_for_ride(session, user, ride_id, now)
    await session.commit()
    return success_body(data, request_id(request))
