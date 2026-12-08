"""Metric GiST indexes for spatial range queries (Task-2.4, NFR-01).

The baseline GiST indexes are on geometry(4326), but every metric filter runs on geography or a projection,
which a 4326 geometry index cannot serve. Adds a stored driver route line indexed in UTM zone 43N
(EPSG:32643, metres; covers Lahore) and geography indexes on commute pickup and drop-off points.

Revision ID: e2a8c4d6f0b1
Revises: d1f7b3c5e9a4
Create Date: 2026-12-08
"""

from collections.abc import Sequence

from alembic import op

revision: str = "e2a8c4d6f0b1"
down_revision: str | Sequence[str] | None = "d1f7b3c5e9a4"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    for stmt in (
        """ALTER TABLE driver_availability ADD COLUMN route_line geometry(LineString, 4326)
           GENERATED ALWAYS AS (ST_MakeLine(origin_geom, destination_geom)) STORED""",
        "CREATE INDEX idx_availability_route_utm ON driver_availability USING gist (ST_Transform(route_line, 32643))",
        "CREATE INDEX idx_subscriptions_pickup_geog ON recurring_subscriptions USING gist ((pickup_geom::geography))",
        "CREATE INDEX idx_subscriptions_dropoff_geog ON recurring_subscriptions USING gist ((dropoff_geom::geography))",
    ):
        op.execute(stmt)


def downgrade() -> None:
    for stmt in (
        "DROP INDEX idx_subscriptions_dropoff_geog",
        "DROP INDEX idx_subscriptions_pickup_geog",
        "DROP INDEX idx_availability_route_utm",
        "ALTER TABLE driver_availability DROP COLUMN route_line",
    ):
        op.execute(stmt)
