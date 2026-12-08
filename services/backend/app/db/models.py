"""Relational schema for the prototype journey (ADR-0002, DDR-0001, ADR-0006).

Geometry is stored as EPSG:4326. Distances in metres must be computed on `geography`
or a metric projection, never by buffering 4326 with a metre value (ADR-0002).
"""

import uuid
from datetime import date, datetime, time
from typing import Any

from geoalchemy2 import Geometry
from sqlalchemy import (
    Computed,
    BigInteger,
    Boolean,
    CheckConstraint,
    Date,
    DateTime,
    Float,
    ForeignKey,
    Index,
    Integer,
    SmallInteger,
    String,
    Text,
    Time,
    UniqueConstraint,
    func,
    text,
)
from sqlalchemy.dialects.postgresql import ARRAY, JSONB, UUID
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column

POINT = Geometry("POINT", srid=4326, spatial_index=False)
LINE = Geometry("LINESTRING", srid=4326, spatial_index=False)


class Base(DeclarativeBase):
    pass


def _id() -> Mapped[uuid.UUID]:
    return mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)


def _created() -> Mapped[datetime]:
    return mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)


class User(Base):
    __tablename__ = "users"
    __table_args__ = (
        CheckConstraint("active_role IN ('rider','driver')", name="ck_users_active_role"),
    )
    id: Mapped[uuid.UUID] = _id()
    firebase_uid: Mapped[str] = mapped_column(String(128), unique=True, nullable=False)
    phone_e164: Mapped[str | None] = mapped_column(String(20), unique=True)
    display_name: Mapped[str | None] = mapped_column(String(60))
    roles: Mapped[list[str]] = mapped_column(ARRAY(String(10)), nullable=False, server_default="{rider}")
    active_role: Mapped[str] = mapped_column(String(10), nullable=False, server_default="rider")
    is_active: Mapped[bool] = mapped_column(Boolean, nullable=False, server_default=text("true"))
    # Rider punctuality (FR14-01, ERD USERS.punctuality_score), refreshed nightly from ratings and no-shows.
    punctuality_score: Mapped[float] = mapped_column(Float, nullable=False, server_default=text("0.9"))
    created_at: Mapped[datetime] = _created()
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False
    )


class RefreshToken(Base):
    __tablename__ = "refresh_tokens"
    id: Mapped[uuid.UUID] = _id()
    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), index=True)
    token_hash: Mapped[str] = mapped_column(String(64), unique=True, nullable=False)
    device_id: Mapped[str | None] = mapped_column(String(64))
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    revoked_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = _created()


class DriverProfile(Base):
    __tablename__ = "driver_profiles"
    __table_args__ = (
        CheckConstraint(
            "verification_status IN ('unverified','pending','approved','rejected')",
            name="ck_driver_profiles_status",
        ),
    )
    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), primary_key=True)
    verification_status: Mapped[str] = mapped_column(String(12), nullable=False, server_default="unverified")
    created_at: Mapped[datetime] = _created()
    # Task-2.2 (FR02): submitted fields and the review outcome. The CNIC number is sensitive: masked in the console
    # and revealed only with an audit row (FR02-03).
    cnic_number: Mapped[str | None] = mapped_column(String(13))
    licence_number: Mapped[str | None] = mapped_column(String(30))
    submitted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    reviewed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    reviewed_by: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("staff_users.id", ondelete="SET NULL"))
    rejection_code: Mapped[str | None] = mapped_column(String(30))


class DriverDocument(Base):
    """One uploaded scan; the latest submitted set is the one under review (Task-2.2, FR02-01)."""

    __tablename__ = "driver_documents"
    __table_args__ = (
        CheckConstraint("kind IN ('cnic_front','cnic_back','licence','vehicle_registration')", name="ck_doc_kind"),
        CheckConstraint("status IN ('submitted','superseded')", name="ck_doc_status"),
    )
    id: Mapped[uuid.UUID] = _id()
    driver_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("driver_profiles.user_id", ondelete="CASCADE"),
                                                 nullable=False, index=True)
    kind: Mapped[str] = mapped_column(String(20), nullable=False)
    storage_key: Mapped[str] = mapped_column(String(200), nullable=False, unique=True)
    content_type: Mapped[str] = mapped_column(String(40), nullable=False)
    size_bytes: Mapped[int] = mapped_column(Integer, nullable=False)
    status: Mapped[str] = mapped_column(String(10), nullable=False, server_default="submitted")
    created_at: Mapped[datetime] = _created()


