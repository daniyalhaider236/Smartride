"""Account, session and driver-profile operations."""

import uuid
from datetime import UTC, datetime, timedelta

from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.adapters.ports import VerifiedIdentity
from app.core.config import Settings
from app.core.envelope import AppError, ErrorCode
from app.db.models import DriverProfile, RefreshToken, User, Vehicle
from app.domain.auth.tokens import hash_refresh_token, new_access_token, new_refresh_token


async def upsert_user(session: AsyncSession, identity: VerifiedIdentity) -> User:
    user = (await session.execute(select(User).where(User.firebase_uid == identity.provider_uid))).scalar_one_or_none()
    if user is None:
        user = User(firebase_uid=identity.provider_uid, phone_e164=identity.phone_number, roles=["rider"], active_role="rider")
        session.add(user)
        await session.flush()
    elif identity.phone_number and user.phone_e164 != identity.phone_number:
        user.phone_e164 = identity.phone_number
    if not user.is_active:
        raise AppError(ErrorCode.FORBIDDEN, "Account is disabled.")
    return user


async def issue_tokens(session: AsyncSession, user: User, settings: Settings, device_id: str | None) -> tuple[str, str]:
    refresh = new_refresh_token()
    session.add(RefreshToken(
        user_id=user.id, token_hash=hash_refresh_token(refresh), device_id=device_id,
        expires_at=datetime.now(UTC) + timedelta(seconds=settings.jwt_refresh_ttl_seconds),
    ))
    access = new_access_token(user.id, user.active_role, settings.jwt_secret.get_secret_value(), settings.jwt_access_ttl_seconds)
    return access, refresh


async def rotate_refresh(session: AsyncSession, token: str, settings: Settings) -> tuple[User, str, str]:
    """Single-use refresh: the presented token is revoked and a new pair issued."""
    row = (await session.execute(
        select(RefreshToken).where(RefreshToken.token_hash == hash_refresh_token(token)).with_for_update()
    )).scalar_one_or_none()
    now = datetime.now(UTC)
    if row is None or row.revoked_at is not None or row.expires_at <= now:
        if row is not None and row.revoked_at is not None:
            # Reuse of a rotated token: revoke every session of that user.
            await session.execute(update(RefreshToken).where(
                RefreshToken.user_id == row.user_id, RefreshToken.revoked_at.is_(None)).values(revoked_at=now))
            await session.commit()
        raise AppError(ErrorCode.UNAUTHENTICATED, "Session is no longer valid. Please sign in again.")
    row.revoked_at = now
    user = await session.get(User, row.user_id)
    if user is None or not user.is_active:
        raise AppError(ErrorCode.UNAUTHENTICATED, "Account not available.")
    access, refresh = await issue_tokens(session, user, settings, row.device_id)
    return user, access, refresh


async def revoke_refresh(session: AsyncSession, user: User, token: str) -> None:
    await session.execute(update(RefreshToken).where(
        RefreshToken.token_hash == hash_refresh_token(token), RefreshToken.user_id == user.id,
        RefreshToken.revoked_at.is_(None)).values(revoked_at=datetime.now(UTC)))


async def active_vehicle(session: AsyncSession, user_id: uuid.UUID) -> Vehicle | None:
    return (await session.execute(
        select(Vehicle).where(Vehicle.driver_id == user_id, Vehicle.is_active.is_(True)).order_by(Vehicle.created_at.desc())
    )).scalars().first()


async def has_driver_profile(session: AsyncSession, user_id: uuid.UUID) -> bool:
    return await session.get(DriverProfile, user_id) is not None


async def upsert_driver_profile(session: AsyncSession, user: User, make_model: str, colour: str | None,
                                plate: str, seats: int) -> tuple[DriverProfile, Vehicle]:
    profile = await session.get(DriverProfile, user.id)
    if profile is None:
        profile = DriverProfile(user_id=user.id)
        session.add(profile)
        await session.flush()
    vehicle = await active_vehicle(session, user.id)
    if vehicle is None:
        vehicle = Vehicle(driver_id=user.id, make_model=make_model, colour=colour, plate=plate.upper(), seats=seats)
        session.add(vehicle)
    else:
        vehicle.make_model, vehicle.colour, vehicle.plate, vehicle.seats = make_model, colour, plate.upper(), seats
    if "driver" not in user.roles:
        user.roles = [*user.roles, "driver"]
    await session.flush()
    return profile, vehicle
