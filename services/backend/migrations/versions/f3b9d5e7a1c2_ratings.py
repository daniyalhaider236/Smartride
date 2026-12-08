"""Two-way ratings and rider punctuality (Task-5.9; FR14-01, UC14, TC-14).

Revision ID: f3b9d5e7a1c2
Revises: e2a8c4d6f0b1
Create Date: 2026-12-09
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision: str = "f3b9d5e7a1c2"
down_revision: str | Sequence[str] | None = "e2a8c4d6f0b1"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

UUID = postgresql.UUID(as_uuid=True)


def upgrade() -> None:
    op.add_column("users", sa.Column("punctuality_score", sa.Float(), nullable=False, server_default=sa.text("0.9")))
    op.create_table(
        "ratings",
        sa.Column("id", UUID, primary_key=True),
        sa.Column("ride_id", UUID, sa.ForeignKey("daily_ride_instances.id", ondelete="CASCADE"), nullable=False),
        sa.Column("trip_id", UUID, sa.ForeignKey("trips.id", ondelete="CASCADE"), nullable=False),
        sa.Column("rater_id", UUID, sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("ratee_id", UUID, sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("rater_role", sa.String(6), nullable=False),
        sa.Column("stars", sa.SmallInteger(), nullable=False),
        sa.Column("tags", postgresql.ARRAY(sa.String(20)), nullable=False, server_default="{}"),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.UniqueConstraint("ride_id", "rater_id", name="uq_rating_ride_rater"),
        sa.CheckConstraint("stars BETWEEN 1 AND 5", name="ck_rating_stars"),
        sa.CheckConstraint("rater_role IN ('rider','driver')", name="ck_rating_role"),
        sa.CheckConstraint("rater_id <> ratee_id", name="ck_rating_not_self"),
    )
    op.create_index("idx_ratings_ratee_time", "ratings", ["ratee_id", "created_at"])
    # Append-only, like the fare and wallet ledgers (function from d1f7b3c5e9a4).
    op.execute("CREATE TRIGGER trg_ratings_no_update BEFORE UPDATE ON ratings "
               "FOR EACH ROW EXECUTE FUNCTION ledger_no_update()")


def downgrade() -> None:
    op.drop_table("ratings")
    op.drop_column("users", "punctuality_score")
