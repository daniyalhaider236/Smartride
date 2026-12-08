"""Matched trips: list, detail, progress and live position (Task-3.10, Task-3.11, ADR-0010 proposal)."""

import uuid
from datetime import date, datetime
from typing import Literal

from fastapi import APIRouter, Depends, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import current_user, get_now, request_id
from app.api.v1.schemas import LocationBatch
from app.core.config import get_settings
from app.core.db import get_session
from app.core.envelope import success_body
from app.db.models import Trip, User
from app.domain.commutes.recurrence import local_today
from app.services import reassignment, relay, tracking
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


@router.post("/{trip_id}/start")
async def start_trip(trip_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                     session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    # In development a trip may be started on any day so the journey can be demonstrated (ADR-0010 proposal).
    view = await tracking.start_trip(session, user, trip_id, now, local_today(now),
                                     any_day=get_settings().is_development)
    await reassignment.primary_active(session, await session.get(Trip, trip_id), now)  # FR08: assignment retained
    view["route_check"] = False
    await session.commit()
    relay.nudge_if_queued(session)
    return success_body(view, request_id(request))


@router.post("/{trip_id}/on-my-way")
async def on_my_way(trip_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                    session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    """The driver confirms they are heading out: no reassignment for this trip (FR08-01, UC08 alternative)."""
    trip = await reassignment.on_my_way(session, user, trip_id, now)
    view = await svc.trip_view(session, trip, user.id)
    await session.commit()
    relay.nudge_if_queued(session)
    return success_body(view, request_id(request))


@router.post("/{trip_id}/complete")
async def complete_trip(trip_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                        session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    view = await tracking.complete_trip(session, user, trip_id, now)
    await session.commit()
    return success_body(view, request_id(request))


@router.post("/{trip_id}/members/{member_id}/{action}")
async def update_member(trip_id: uuid.UUID, member_id: uuid.UUID,
                        action: Literal["arrived", "onboard", "dropped_off"], request: Request,
                        user: User = Depends(current_user), session: AsyncSession = Depends(get_session)):
    view = await tracking.update_member(session, user, trip_id, member_id, action)
    await session.commit()
    return success_body(view, request_id(request))


@router.post("/{trip_id}/locations")
async def upload_locations(trip_id: uuid.UUID, body: LocationBatch, request: Request,
                           user: User = Depends(current_user), session: AsyncSession = Depends(get_session),
                           now: datetime = Depends(get_now)):
    result = await tracking.store_locations(session, user, trip_id, body.device_id,
                                            [s.model_dump() for s in body.samples], now)
    await session.commit()
    relay.nudge_if_queued(session)  # safety alerts go out right after the incident is committed
    return success_body(result, request_id(request))


@router.get("/{trip_id}/position")
async def get_position(trip_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                       session: AsyncSession = Depends(get_session)):
    return success_body(await tracking.get_position(session, user, trip_id), request_id(request))