class Vehicle(Base):
    __tablename__ = "vehicles"
    __table_args__ = (CheckConstraint("seats BETWEEN 1 AND 4", name="ck_vehicles_seats"),)
    id: Mapped[uuid.UUID] = _id()
    driver_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("driver_profiles.user_id", ondelete="CASCADE"), index=True)
    make_model: Mapped[str] = mapped_column(String(60), nullable=False)
    colour: Mapped[str | None] = mapped_column(String(30))
    plate: Mapped[str] = mapped_column(String(15), nullable=False)
    seats: Mapped[int] = mapped_column(SmallInteger, nullable=False)
    engine_cc: Mapped[int | None] = mapped_column(SmallInteger)  # fuel use for the fare baseline (FR09-01)
    is_active: Mapped[bool] = mapped_column(Boolean, nullable=False, server_default=text("true"))
    created_at: Mapped[datetime] = _created()


class DriverAvailability(Base):
    __tablename__ = "driver_availability"
    __table_args__ = (
        CheckConstraint("days_mask BETWEEN 1 AND 127", name="ck_availability_days"),
        CheckConstraint("seats BETWEEN 1 AND 4", name="ck_availability_seats"),
        CheckConstraint("outbound_start < outbound_end", name="ck_availability_outbound_window"),
        CheckConstraint(
            "(return_start IS NULL AND return_end IS NULL) OR return_start < return_end",
            name="ck_availability_return_window",
        ),
        Index("idx_availability_origin", "origin_geom", postgresql_using="gist"),
        Index("idx_availability_destination", "destination_geom", postgresql_using="gist"),
        # Task-2.4: route range queries run in projected metres (UTM 43N), so the index is on that expression.
        Index("idx_availability_route_utm", text("ST_Transform(route_line, 32643)"), postgresql_using="gist"),
    )
    id: Mapped[uuid.UUID] = _id()
    driver_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("driver_profiles.user_id", ondelete="CASCADE"), unique=True, nullable=False
    )
    origin_geom: Mapped[Any] = mapped_column(POINT, nullable=False)
    origin_label: Mapped[str | None] = mapped_column(String(120))
    destination_geom: Mapped[Any] = mapped_column(POINT, nullable=False)
    destination_label: Mapped[str | None] = mapped_column(String(120))
    # The driver's straight route, kept by the database (never written by the app) for indexed range queries.
    route_line: Mapped[Any] = mapped_column(
        LINE, Computed("ST_MakeLine(origin_geom, destination_geom)", persisted=True))
    days_mask: Mapped[int] = mapped_column(SmallInteger, nullable=False, comment="bit 0 = Monday")
    outbound_start: Mapped[time] = mapped_column(Time, nullable=False)
    outbound_end: Mapped[time] = mapped_column(Time, nullable=False)
    return_start: Mapped[time | None] = mapped_column(Time)
    return_end: Mapped[time | None] = mapped_column(Time)
    seats: Mapped[int] = mapped_column(SmallInteger, nullable=False)
    is_active: Mapped[bool] = mapped_column(Boolean, nullable=False, server_default=text("true"))
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False
    )


class AvailabilityDayWindow(Base):
    """Per-weekday windows for a driver whose times differ by day (Task-3.12). With no rows, every day in
    `days_mask` uses the windows on `driver_availability`; with rows, each running day has its own row."""

    __tablename__ = "availability_day_windows"
    __table_args__ = (
        CheckConstraint("weekday BETWEEN 0 AND 6", name="ck_day_windows_weekday"),
        CheckConstraint("outbound_start < outbound_end", name="ck_day_windows_outbound"),
        CheckConstraint("(return_start IS NULL AND return_end IS NULL) OR return_start < return_end",
                        name="ck_day_windows_return"),
    )
    availability_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("driver_availability.id", ondelete="CASCADE"), primary_key=True)
    weekday: Mapped[int] = mapped_column(SmallInteger, primary_key=True, comment="0 = Monday")
    outbound_start: Mapped[time] = mapped_column(Time, nullable=False)
    outbound_end: Mapped[time] = mapped_column(Time, nullable=False)
    return_start: Mapped[time | None] = mapped_column(Time)
    return_end: Mapped[time | None] = mapped_column(Time)


