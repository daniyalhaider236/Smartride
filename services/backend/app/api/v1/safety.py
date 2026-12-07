"""SOS: save and fan out (Task-4.7, Task-3.5; FR12), "I'm safe", and the public live-tracking view."""

import uuid
from datetime import datetime

from fastapi import APIRouter, Depends, Path, Request, Response
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import current_user, get_now, request_id
from app.core.db import get_session
from app.core.envelope import success_body
from app.db.models import User
from app.services import relay, safety

router = APIRouter(prefix="/safety", tags=["safety"])


class SosRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    client_event_id: str = Field(min_length=8, max_length=64)
    trip_id: uuid.UUID | None = None
    lat: float | None = Field(default=None, ge=-90, le=90)
    lng: float | None = Field(default=None, ge=-180, le=180)
    event_time: datetime | None = None


@router.post("/sos", status_code=201)
async def raise_sos(body: SosRequest, request: Request, response: Response, user: User = Depends(current_user),
                    session: AsyncSession = Depends(get_session)):
    alert, created = await safety.save_sos(session, user, body.client_event_id, body.trip_id,
                                           body.lat if body.lng is not None else None,
                                           body.lng if body.lat is not None else None, body.event_time)
    if not created:
        response.status_code = 200  # replay of the same alert
    relay.nudge_if_queued(session)  # contacts' push and texts leave right after the commit
    return success_body(alert, request_id(request))


AlertId = Path(min_length=8, max_length=64)


@router.post("/sos/{alert_id}/safe")
async def sos_safe(request: Request, alert_id: str = AlertId, user: User = Depends(current_user),
                   session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    """The reporter is safe (FR12-03 countdown): resolve the alert, stop unsent texts."""
    return success_body(await safety.mark_safe(session, user, alert_id, now), request_id(request))


track_router = APIRouter(tags=["safety"])


@track_router.get("/track/{alert_id}")
async def track(request: Request, alert_id: str = AlertId, session: AsyncSession = Depends(get_session),
                now: datetime = Depends(get_now)):
    """Public (no sign-in): what the SOS link shows. Active for 24 h; the alert id is an unguessable random UUID."""
    return success_body(await safety.tracking_view(session, alert_id, now), request_id(request))
