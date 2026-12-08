"""Rider commutes (API name for recurring subscriptions), Task-3.2."""

import uuid
from datetime import datetime

from fastapi import APIRouter, Depends, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import current_user, get_now, request_id
from app.api.v1.schemas import CommuteInput, CommuteOut
from app.core.db import get_session
from app.core.envelope import success_body
from app.db.models import User
from app.domain.commutes.recurrence import WEEKDAYS, weekdays_from_mask
from app.services import commutes as svc

router = APIRouter(prefix="/commutes", tags=["commutes"])


def commute_out(v: svc.CommuteView) -> dict:
    s = v.sub
    return CommuteOut(
        id=s.id, status=s.status, created_at=s.created_at,
        pickup={"point": {"lat": v.pickup[0], "lng": v.pickup[1]}, "label": s.pickup_label},
        dropoff={"point": {"lat": v.dropoff[0], "lng": v.dropoff[1]}, "label": s.dropoff_label},
        weekdays=weekdays_from_mask(s.days_mask), outbound_time=svc.hhmm(s.outbound_time),
        return_time=svc.hhmm(s.return_time), start_date=s.start_date, end_date=s.end_date,
        schedule=[{"day": WEEKDAYS[i], "outbound_time": svc.hhmm(o), "return_time": svc.hhmm(r)}
                  for i, (o, r) in v.days.items()],
    ).model_dump(mode="json")


async def _respond(session: AsyncSession, user: User, commute_id: uuid.UUID, request: Request):
    view = await svc.get_commute(session, user.id, commute_id)
    await session.refresh(view.sub)
    data = commute_out(view)
    await session.commit()
    return success_body(data, request_id(request))


@router.get("")
async def list_commutes(request: Request, user: User = Depends(current_user),
                        session: AsyncSession = Depends(get_session)):
    return success_body([commute_out(v) for v in await svc.list_commutes(session, user.id)], request_id(request))


@router.post("", status_code=201)
async def create_commute(body: CommuteInput, request: Request, user: User = Depends(current_user),
                         session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    commute_id = await svc.create_commute(session, user.id, body, now)
    return await _respond(session, user, commute_id, request)


@router.get("/{commute_id}")
async def get_commute(commute_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                      session: AsyncSession = Depends(get_session)):
    return success_body(commute_out(await svc.get_commute(session, user.id, commute_id)), request_id(request))


@router.put("/{commute_id}")
async def replace_commute(commute_id: uuid.UUID, body: CommuteInput, request: Request,
                          user: User = Depends(current_user), session: AsyncSession = Depends(get_session),
                          now: datetime = Depends(get_now)):
    await svc.replace_commute(session, user.id, commute_id, body, now)
    return await _respond(session, user, commute_id, request)


@router.post("/{commute_id}/cancel")
async def cancel_commute(commute_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                         session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    await svc.cancel_commute(session, user.id, commute_id, now)
    return await _respond(session, user, commute_id, request)