class CommuteDayTime(Base):
    """Per-weekday pickup times for a commute whose times differ by day (Task-3.12). With no rows, every day in
    `days_mask` uses the times on `recurring_subscriptions`; with rows, each commute day has its own row."""

    __tablename__ = "commute_day_times"
    __table_args__ = (
        CheckConstraint("weekday BETWEEN 0 AND 6", name="ck_day_times_weekday"),
        CheckConstraint("return_time IS NULL OR return_time > outbound_time", name="ck_day_times_order"),
    )
    subscription_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("recurring_subscriptions.id", ondelete="CASCADE"), primary_key=True)
    weekday: Mapped[int] = mapped_column(SmallInteger, primary_key=True, comment="0 = Monday")
    outbound_time: Mapped[time] = mapped_column(Time, nullable=False)
    return_time: Mapped[time | None] = mapped_column(Time)


class RecurringSubscription(Base):
    """A rider's commute (API name: Commute)."""

    __tablename__ = "recurring_subscriptions"
    __table_args__ = (
        CheckConstraint("days_mask BETWEEN 1 AND 127", name="ck_subscriptions_days"),
        CheckConstraint("status IN ('active','paused','cancelled','expired')", name="ck_subscriptions_status"),
        CheckConstraint("end_date IS NULL OR end_date >= start_date", name="ck_subscriptions_dates"),
        Index("idx_subscriptions_pickup", "pickup_geom", postgresql_using="gist"),
        Index("idx_subscriptions_dropoff", "dropoff_geom", postgresql_using="gist"),
        Index("idx_subscriptions_pickup_geog", text("(pickup_geom::geography)"), postgresql_using="gist"),
        Index("idx_subscriptions_dropoff_geog", text("(dropoff_geom::geography)"), postgresql_using="gist"),
    )
    id: Mapped[uuid.UUID] = _id()
    rider_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), index=True)
    pickup_geom: Mapped[Any] = mapped_column(POINT, nullable=False)
    pickup_label: Mapped[str | None] = mapped_column(String(120))
    dropoff_geom: Mapped[Any] = mapped_column(POINT, nullable=False)
    dropoff_label: Mapped[str | None] = mapped_column(String(120))
    days_mask: Mapped[int] = mapped_column(SmallInteger, nullable=False, comment="bit 0 = Monday")
    outbound_time: Mapped[time] = mapped_column(Time, nullable=False)
    return_time: Mapped[time | None] = mapped_column(Time)
    start_date: Mapped[date] = mapped_column(Date, nullable=False)
    end_date: Mapped[date | None] = mapped_column(Date)
    timezone: Mapped[str] = mapped_column(String(40), nullable=False, server_default="Asia/Karachi")
    status: Mapped[str] = mapped_column(String(10), nullable=False, server_default="active")
    created_at: Mapped[datetime] = _created()


