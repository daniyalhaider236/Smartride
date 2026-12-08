"""Account, session and driver-profile operations."""

import uuid
from datetime import UTC, datetime, timedelta

from sqlalchemy import delete, select, update
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession

from app.adapters.ports import VerifiedIdentity
from app.core.config import Settings
from app.core.envelope import AppError, ErrorCode
from app.db.models import (DailyRideInstance, DriverAvailability, DriverProfile, EmergencyContact, PushToken,
                           RecurringSubscription,
                           RefreshToken, Trip, TripMember, User, Vehicle)
from app.domain.commutes.recurrence import local_today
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
    device = (await session.execute(update(RefreshToken).where(
        RefreshToken.token_hash == hash_refresh_token(token), RefreshToken.user_id == user.id,
        RefreshToken.revoked_at.is_(None)).values(revoked_at=datetime.now(UTC))
        .returning(RefreshToken.device_id))).scalar_one_or_none()
    if device:  # a signed-out phone stops receiving this account's pushes (Task-3.8)
        await session.execute(delete(PushToken).where(PushToken.user_id == user.id, PushToken.device_id == device))


async def save_push_token(session: AsyncSession, user: User, device_id: str, token: str, platform: str) -> None:
    """Register or refresh this device's FCM token. A token moves with its phone: drop it from any other account."""
    await session.execute(delete(PushToken).where(PushToken.token == token, PushToken.user_id != user.id))
    await session.execute(pg_insert(PushToken).values(
        id=uuid.uuid4(), user_id=user.id, device_id=device_id, token=token, platform=platform)
        .on_conflict_do_update(constraint="uq_push_tokens_user_device",
                               set_={"token": token, "platform": platform, "updated_at": datetime.now(UTC)}))


async def active_vehicle(session: AsyncSession, user_id: uuid.UUID) -> Vehicle | None:
    return (await session.execute(
        select(Vehicle).where(Vehicle.driver_id == user_id, Vehicle.is_active.is_(True)).order_by(Vehicle.created_at.desc())
    )).scalars().first()


async def has_driver_profile(session: AsyncSession, user_id: uuid.UUID) -> bool:
    return await session.get(DriverProfile, user_id) is not None


async def upsert_driver_profile(session: AsyncSession, user: User, make_model: str, colour: str | None,
                                plate: str, seats: int, engine_cc: int | None = None) -> tuple[DriverProfile, Vehicle]:
    profile = await session.get(DriverProfile, user.id)
    if profile is None:
        profile = DriverProfile(user_id=user.id)
        session.add(profile)
        await session.flush()
    vehicle = await active_vehicle(session, user.id)
    if vehicle is None:
        vehicle = Vehicle(driver_id=user.id, make_model=make_model, colour=colour, plate=plate.upper(), seats=seats,
                          engine_cc=engine_cc)
        session.add(vehicle)
    else:
        vehicle.make_model, vehicle.colour, vehicle.plate, vehicle.seats = make_model, colour, plate.upper(), seats
        if engine_cc is not None:
            vehicle.engine_cc = engine_cc
    if "driver" not in user.roles:
        user.roles = [*user.roles, "driver"]
    await session.flush()
    return profile, vehicle


# Ride states that are still ahead of the rider and are cancelled when the account goes.
_OPEN_RIDES = ("scheduled", "confirmed", "skipped", "assigned", "unassigned")
# A rider in one of these states is on a trip that is happening now.
_ON_TRIP = ("waiting", "driver_arrived", "onboard")


async def delete_account(session: AsyncSession, user: User, now: datetime) -> str:
    """Anonymise the account (owner decision 2026-12-07, OPEN_QUESTIONS G-13).

    Personal details and the sign-in link are erased, every upcoming ride and commute is cancelled, a driver's
    planned trips are cancelled and their riders go back to the matching pool. Past trips and safety records stay,
    attached to the now anonymous account. Refused while the person is on a trip in progress.
    Returns the old sign-in provider id so the caller can remove the provider-side login after commit.
    """
    user = (await session.execute(select(User).where(User.id == user.id).with_for_update())).scalar_one()
    driving_now = (await session.execute(select(Trip.id).where(
        Trip.driver_id == user.id, Trip.status == "in_progress"))).first()
    riding_now = (await session.execute(select(TripMember.id).join(Trip, Trip.id == TripMember.trip_id).where(
        TripMember.rider_id == user.id, Trip.status == "in_progress", TripMember.status.in_(_ON_TRIP)))).first()
    if driving_now or riding_now:
        raise AppError(ErrorCode.CONFLICT, "Finish your current trip before deleting your account.")

    today = local_today(now)
    # Rider side: leave planned trips (freeing the seat), then cancel the rides and the commute.
    rides = (await session.execute(select(DailyRideInstance).where(
        DailyRideInstance.rider_id == user.id, DailyRideInstance.service_date >= today,
        DailyRideInstance.status.in_(_OPEN_RIDES)).with_for_update())).scalars().all()
    for ride in rides:
        if ride.trip_id is not None:
            trip = (await session.execute(select(Trip).where(Trip.id == ride.trip_id).with_for_update())).scalar_one()
            member = (await session.execute(select(TripMember).where(
                TripMember.trip_id == trip.id, TripMember.rider_id == user.id,
                TripMember.status != "removed"))).scalar_one_or_none()
            if trip.status == "planned" and member is not None:
                member.status = "removed"
                trip.active_seats = max(trip.active_seats - 1, 0)
        ride.status = "cancelled"
    await session.execute(update(RecurringSubscription).where(
        RecurringSubscription.rider_id == user.id, RecurringSubscription.status.in_(("active", "paused")))
        .values(status="cancelled"))
    # Place names go; the points stay because past rides point at the commute (see design note).
    await session.execute(update(RecurringSubscription).where(RecurringSubscription.rider_id == user.id)
                          .values(pickup_label=None, dropoff_label=None))

    # Driver side: cancel planned trips; their riders become matchable again.
    trips = (await session.execute(select(Trip).where(
        Trip.driver_id == user.id, Trip.status == "planned").with_for_update())).scalars().all()
    for trip in trips:
        members = (await session.execute(select(TripMember).where(
            TripMember.trip_id == trip.id, TripMember.status != "removed").with_for_update())).scalars().all()
        for m in members:
            m.status = "removed"
            await session.execute(update(DailyRideInstance).where(
                DailyRideInstance.id == m.ride_instance_id, DailyRideInstance.status == "assigned")
                .values(status="confirmed", trip_id=None))
        trip.status = "cancelled"
        trip.active_seats = 0
    await session.execute(delete(DriverAvailability).where(DriverAvailability.driver_id == user.id))
    await session.execute(update(Vehicle).where(Vehicle.driver_id == user.id).values(is_active=False, plate="REMOVED"))

    # The person: erase details and the sign-in link, end every session.
    await session.execute(delete(PushToken).where(PushToken.user_id == user.id))
    await session.execute(delete(EmergencyContact).where(EmergencyContact.user_id == user.id))  # third-party numbers
    old_uid = user.firebase_uid
    user.firebase_uid = f"deleted:{user.id}"
    user.phone_e164 = None
    user.display_name = None
    user.is_active = False
    await session.execute(update(RefreshToken).where(
        RefreshToken.user_id == user.id, RefreshToken.revoked_at.is_(None)).values(revoked_at=now))
    await session.flush()
    return old_uid
