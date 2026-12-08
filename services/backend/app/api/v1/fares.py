"""Fare negotiation and the simulated wallet (Task-2.6; FR09-01..03, UC09, TC-09)."""

import uuid
from datetime import datetime
from typing import Literal

from fastapi import APIRouter, Depends, Query, Request
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import current_user, get_now, request_id
from app.core.db import get_session
from app.core.envelope import success_body
from app.db.models import User
from app.services import fares as svc
from app.services import relay

router = APIRouter(tags=["fares"])


class FareAction(BaseModel):
    model_config = ConfigDict(extra="forbid")
    amount_pkr: int | None = Field(default=None, ge=0, le=svc.MAX_FARE)


@router.get("/fares")
async def list_fares(request: Request, status: Literal["open", "agreed", "rejected"] | None = Query(None),
                     user: User = Depends(current_user), session: AsyncSession = Depends(get_session)):
    """Fares for the caller's active role (driver: their riders' offers; rider: their own rides)."""
    return success_body(await svc.mine(session, user, status), request_id(request))


@router.get("/fares/{fare_id}")
async def get_fare(fare_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                   session: AsyncSession = Depends(get_session)):
    return success_body(await svc.get(session, user, fare_id), request_id(request))


@router.post("/fares/{fare_id}/{action}")
async def fare_action(fare_id: uuid.UUID, action: Literal["offer", "counter", "accept", "reject", "baseline"],
                      body: FareAction, request: Request, user: User = Depends(current_user),
                      session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    """Rider: offer, accept (the counter), baseline. Driver: accept, counter, reject, baseline (FR09-02)."""
    data = await svc.act(session, user, fare_id, action, body.amount_pkr, now)
    await session.commit()
    relay.nudge_if_queued(session)
    return success_body(data, request_id(request))


@router.get("/me/wallet")
async def get_wallet(request: Request, user: User = Depends(current_user),
                     session: AsyncSession = Depends(get_session)):
    """Simulated escrow entries and the weekly cash-settlement ledger (FR09-03, Revision D4)."""
    return success_body(await svc.wallet(session, user), request_id(request))


@router.post("/me/wallet/settlements/{settlement_id}/settle")
async def settle(settlement_id: uuid.UUID, request: Request, user: User = Depends(current_user),
                 session: AsyncSession = Depends(get_session), now: datetime = Depends(get_now)):
    """The driver confirms the week's cash was received."""
    data = await svc.settle_week(session, user, settlement_id, now)
    await session.commit()
    relay.nudge_if_queued(session)
    return success_body(data, request_id(request))