class Trip(Base):
    """One vehicle run carrying one or more riders (ADR-0006 shared vehicle trip)."""

    __tablename__ = "trips"
    __table_args__ = (
        CheckConstraint("leg IN ('outbound','return')", name="ck_trips_leg"),
        CheckConstraint("status IN ('planned','in_progress','completed','cancelled')", name="ck_trips_status"),
        CheckConstraint("active_seats >= 0 AND active_seats <= capacity", name="ck_trips_seats"),
        UniqueConstraint("driver_id", "service_date", "leg", name="uq_trips_driver_date_leg"),
        Index("idx_trips_route_line", "route_line", postgresql_using="gist"),
    )
    id: Mapped[uuid.UUID] = _id()
    driver_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("driver_profiles.user_id"), nullable=False)
    vehicle_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("vehicles.id"), nullable=False)
    service_date: Mapped[date] = mapped_column(Date, nullable=False, index=True)
    leg: Mapped[str] = mapped_column(String(8), nullable=False)
    status: Mapped[str] = mapped_column(String(12), nullable=False, server_default="planned")
    capacity: Mapped[int] = mapped_column(SmallInteger, nullable=False)
    active_seats: Mapped[int] = mapped_column(SmallInteger, nullable=False, server_default="0")
    route_line: Mapped[Any | None] = mapped_column(LINE)
    matching_run_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("job_runs.id"))
    started_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    completed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    route_confirmed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))  # "I'm on my way" (FR08)
    created_at: Mapped[datetime] = _created()


class DailyRideInstance(Base):
    """One rider, one service date, one leg (DDR-0001 recurrence idempotency)."""

    __tablename__ = "daily_ride_instances"
    __table_args__ = (
        CheckConstraint("leg IN ('outbound','return')", name="ck_rides_leg"),
        CheckConstraint(
            "status IN ('scheduled','confirmed','skipped','assigned','unassigned',"
            "'in_progress','completed','cancelled')",
            name="ck_rides_status",
        ),
        UniqueConstraint("subscription_id", "service_date", "leg", name="uq_rides_subscription_date_leg"),
        Index("idx_rides_date_status", "service_date", "status"),
    )
    id: Mapped[uuid.UUID] = _id()
    subscription_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("recurring_subscriptions.id", ondelete="CASCADE"), nullable=False
    )
    rider_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id"), nullable=False, index=True)
    service_date: Mapped[date] = mapped_column(Date, nullable=False)
    leg: Mapped[str] = mapped_column(String(8), nullable=False)
    pickup_time: Mapped[time] = mapped_column(Time, nullable=False)
    confirm_deadline: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    status: Mapped[str] = mapped_column(String(12), nullable=False, server_default="scheduled")
    trip_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("trips.id"), index=True)
    fare_agreed_pkr: Mapped[int | None] = mapped_column(Integer)  # FR09: written once, at agreement
    fare_agreed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False
    )


class TripMember(Base):
    __tablename__ = "trip_members"
    __table_args__ = (
        CheckConstraint(
            "status IN ('waiting','driver_arrived','onboard','dropped_off','no_show','removed')",
            name="ck_trip_members_status",
        ),
        UniqueConstraint("trip_id", "rider_id", name="uq_trip_members_trip_rider"),
        Index(
            "uq_trip_members_active_ride",
            "ride_instance_id",
            unique=True,
            postgresql_where=text("status <> 'removed'"),
        ),
    )
    id: Mapped[uuid.UUID] = _id()
    trip_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("trips.id", ondelete="CASCADE"), nullable=False, index=True)
    ride_instance_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("daily_ride_instances.id"), nullable=False)
    rider_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id"), nullable=False)
    pickup_order: Mapped[int] = mapped_column(SmallInteger, nullable=False)
    planned_pickup_time: Mapped[time | None] = mapped_column(Time)
    status: Mapped[str] = mapped_column(String(14), nullable=False, server_default="waiting")
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False
    )


class TripLocation(Base):
    """Durable driver GPS samples; event time and receipt time kept apart (DDR-0001)."""

    __tablename__ = "trip_locations"
    __table_args__ = (
        UniqueConstraint("trip_id", "device_id", "seq", name="uq_trip_locations_device_seq"),
        Index("idx_trip_locations_trip_time", "trip_id", "event_time"),
    )
    id: Mapped[int] = mapped_column(BigInteger, primary_key=True, autoincrement=True)
    trip_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("trips.id", ondelete="CASCADE"), nullable=False)
    device_id: Mapped[str] = mapped_column(String(64), nullable=False)
    seq: Mapped[int] = mapped_column(BigInteger, nullable=False)
    location: Mapped[Any] = mapped_column(POINT, nullable=False)
    accuracy_m: Mapped[float | None] = mapped_column(Float)
    speed_mps: Mapped[float | None] = mapped_column(Float)
    heading_deg: Mapped[float | None] = mapped_column(Float)
    event_time: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    received_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)


