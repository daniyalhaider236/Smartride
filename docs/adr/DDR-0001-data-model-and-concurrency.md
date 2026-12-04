# DDR-0001: Data Model, Schema Evolution & Concurrency Control

- **Status:** ACCEPTED
- **Date:** 2026-10-12
- **Authors:** Daniyal Haider, Umer Khalid
- **Supervisor:** Dr. Tahir Maqsood
- **Deciders:** Architecture Review Board (Daniyal Haider, Umer Khalid)
- **Supersedes:** N/A

---

## 1. Context and Problem Statement
In a recurring ride-sharing platform with real-time seat booking, high-concurrency race conditions can occur if multiple riders confirm the final seat of a carpool simultaneously. Furthermore, long-term operational health requires schema migrations to never cause downtime, and sensitive data access (CNIC scans, gender preferences) must be audit-logged.

## 2. Decision Outcome
**Chosen Architecture: Pessimistic Row Locking, Expand-Contract Migrations & Append-Only Audit Logging**

### 2.1 Concurrency & Seat Locking (Pessimistic Locking)
- To prevent seat overbooking, seat booking mutations execute inside an atomic database transaction using **Pessimistic Row Locking**:
  ```python
  async with session.begin():
      carpool = await session.execute(
          select(CarpoolGroup)
          .where(CarpoolGroup.id == carpool_id)
          .with_for_update()
      )
      if carpool.available_seats <= 0:
          raise SeatCapacityExceededError()
      carpool.available_seats -= 1
      session.add(Booking(carpool_id=carpool_id, rider_id=rider_id, status="CONFIRMED"))
  ```
- **Database-Level Invariant Constraints:**
  - `CHECK (active_seats >= 0 AND active_seats <= vehicle_capacity)`
  - `UNIQUE (subscription_id, service_date, leg)` ensures recurrence generation is strictly idempotent.
  - `UNIQUE (ride_instance_id, rider_id)` prevents a rider from securing duplicate seats on the same ride.

### 2.2 Schema Evolution Policy (Expand-Contract Discipline)
- All schema migrations managed via Alembic.
- **Golden Law 1 (No Direct Drops/Renames):** Field migrations must follow the Expand-Contract pattern:
  1. *Expand:* Add new column (nullable or with default) $\to$ Deploy application that writes to both old and new columns.
  2. *Backfill:* Migrate existing historical data.
  3. *Contract:* Remove old column in a subsequent release after all clients transition.
- **Golden Law 2 (Reversible Migrations):** Every `upgrade()` migration script MUST include a tested, fully functional `downgrade()` function.

### 2.3 Sensitive Data Audit Ledger (Delta D9, D22)
- Table `sensitive_access_log`:
  ```sql
  CREATE TABLE sensitive_access_log (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      actor_id UUID NOT NULL,
      target_user_id UUID NOT NULL,
      resource_type VARCHAR(50) NOT NULL, -- e.g., 'CNIC_IMAGE', 'PHONE_NUMBER'
      access_reason VARCHAR(255) NOT NULL,
      accessed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );
  ```
  This table is strictly **append-only**; `UPDATE` and `DELETE` grants are permanently revoked.

### 2.4 Event Time vs Ingestion Time Separation
All telemetry records store two distinct timestamps:
1. `event_time`: The hardware clock timestamp recorded by the mobile GPS sensor when the satellite fix occurred.
2. `received_at`: The server clock timestamp when the packet reached the backend.
These are never conflated, ensuring out-of-order mobile packets can be ordered correctly.

## 3. Consequences
- **Positive:** Zero double-booking bugs; zero downtime migrations; legal and academic compliance for student privacy.
- **Negative:** Pessimistic row locking requires short transaction lifecycles to avoid holding database row locks longer than a few milliseconds.
