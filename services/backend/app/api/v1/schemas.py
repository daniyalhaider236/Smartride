"""Request and response models matching packages/contracts/openapi.yaml."""

import uuid
from datetime import date, datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field

Role = Literal["rider", "driver"]


class FirebaseExchangeRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    firebase_id_token: str = Field(min_length=10, max_length=4096)
    device_id: str | None = Field(default=None, max_length=64)


class RefreshRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    refresh_token: str = Field(min_length=20, max_length=200)


class UserOut(BaseModel):
    id: uuid.UUID
    display_name: str | None
    phone_verified: bool
    roles: list[Role]
    active_role: Role
    is_new: bool
    has_driver_profile: bool


class TokenPairOut(BaseModel):
    access_token: str
    refresh_token: str
    token_type: Literal["bearer"] = "bearer"
    access_expires_in: int
    user: UserOut


class UpdateMeRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    display_name: str | None = Field(default=None, min_length=1, max_length=60)
    active_role: Role | None = None


class PushTokenRequest(BaseModel):
    """FCM registration token for this device (Task-3.8)."""
    model_config = ConfigDict(extra="forbid")
    device_id: str = Field(min_length=1, max_length=64)
    token: str = Field(min_length=1, max_length=4096)
    platform: Literal["android", "ios"] = "android"


class EmergencyContactIO(BaseModel):
    model_config = ConfigDict(extra="forbid")
    name: str = Field(min_length=1, max_length=40)
    phone_e164: str = Field(min_length=8, max_length=16)


class EmergencyContactsInput(BaseModel):
    model_config = ConfigDict(extra="forbid")
    contacts: list[EmergencyContactIO] = Field(max_length=3)


class VehicleIO(BaseModel):
    model_config = ConfigDict(extra="forbid")
    make_model: str = Field(min_length=1, max_length=60)
    colour: str | None = Field(default=None, max_length=30)
    plate: str = Field(min_length=2, max_length=15)
    seats: int = Field(ge=1, le=4)
    engine_cc: int | None = Field(default=None, ge=600, le=6000)  # fare baseline fuel use (FR09-01)


class DriverProfileInput(BaseModel):
    model_config = ConfigDict(extra="forbid")
    vehicle: VehicleIO


class DriverProfileOut(BaseModel):
    user_id: uuid.UUID
    vehicle: VehicleIO
    verification_status: Literal["unverified", "pending", "approved", "rejected"]


# --- Commutes and rides (Task-3.2) ---

Weekday = Literal["mon", "tue", "wed", "thu", "fri", "sat", "sun"]
Leg = Literal["outbound", "return"]
RideStatus = Literal["scheduled", "confirmed", "skipped", "assigned", "unassigned", "in_progress", "completed",
                     "cancelled"]
LOCAL_TIME = r"^([01][0-9]|2[0-3]):[0-5][0-9]$"


class GeoPoint(BaseModel):
    model_config = ConfigDict(extra="forbid")
    lat: float = Field(ge=-90, le=90)
    lng: float = Field(ge=-180, le=180)


class Place(BaseModel):
    model_config = ConfigDict(extra="forbid")
    point: GeoPoint
    label: str | None = Field(default=None, max_length=120)


class CommuteDay(BaseModel):
    """One commute day with its own times (Task-3.12). Days left out of a schedule are off."""
    model_config = ConfigDict(extra="forbid")
    day: Weekday
    outbound_time: str = Field(pattern=LOCAL_TIME)
    return_time: str | None = Field(default=None, pattern=LOCAL_TIME)


class CommuteInput(BaseModel):
    """Either the same times every day (`weekdays` + `outbound_time` [+ `return_time`]) or `schedule`."""
    model_config = ConfigDict(extra="forbid")
    pickup: Place
    dropoff: Place
    weekdays: list[Weekday] | None = Field(default=None, min_length=1, max_length=7)
    outbound_time: str | None = Field(default=None, pattern=LOCAL_TIME)
    return_time: str | None = Field(default=None, pattern=LOCAL_TIME)
    schedule: list[CommuteDay] | None = Field(default=None, min_length=1, max_length=7)
    start_date: date
    end_date: date | None = None


class CommuteOut(CommuteInput):
    weekdays: list[Weekday]
    outbound_time: str  # the first commute day's time
    schedule: list[CommuteDay]  # always the effective time for every commute day
    id: uuid.UUID
    status: Literal["active", "paused", "cancelled", "expired"]
    created_at: datetime


class RideOut(BaseModel):
    id: uuid.UUID
    commute_id: uuid.UUID
    service_date: date
    leg: Leg
    status: RideStatus
    pickup_time: str
    confirm_deadline: datetime
    trip_id: uuid.UUID | None
    # Task-5.7 (FR07-02): a no-show reminder is open; the app asks "Are you coming?".
    coming_check: bool = False
    fare_agreed_pkr: int | None = None  # FR09-03, once agreed


# --- Driver availability (Task-3.9) ---

class TimeWindow(BaseModel):
    model_config = ConfigDict(extra="forbid")
    start: str = Field(pattern=LOCAL_TIME)
    end: str = Field(pattern=LOCAL_TIME)


class AvailabilityDay(BaseModel):
    """One driving day with its own windows (Task-3.12). Days left out of a schedule are off."""
    model_config = ConfigDict(extra="forbid")
    day: Weekday
    outbound_window: TimeWindow
    return_window: TimeWindow | None = None


class AvailabilityInput(BaseModel):
    """Either the same windows every day (`weekdays` + `outbound_window` [+ `return_window`]) or `schedule`."""
    model_config = ConfigDict(extra="forbid")
    origin: Place
    destination: Place
    weekdays: list[Weekday] | None = Field(default=None, min_length=1, max_length=7)
    outbound_window: TimeWindow | None = None
    return_window: TimeWindow | None = None
    schedule: list[AvailabilityDay] | None = Field(default=None, min_length=1, max_length=7)
    seats: int = Field(ge=1, le=4)
    is_active: bool = True


class AvailabilityOut(AvailabilityInput):
    weekdays: list[Weekday]
    outbound_window: TimeWindow  # the first driving day's window
    schedule: list[AvailabilityDay]  # always the effective windows for every driving day
    id: uuid.UUID
    updated_at: datetime


class LocationSample(BaseModel):
    model_config = ConfigDict(extra="forbid")
    seq: int = Field(ge=0)
    event_time: datetime
    lat: float = Field(ge=-90, le=90)
    lng: float = Field(ge=-180, le=180)
    accuracy_m: float | None = Field(default=None, ge=0)
    speed_mps: float | None = Field(default=None, ge=0)
    heading_deg: float | None = Field(default=None, ge=0, le=360)


class LocationBatch(BaseModel):
    model_config = ConfigDict(extra="forbid")
    device_id: str = Field(min_length=1, max_length=64)
    samples: list[LocationSample] = Field(min_length=1, max_length=500)