class SafetyEvent(Base):
    """SOS and anomaly incidents, written before any notification (ADR-0002, AIDR-0003)."""

    __tablename__ = "safety_events"
    __table_args__ = (
        CheckConstraint("type IN ('SOS','DEVIATION_ANOMALY','UNSCHEDULED_STOP')", name="ck_safety_type"),
        CheckConstraint(
            "status IN ('NEW','ACKNOWLEDGED','INVESTIGATING','RESOLVED')", name="ck_safety_status"
        ),
        UniqueConstraint("reporter_id", "client_event_id", name="uq_safety_client_event"),
        # System-raised anomalies (no reporter): one row per trip, type and episode (Task-5.4).
        Index("uq_safety_system_event", "trip_id", "type", "client_event_id", unique=True,
              postgresql_where=text("reporter_id IS NULL")),
    )
    id: Mapped[uuid.UUID] = _id()
    type: Mapped[str] = mapped_column(String(20), nullable=False)
    reporter_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("users.id"))
    trip_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("trips.id"), index=True)
    client_event_id: Mapped[str | None] = mapped_column(String(64))
    location: Mapped[Any | None] = mapped_column(POINT)
    event_time: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    status: Mapped[str] = mapped_column(String(14), nullable=False, server_default="NEW")
    evidence: Mapped[dict | None] = mapped_column(JSONB)
    created_at: Mapped[datetime] = _created()


class JobRun(Base):
    """Worker and matching runs (ADR-0005 job_runs)."""

    __tablename__ = "job_runs"
    __table_args__ = (
        CheckConstraint("status IN ('running','succeeded','failed')", name="ck_job_runs_status"),
        CheckConstraint("severity IN ('SEV-0','SEV-1','SEV-2')", name="ck_job_runs_severity"),
    )
    id: Mapped[uuid.UUID] = _id()
    job_name: Mapped[str] = mapped_column(String(40), nullable=False)
    service_date: Mapped[date | None] = mapped_column(Date)
    status: Mapped[str] = mapped_column(String(10), nullable=False, server_default="running")
    severity: Mapped[str] = mapped_column(String(5), nullable=False, server_default="SEV-0")
    started_at: Mapped[datetime] = _created()
    finished_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    summary: Mapped[dict | None] = mapped_column(JSONB)
    traceback: Mapped[str | None] = mapped_column(Text)
    duration_ms: Mapped[int | None] = mapped_column(Integer)


class Outbox(Base):
    """Notifications waiting to be sent, written in the same transaction as their cause (Task-2.7, ADR-0002 §2.3)."""

    __tablename__ = "outbox"
    __table_args__ = (
        CheckConstraint("kind IN ('confirm_reminder','assignment','safety_alert','sos_alert','sos_sms',"
                        "'noshow_reminder','standby_alert','driver_check','backup_offer','driver_changed',"
                        "'offer_closed','verification','fare')",
                        name="ck_outbox_kind"),
        CheckConstraint("status IN ('pending','sent','no_device','expired','dead')", name="ck_outbox_status"),
        CheckConstraint("(channel = 'push' AND user_id IS NOT NULL) OR (channel = 'sms' AND phone IS NOT NULL)",
                        name="ck_outbox_recipient"),
        Index("idx_outbox_due", "status", "next_attempt_at"),
    )
    id: Mapped[uuid.UUID] = _id()
    # Push goes to an account; SMS (Task-3.5) goes to a phone number that may not be a SmartRide account.
    channel: Mapped[str] = mapped_column(String(5), nullable=False, server_default="push")
    user_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), index=True)
    phone: Mapped[str | None] = mapped_column(String(20))
    kind: Mapped[str] = mapped_column(String(20), nullable=False)
    title: Mapped[str] = mapped_column(String(120), nullable=False)
    body: Mapped[str] = mapped_column(String(400), nullable=False)
    data: Mapped[dict | None] = mapped_column(JSONB)
    dedup_key: Mapped[str] = mapped_column(String(160), unique=True, nullable=False)
    status: Mapped[str] = mapped_column(String(10), nullable=False, server_default="pending")
    attempts: Mapped[int] = mapped_column(SmallInteger, nullable=False, server_default="0")
    next_attempt_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    expires_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    last_error: Mapped[str | None] = mapped_column(Text)
    created_at: Mapped[datetime] = _created()
    sent_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


