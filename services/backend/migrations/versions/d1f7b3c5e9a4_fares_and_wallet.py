"""Fare negotiation, simulated wallet and weekly cash settlement (Task-2.6, FR09).

Revision ID: d1f7b3c5e9a4
Revises: c9e5a1b3d7f2
Create Date: 2026-12-08
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "d1f7b3c5e9a4"
down_revision: str | Sequence[str] | None = "c9e5a1b3d7f2"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

KINDS = ("'confirm_reminder','assignment','safety_alert','sos_alert','sos_sms','noshow_reminder','standby_alert',"
         "'driver_check','backup_offer','driver_changed','offer_closed','verification'")
OLD, NEW = f"kind IN ({KINDS})", f"kind IN ({KINDS},'fare')"
UUID = postgresql.UUID(as_uuid=True)
TS = sa.DateTime(timezone=True)


def _users(name: str, nullable: bool = False) -> sa.Column:
    return sa.Column(name, UUID, sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=nullable, index=True)


def upgrade() -> None:
    op.add_column("vehicles", sa.Column("engine_cc", sa.SmallInteger()))
    op.add_column("daily_ride_instances", sa.Column("fare_agreed_pkr", sa.Integer()))
    op.add_column("daily_ride_instances", sa.Column("fare_agreed_at", TS))
    op.create_table(
        "fare_sessions",
        sa.Column("id", UUID, primary_key=True),
        sa.Column("ride_id", UUID, sa.ForeignKey("daily_ride_instances.id", ondelete="CASCADE"), nullable=False,
                  unique=True),
        sa.Column("trip_id", UUID, sa.ForeignKey("trips.id", ondelete="CASCADE"), nullable=False, index=True),
        _users("rider_id"), _users("driver_id"),
        sa.Column("distance_m", sa.Float(), nullable=False),
        sa.Column("fuel_cost_pkr", sa.Integer(), nullable=False),
        sa.Column("fair_low_pkr", sa.Integer(), nullable=False),
        sa.Column("fair_high_pkr", sa.Integer(), nullable=False),
        sa.Column("market_fair_pkr", sa.Integer(), nullable=False),
        sa.Column("fuel_price", sa.Float(), nullable=False),
        sa.Column("status", sa.String(8), nullable=False, server_default="open"),
        sa.Column("flagged", sa.Boolean(), nullable=False, server_default=sa.text("false")),
        sa.Column("agreed_pkr", sa.Integer()),
        sa.Column("closed_at", TS),
        sa.Column("created_at", TS, server_default=sa.func.now(), nullable=False),
        sa.CheckConstraint("status IN ('open','agreed','rejected')", name="ck_fare_session_status"),
    )
    op.create_table(
        "fare_bids",
        sa.Column("id", UUID, primary_key=True),
        sa.Column("session_id", UUID, sa.ForeignKey("fare_sessions.id", ondelete="CASCADE"), nullable=False,
                  index=True),
        sa.Column("seq", sa.Integer(), nullable=False),
        sa.Column("by_role", sa.String(6), nullable=False),
        sa.Column("action", sa.String(8), nullable=False),
        sa.Column("amount_pkr", sa.Integer()),
        sa.Column("deviation", sa.Float()),
        sa.Column("flagged", sa.Boolean(), nullable=False, server_default=sa.text("false")),
        sa.Column("created_at", TS, nullable=False),
        sa.CheckConstraint("by_role IN ('rider','driver')", name="ck_fare_bid_role"),
        sa.CheckConstraint("action IN ('offer','counter','accept','reject','baseline')", name="ck_fare_bid_action"),
        sa.UniqueConstraint("session_id", "seq", name="uq_fare_bid_seq"),
    )
    op.create_table(
        "weekly_settlements",
        sa.Column("id", UUID, primary_key=True),
        sa.Column("week_start", sa.Date(), nullable=False),
        _users("driver_id"), _users("rider_id"),
        sa.Column("amount_pkr", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("rides", sa.SmallInteger(), nullable=False, server_default="0"),
        sa.Column("status", sa.String(8), nullable=False, server_default="open"),
        sa.Column("settled_at", TS),
        sa.CheckConstraint("status IN ('open','settled')", name="ck_settlement_status"),
        sa.UniqueConstraint("week_start", "driver_id", "rider_id", name="uq_settlement_week_pair"),
    )
    op.create_table(
        "wallet_entries",
        sa.Column("id", UUID, primary_key=True),
        _users("user_id"),
        sa.Column("ride_id", UUID, sa.ForeignKey("daily_ride_instances.id", ondelete="CASCADE")),
        sa.Column("settlement_id", UUID, sa.ForeignKey("weekly_settlements.id", ondelete="CASCADE")),
        sa.Column("entry", sa.String(14), nullable=False),
        sa.Column("amount_pkr", sa.Integer(), nullable=False),
        sa.Column("week_start", sa.Date(), nullable=False),
        sa.Column("created_at", TS, nullable=False),
        sa.CheckConstraint("entry IN ('escrow_hold','escrow_credit','cash_settled')", name="ck_wallet_entry"),
    )
    # Ledger rows are never edited (FR09-03; TC-09 "agreed fare immutable"). Deletion happens only through the
    # account-deletion cascade (FR01), so DELETE is not blocked.
    for stmt in (
        """CREATE FUNCTION ledger_no_update() RETURNS trigger LANGUAGE plpgsql AS $$
           BEGIN RAISE EXCEPTION '% rows are append-only', TG_TABLE_NAME; END $$""",
        """CREATE TRIGGER trg_wallet_entries_no_update BEFORE UPDATE ON wallet_entries
           FOR EACH ROW EXECUTE FUNCTION ledger_no_update()""",
        """CREATE TRIGGER trg_fare_bids_no_update BEFORE UPDATE ON fare_bids
           FOR EACH ROW EXECUTE FUNCTION ledger_no_update()""",
        """CREATE FUNCTION ride_fare_write_once() RETURNS trigger LANGUAGE plpgsql AS $$
           BEGIN
             IF OLD.fare_agreed_pkr IS NOT NULL AND NEW.fare_agreed_pkr IS DISTINCT FROM OLD.fare_agreed_pkr THEN
               RAISE EXCEPTION 'agreed fare is final';
             END IF;
             RETURN NEW;
           END $$""",
        """CREATE TRIGGER trg_ride_fare_write_once BEFORE UPDATE OF fare_agreed_pkr ON daily_ride_instances
           FOR EACH ROW EXECUTE FUNCTION ride_fare_write_once()""",
    ):
        op.execute(stmt)
    op.drop_constraint("ck_outbox_kind", "outbox", type_="check")
    op.create_check_constraint("ck_outbox_kind", "outbox", NEW)


def downgrade() -> None:
    op.execute("DELETE FROM outbox WHERE kind = 'fare'")
    op.drop_constraint("ck_outbox_kind", "outbox", type_="check")
    op.create_check_constraint("ck_outbox_kind", "outbox", OLD)
    op.execute("DROP TRIGGER IF EXISTS trg_ride_fare_write_once ON daily_ride_instances")
    op.execute("DROP FUNCTION IF EXISTS ride_fare_write_once()")
    op.drop_table("wallet_entries")
    op.drop_table("weekly_settlements")
    op.drop_table("fare_bids")
    op.drop_table("fare_sessions")
    op.execute("DROP FUNCTION IF EXISTS ledger_no_update()")
    op.drop_column("daily_ride_instances", "fare_agreed_at")
    op.drop_column("daily_ride_instances", "fare_agreed_pkr")
    op.drop_column("vehicles", "engine_cc")
