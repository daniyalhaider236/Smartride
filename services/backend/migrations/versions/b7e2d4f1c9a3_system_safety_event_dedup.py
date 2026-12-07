"""One incident per anomaly episode: unique (trip, type, episode key) for system-raised safety events (Task-5.4).

Revision ID: b7e2d4f1c9a3
Revises: a1f3c9e2b7d4
Create Date: 2026-12-07
"""

from collections.abc import Sequence

from alembic import op

revision: str = "b7e2d4f1c9a3"
down_revision: str | Sequence[str] | None = "a1f3c9e2b7d4"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    # Expand step (DDR-0001): a new partial index; rows reported by a person keep uq_safety_client_event.
    op.execute("CREATE UNIQUE INDEX uq_safety_system_event ON safety_events (trip_id, type, client_event_id) "
               "WHERE reporter_id IS NULL")


def downgrade() -> None:
    op.execute("DROP INDEX IF EXISTS uq_safety_system_event")
