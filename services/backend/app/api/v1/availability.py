"""Driver weekly availability (Task-3.9)."""

from fastapi import APIRouter, Depends, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import current_user, request_id
from app.api.v1.schemas import AvailabilityInput, AvailabilityOut
from app.core.db import get_session
from app.core.envelope import success_body
from app.db.models import User
from app.domain.commutes.recurrence import WEEKDAYS, weekdays_from_mask
from app.services import availability as svc
from app.services.commutes import hhmm

router = APIRouter(prefix="/driver/availability", tags=["availability"])


def availability_out(v: svc.AvailabilityView) -> dict:
    a = v.row
    return AvailabilityOut(
        id=a.id, updated_at=a.updated_at, seats=a.seats, is_active=a.is_active,
        origin={"point": {"lat": v.origin[0], "lng": v.origin[1]}, "label": a.origin_label},
        destination={"point": {"lat": v.destination[0], "lng": v.destination[1]}, "label": a.destination_label},
        weekdays=weekdays_from_mask(a.days_mask),
        outbound_window={"start": hhmm(a.outbound_start), "end": hhmm(a.outbound_end)},
        return_window=None if a.return_start is None else {"start": hhmm(a.return_start), "end": hhmm(a.return_end)},
        schedule=[{"day": WEEKDAYS[i], "outbound_window": {"start": hhmm(o1), "end": hhmm(o2)},
                   "return_window": None if r1 is None else {"start": hhmm(r1), "end": hhmm(r2)}}
                  for i, (o1, o2, r1, r2) in v.days.items()],
    ).model_dump(mode="json")


@router.get("")
async def get_availability(request: Request, user: User = Depends(current_user),
                           session: AsyncSession = Depends(get_session)):
    return success_body(availability_out(await svc.get_availability(session, user.id)), request_id(request))


@router.put("")
async def set_availability(body: AvailabilityInput, request: Request, user: User = Depends(current_user),
                           session: AsyncSession = Depends(get_session)):
    data = availability_out(await svc.set_availability(session, user.id, body))
    await session.commit()
    return success_body(data, request_id(request))
