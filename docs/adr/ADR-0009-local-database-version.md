# ADR-0009: PostgreSQL 18 and PostGIS 3.7 for Development and Prototype

- **Status:** ACCEPTED
- **Archetype:** ADR
- **Date:** 2026-12-04
- **Decision Owner:** Project owner, who proceeded with this option in a working session. Co-member and supervisor sign-off are not recorded.
- **Supersedes:** ADR-0002, for the **database and PostGIS version numbers on development and prototype machines only**.

## 1. Context and Problem Statement
ADR-0002 names PostgreSQL 16 with PostGIS 3.4. The development computer already runs PostgreSQL 18.3, and Docker is deferred.

## 2. Decision Drivers
Prototype due 2026-12-14; limited disk space; no Docker.

## 3. Considered Options
| # | Option | Outcome |
|---|---|---|
| 1 | Plain PostgreSQL without PostGIS | Rejected: spatial functions are required |
| 2 | Install PostgreSQL 16 beside 18 | Rejected: more disk space and setup |
| 3 | PostgreSQL 18 with its PostGIS 3.7 bundle | **Chosen** |
| 4 | PostgreSQL 16 and PostGIS 3.4 in Docker | Deferred with Docker |

## 4. Decision Outcome
Use the installed PostgreSQL 18 with PostGIS 3.7. All other rules of ADR-0002 and DDR-0001 stay.

## 5. Consequences
- **Positive:** database work can start immediately.
- **Negative:** a partner or server on version 16 may behave differently. Everyone should use the same versions, or SQL must avoid newer features. Deployment version is not decided here. Library compatibility with these versions is not yet verified.

## 6. 6-Month Reversibility Strategy
Schema changes go through Alembic migrations, which can be applied to a PostgreSQL 16 instance if no version-specific features are used.
