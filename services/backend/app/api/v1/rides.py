"""Rider's daily ride instances (Task-3.2 listing; confirm and skip in Task-3.3)."""

from datetime import date, datetime

from fastapi import APIRouter, Depends, Query, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import current_user, get_now, request_id
from app.api.v1.schemas import RideOut
from app.core.db import get_session
from app.core.envelope import success_body
from app.db.models import DailyRideInstance, User
from app.services import commutes as svc

router = APIRouter(prefix="/rides", tags=["rides"])


def ride_out(r: DailyRideInstance) -> dict:
    return RideOut(id=r.id, commute_id=r.subscription_id, service_date=r.service_date, leg=r.leg,
                   status=r.status, pickup_time=svc.hhmm(r.pickup_time), confirm_deadline=r.confirm_deadline,
                   trip_id=r.trip_id).model_dump(mode="json")


@router.get("")
async def list_rides(request: Request, frm: date | None = Query(default=None, alias="from"),
                     to: date | None = None, user: User = Depends(current_user),
                     session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    rides = await svc.list_rides(session, user.id, frm, to, now)
    data = [ride_out(r) for r in rides]
    await session.commit()
    return success_body(data, request_id(request))
