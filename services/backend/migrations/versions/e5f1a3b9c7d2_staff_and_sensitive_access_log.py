"""Dispatcher console staff accounts and the append-only sensitive access log (Task-4.8; DDR-0001 §2.3).

Revision ID: e5f1a3b9c7d2
Revises: d4e8b2c6a1f7
Create Date: 2026-12-08
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "e5f1a3b9c7d2"
down_revision: str | Sequence[str] | None = "d4e8b2c6a1f7"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "staff_users",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True, server_default=sa.text("gen_random_uuid()")),
        sa.Column("email", sa.String(120), nullable=False, unique=True),
        sa.Column("display_name", sa.String(60), nullable=False),
        sa.Column("password_hash", sa.String(255), nullable=False),
        sa.Column("role", sa.String(20), nullable=False),
        sa.Column("is_active", sa.Boolean(), nullable=False, server_default=sa.text("true")),
        sa.Column("failed_logins", sa.SmallInteger(), nullable=False, server_default="0"),
        sa.Column("locked_until", sa.DateTime(timezone=True)),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.CheckConstraint("role IN ('super_admin','dispatcher','safety_officer')", name="ck_staff_role"),
    )
    op.create_table(
        "sensitive_access_log",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True, server_default=sa.text("gen_random_uuid()")),
        sa.Column("actor_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("target_user_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("resource_type", sa.String(50), nullable=False),
        sa.Column("access_reason", sa.String(255), nullable=False),
        sa.Column("safety_event_id", postgresql.UUID(as_uuid=True)),
        sa.Column("accessed_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
    )
    op.create_index("ix_sensitive_access_log_target_user_id", "sensitive_access_log", ["target_user_id"])
    # Append-only (DDR-0001 "UPDATE and DELETE permanently revoked"): enforced for every role, the owner included.
    op.execute("""
        CREATE FUNCTION sensitive_access_log_append_only() RETURNS trigger LANGUAGE plpgsql AS $$
        BEGIN RAISE EXCEPTION 'sensitive_access_log is append-only'; END $$;
    """)
    op.execute("""
        CREATE TRIGGER trg_sensitive_access_log_append_only BEFORE UPDATE OR DELETE ON sensitive_access_log
        FOR EACH ROW EXECUTE FUNCTION sensitive_access_log_append_only();
    """)


def downgrade() -> None:
    op.execute("DROP TRIGGER IF EXISTS trg_sensitive_access_log_append_only ON sensitive_access_log")
    op.execute("DROP FUNCTION IF EXISTS sensitive_access_log_append_only()")
    op.drop_table("sensitive_access_log")
    op.drop_table("staff_users")