class PushToken(Base):
    """A device's FCM registration token (Task-3.8). One per user and device; replaced when the token rotates."""

    __tablename__ = "push_tokens"
    __table_args__ = (UniqueConstraint("user_id", "device_id", name="uq_push_tokens_user_device"),)
    id: Mapped[uuid.UUID] = _id()
    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    device_id: Mapped[str] = mapped_column(String(64), nullable=False)
    token: Mapped[str] = mapped_column(String(4096), nullable=False)
    platform: Mapped[str] = mapped_column(String(10), nullable=False, server_default="android")
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False
    )


class EmergencyContact(Base):
    """People told when this user raises an SOS (Task-3.5, FR12-02/03). At most 3 per user; order = position."""

    __tablename__ = "emergency_contacts"
    __table_args__ = (
        CheckConstraint("position BETWEEN 1 AND 3", name="ck_emergency_contacts_position"),
        UniqueConstraint("user_id", "position", name="uq_emergency_contacts_user_position"),
    )
    id: Mapped[uuid.UUID] = _id()
    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    position: Mapped[int] = mapped_column(SmallInteger, nullable=False)
    name: Mapped[str] = mapped_column(String(40), nullable=False)
    phone_e164: Mapped[str] = mapped_column(String(20), nullable=False)
    created_at: Mapped[datetime] = _created()


class StaffUser(Base):
    """Dispatcher console account (Task-4.8, FR13-02). Created only from the command line (app.admin_cli)."""

    __tablename__ = "staff_users"
    __table_args__ = (
        CheckConstraint("role IN ('super_admin','dispatcher','safety_officer')", name="ck_staff_role"),
    )
    id: Mapped[uuid.UUID] = _id()
    email: Mapped[str] = mapped_column(String(120), unique=True, nullable=False)
    display_name: Mapped[str] = mapped_column(String(60), nullable=False)
    password_hash: Mapped[str] = mapped_column(String(255), nullable=False)
    role: Mapped[str] = mapped_column(String(20), nullable=False)
    is_active: Mapped[bool] = mapped_column(Boolean, nullable=False, server_default=text("true"))
    failed_logins: Mapped[int] = mapped_column(SmallInteger, nullable=False, server_default="0")
    locked_until: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = _created()


class SensitiveAccessLog(Base):
    """Append-only audit of every reveal of personal data (DDR-0001 §2.3, FR13-03). A trigger rejects UPDATE/DELETE."""

    __tablename__ = "sensitive_access_log"
    id: Mapped[uuid.UUID] = _id()
    actor_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), nullable=False)
    target_user_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), nullable=False, index=True)
    resource_type: Mapped[str] = mapped_column(String(50), nullable=False)
    access_reason: Mapped[str] = mapped_column(String(255), nullable=False)
    safety_event_id: Mapped[uuid.UUID | None] = mapped_column(UUID(as_uuid=True))
    accessed_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)


class DriverScore(Base):
    """Nightly precomputed driver score inputs (Task-5.3, AIDR-0002 §2.3 shadow mode): read at request time, never
    computed on the hot path."""

    __tablename__ = "driver_scores"
    driver_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("driver_profiles.user_id", ondelete="CASCADE"),
                                                 primary_key=True)
    n_trips: Mapped[int] = mapped_column(Integer, nullable=False)
    completion_rate: Mapped[float] = mapped_column(Float, nullable=False)
    punctuality: Mapped[float] = mapped_column(Float, nullable=False)
    rating: Mapped[float] = mapped_column(Float, nullable=False)
    incidents_per_10: Mapped[float] = mapped_column(Float, nullable=False)
    late_cancels_per_10: Mapped[float] = mapped_column(Float, nullable=False)
    ml_p: Mapped[float] = mapped_column(Float, nullable=False)
    alpha: Mapped[float] = mapped_column(Float, nullable=False)
    model_version: Mapped[str] = mapped_column(String(40), nullable=False)
    computed_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)


