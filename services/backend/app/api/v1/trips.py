"""Matched trips: list and detail (Task-3.10 results)."""

import uuid
from datetime import date, datetime

from fastapi import APIRouter, Depends, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import current_user, get_now, request_id
from app.core.db import get_session
from app.core.envelope import success_body
from app.db.models import User
from app.domain.commutes.recurrence import local_today
from app.services import trips as svc

router = APIRouter(prefix="/trips", tags=["trips"])


@router.get("")
async def list_trips(request: Request, date: date | None = None, user: User = Depends(current_user),
                     session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    return success_body(await svc.list_trips(session, user, date, local_today(now)), request_id(request))


@router.get("/{trip_id}")
async def get_trip(trip_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                   session: AsyncSession = Depends(get_session)):
    return success_body(await svc.get_trip(session, user, trip_id), request_id(request))
