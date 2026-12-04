"""Request and response models matching packages/contracts/openapi.yaml."""

import uuid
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


class VehicleIO(BaseModel):
    model_config = ConfigDict(extra="forbid")
    make_model: str = Field(min_length=1, max_length=60)
    colour: str | None = Field(default=None, max_length=30)
    plate: str = Field(min_length=2, max_length=15)
    seats: int = Field(ge=1, le=4)


class DriverProfileInput(BaseModel):
    model_config = ConfigDict(extra="forbid")
    vehicle: VehicleIO


class DriverProfileOut(BaseModel):
    user_id: uuid.UUID
    vehicle: VehicleIO
    verification_status: Literal["unverified", "pending", "approved", "rejected"]
