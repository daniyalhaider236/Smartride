"""Two-way ride ratings (Task-5.9; FR14-01, UC14, TC-14)."""

import uuid
from datetime import datetime

from fastapi import APIRouter, Depends, Request
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import current_user, get_now, request_id
from app.core.db import get_session
from app.core.envelope import success_body
from app.db.models import User
from app.services import ratings as svc

router = APIRouter(prefix="/ratings", tags=["ratings"])


class RatingInput(BaseModel):
    model_config = ConfigDict(extra="forbid")
    ride_id: uuid.UUID
    stars: int = Field(ge=1, le=5)
    tags: list[str] = Field(default_factory=list, max_length=6)


@router.get("/pending")
async def pending(request: Request, user: User = Depends(current_user),
                  session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    """Completed rides from the last 7 days the caller can still rate (active role)."""
    return success_body(await svc.pending(session, user, now), request_id(request))


@router.post("", status_code=201)
async def rate(body: RatingInput, request: Request, user: User = Depends(current_user),
               session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    """Rate the other party of a completed ride: 1-5 stars and tags. One rating per party per ride."""
    out = await svc.submit(session, user, body.ride_id, body.stars, body.tags, now)
    await session.commit()
    return success_body(out, request_id(request))
