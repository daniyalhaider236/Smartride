"""Development-only endpoints; mounted only when APP_ENV=development (decision H-5: demo trigger)."""

import uuid
from datetime import date, datetime
from typing import Literal

from fastapi import APIRouter, Depends, Request
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import current_user, get_now, request_id
from app.core.db import get_session
from app.core.envelope import success_body
from app.db.models import User
from app.services import relay, simulator
from app.services.matching import run_matching
from app.services.trips import trip_view

router = APIRouter(prefix="/dev", tags=["dev"])


class MatchingRunRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    service_date: date
    leg: Literal["outbound", "return"] | None = None


@router.post("/matching/run")
async def run_matching_now(body: MatchingRunRequest, request: Request, _: User = Depends(current_user),
                           session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    legs = [body.leg] if body.leg else ["outbound", "return"]
    summary = await run_matching(session, body.service_date, legs, now, job_name="matching_dev")
    await session.commit()
    relay.nudge_if_queued(session)  # a binding run queued assignment notices
    return success_body(summary, request_id(request))


class SimulateRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    duration_s: int = Field(default=90, ge=10, le=600)


@router.post("/trips/{trip_id}/simulate")
async def simulate_trip(trip_id: uuid.UUID, request: Request, body: SimulateRequest | None = None,
                        user: User = Depends(current_user), session: AsyncSession = Depends(get_session)):
    """Drives the trip with a simulated driver (ADR-0010 proposal); resets it first if it already ran."""
    trip = await simulator.prepare(session, user, trip_id)
    await session.commit()
    simulator.launch(trip.id, (body or SimulateRequest()).duration_s)
    return success_body(await trip_view(session, trip, user.id), request_id(request))