class RideRisk(Base):
    """No-show risk of one ride and the mitigation steps taken (Task-5.7; FR07-01..03, UC07)."""

    __tablename__ = "ride_risks"
    ride_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("daily_ride_instances.id", ondelete="CASCADE"),
                                               primary_key=True)
    p_no_show: Mapped[float] = mapped_column(Float, nullable=False)
    model: Mapped[str] = mapped_column(String(40), nullable=False)  # model version, or "rule_fallback"
    rain_known: Mapped[bool] = mapped_column(Boolean, nullable=False, server_default=text("false"))
    computed_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    reminder_sent_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    confirmed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    standby_driver_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("users.id", ondelete="SET NULL"))
    standby_alerted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


class TripReassignment(Base):
    """Escalation state of one trip whose driver has not initiated the route (Task-5.8, FR08, UC08)."""

    __tablename__ = "trip_reassignments"
    __table_args__ = (
        CheckConstraint("state IN ('primary_alerted','backups_queried','surge','reassigned','primary_resumed',"
                        "'unfilled')", name="ck_reassign_state"),
    )
    id: Mapped[uuid.UUID] = _id()
    trip_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("trips.id", ondelete="CASCADE"), unique=True, nullable=False)
    primary_driver_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id"), nullable=False)
    pickup_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    state: Mapped[str] = mapped_column(String(16), nullable=False)
    primary_alerted_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    backups_queried_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    surge_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    closed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    new_driver_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("users.id"))
    log: Mapped[list] = mapped_column(JSONB, nullable=False, server_default=text("'[]'::jsonb"))


class ReassignmentOffer(Base):
    __tablename__ = "reassignment_offers"
    __table_args__ = (
        CheckConstraint("tier IN ('backup','surge')", name="ck_offer_tier"),
        CheckConstraint("response IS NULL OR response IN ('accepted','declined','withdrawn')", name="ck_offer_response"),
        UniqueConstraint("reassignment_id", "driver_id", name="uq_offer_driver"),
    )
    id: Mapped[uuid.UUID] = _id()
    reassignment_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("trip_reassignments.id", ondelete="CASCADE"),
                                                       nullable=False, index=True)
    driver_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    tier: Mapped[str] = mapped_column(String(6), nullable=False)
    rank: Mapped[int] = mapped_column(SmallInteger, nullable=False)
    score: Mapped[float | None] = mapped_column(Float)
    distance_m: Mapped[float | None] = mapped_column(Float)
    offered_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    responded_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    response: Mapped[str | None] = mapped_column(String(9))


class FareSession(Base):
    """One fare negotiation between a rider and the trip's driver for one ride (Task-2.6, FR09, UC09)."""

    __tablename__ = "fare_sessions"
    __table_args__ = (CheckConstraint("status IN ('open','agreed','rejected')", name="ck_fare_session_status"),)
    id: Mapped[uuid.UUID] = _id()
    ride_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("daily_ride_instances.id", ondelete="CASCADE"),
                                               unique=True, nullable=False)
    trip_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("trips.id", ondelete="CASCADE"), nullable=False, index=True)
    rider_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    driver_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    distance_m: Mapped[float] = mapped_column(Float, nullable=False)
    fuel_cost_pkr: Mapped[int] = mapped_column(Integer, nullable=False)
    fair_low_pkr: Mapped[int] = mapped_column(Integer, nullable=False)
    fair_high_pkr: Mapped[int] = mapped_column(Integer, nullable=False)
    market_fair_pkr: Mapped[int] = mapped_column(Integer, nullable=False)
    fuel_price: Mapped[float] = mapped_column(Float, nullable=False)
    status: Mapped[str] = mapped_column(String(8), nullable=False, server_default="open")
    flagged: Mapped[bool] = mapped_column(Boolean, nullable=False, server_default=text("false"))
    agreed_pkr: Mapped[int | None] = mapped_column(Integer)
    closed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = _created()


