"""Version 1 API router."""

from fastapi import APIRouter

from app.api.v1 import (admin, auth, availability, commutes, dev, fares, me, ratings, reassignment, rides, safety,
                        storage, trips)
from app.core.config import get_settings

api_router = APIRouter()
api_router.include_router(auth.router)
api_router.include_router(fares.router)  # before me.router: /me/wallet
api_router.include_router(me.router)
api_router.include_router(commutes.router)
api_router.include_router(rides.router)
api_router.include_router(availability.router)
api_router.include_router(trips.router)
api_router.include_router(reassignment.router)
api_router.include_router(ratings.router)
api_router.include_router(safety.router)
api_router.include_router(admin.router)
api_router.include_router(safety.track_router)
api_router.include_router(storage.router)
if get_settings().is_development:
    api_router.include_router(dev.router)
