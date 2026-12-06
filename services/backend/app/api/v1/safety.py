"""SOS alert, save only (Phase F3, Task-4.7 prototype slice)."""

import uuid
from datetime import datetime

from fastapi import APIRouter, Depends, Request, Response
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import current_user, request_id
from app.core.db import get_session
from app.core.envelope import success_body
from app.db.models import User
from app.services import safety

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
    return success_body(alert, request_id(request))