class FareBid(Base):
    """Append-only: offers, counters and outcomes in order (FR09-02; audit view Q1.11)."""

    __tablename__ = "fare_bids"
    __table_args__ = (
        CheckConstraint("by_role IN ('rider','driver')", name="ck_fare_bid_role"),
        CheckConstraint("action IN ('offer','counter','accept','reject','baseline')", name="ck_fare_bid_action"),
        UniqueConstraint("session_id", "seq", name="uq_fare_bid_seq"),
    )
    id: Mapped[uuid.UUID] = _id()
    session_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("fare_sessions.id", ondelete="CASCADE"), nullable=False,
                                                  index=True)
    seq: Mapped[int] = mapped_column(Integer, nullable=False)  # order within the session, set under its row lock
    by_role: Mapped[str] = mapped_column(String(6), nullable=False)
    action: Mapped[str] = mapped_column(String(8), nullable=False)
    amount_pkr: Mapped[int | None] = mapped_column(Integer)
    deviation: Mapped[float | None] = mapped_column(Float)
    flagged: Mapped[bool] = mapped_column(Boolean, nullable=False, server_default=text("false"))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)


class Rating(Base):
    """Append-only two-way rating of one ride (Task-5.9; FR14-01, UC14). One per party per ride."""

    __tablename__ = "ratings"
    __table_args__ = (
        UniqueConstraint("ride_id", "rater_id", name="uq_rating_ride_rater"),  # UC14 exception
        CheckConstraint("stars BETWEEN 1 AND 5", name="ck_rating_stars"),
        CheckConstraint("rater_role IN ('rider','driver')", name="ck_rating_role"),
        CheckConstraint("rater_id <> ratee_id", name="ck_rating_not_self"),
        Index("idx_ratings_ratee_time", "ratee_id", "created_at"),
    )
    id: Mapped[uuid.UUID] = _id()
    ride_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("daily_ride_instances.id", ondelete="CASCADE"),
                                               nullable=False)
    trip_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("trips.id", ondelete="CASCADE"), nullable=False)
    rater_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    ratee_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    rater_role: Mapped[str] = mapped_column(String(6), nullable=False)
    stars: Mapped[int] = mapped_column(SmallInteger, nullable=False)
    tags: Mapped[list[str]] = mapped_column(ARRAY(String(20)), nullable=False, server_default="{}")
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)


class WalletEntry(Base):
    """Append-only simulated wallet (FR09-03, Revision D4): no real money moves."""

    __tablename__ = "wallet_entries"
    __table_args__ = (
        CheckConstraint("entry IN ('escrow_hold','escrow_credit','cash_settled')", name="ck_wallet_entry"),
    )
    id: Mapped[uuid.UUID] = _id()
    user_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    ride_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("daily_ride_instances.id", ondelete="CASCADE"))
    settlement_id: Mapped[uuid.UUID | None] = mapped_column(ForeignKey("weekly_settlements.id", ondelete="CASCADE"))
    entry: Mapped[str] = mapped_column(String(14), nullable=False)
    amount_pkr: Mapped[int] = mapped_column(Integer, nullable=False)  # + credit, - debit
    week_start: Mapped[date] = mapped_column(Date, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)


class WeeklySettlement(Base):
    """Cash owed by one rider to one driver for one week (FR09-03 weekly cash-settlement ledger)."""

    __tablename__ = "weekly_settlements"
    __table_args__ = (
        CheckConstraint("status IN ('open','settled')", name="ck_settlement_status"),
        UniqueConstraint("week_start", "driver_id", "rider_id", name="uq_settlement_week_pair"),
    )
    id: Mapped[uuid.UUID] = _id()
    week_start: Mapped[date] = mapped_column(Date, nullable=False)
    driver_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    rider_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    amount_pkr: Mapped[int] = mapped_column(Integer, nullable=False, server_default="0")
    rides: Mapped[int] = mapped_column(SmallInteger, nullable=False, server_default="0")
    status: Mapped[str] = mapped_column(String(8), nullable=False, server_default="open")
    settled_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
