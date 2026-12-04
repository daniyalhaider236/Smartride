# Dependencies

Libraries added under `AGENTS.md`. Versions are pinned where installed; licences are from package metadata.

## Backend (`services/backend/pyproject.toml`)

| Package | Version | Licence | Basis |
|---|---|---|---|
| fastapi | 0.165.1 | MIT | ADR-0001 |
| uvicorn[standard] | 0.55.0 | BSD-3-Clause | ADR-0001 |
| pydantic | 2.14.4 | MIT | ADR-0001 / PROFILE |
| pydantic-settings | 2.16.4 | MIT | Supporting (settings) |
| sqlalchemy[asyncio] | 2.1.9 | MIT | ADR-0002 |
| asyncpg | 0.32.0 | Apache-2.0 | ADR-0002 |
| geoalchemy2 | 0.21.0 | MIT | ADR-0002 |
| alembic | 1.20.1 | MIT | DDR-0001 |
| pyjwt | 2.15.1 | MIT | Supporting (ADR-0001 JWT) |
| firebase-admin | 7.8.0 | Apache-2.0 | ADR-0001 |
| httpx (dev) | 0.28.1 | BSD-3-Clause | Testing |
| pytest (dev) | 9.2.0 | MIT | PROFILE test runner |
| pytest-asyncio (dev) | 1.5.0 | Apache-2.0 | Testing |

## Tools (outside the repository, `D:\dev\venvs\tools`)

| Package | Version | Use |
|---|---|---|
| openapi-spec-validator | 0.9.0 | Validate `packages/contracts/openapi.yaml` |

No security advisory check has been run yet.
- GitHub CLI 2.106.1 at `D:\dev\gh` (outside the repository): pushes and pull requests

## Mobile (`apps/mobile/pubspec.yaml`)

| Package / asset | Version | Licence | Basis |
|---|---|---|---|
| flutter_riverpod | 2.6.1 | MIT | ADR-0003 |
| go_router | ^18.1.5 | BSD-3-Clause | ADR-0007 |
| Plus Jakarta Sans (variable font, bundled) | google/fonts main, fetched 2026-12-05 | SIL OFL 1.1 (`assets/fonts/OFL.txt`) | FDR-0002 |
