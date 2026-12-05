"""Version 1 API router."""

from fastapi import APIRouter

from app.api.v1 import auth, commutes, me, rides

api_router = APIRouter()
api_router.include_router(auth.router)
api_router.include_router(me.router)
api_router.include_router(commutes.router)
api_router.include_router(rides.router)
