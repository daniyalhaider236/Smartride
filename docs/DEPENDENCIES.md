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
| tzdata | 2026.6 | Apache-2.0 | Supporting (IANA zone data so Asia/Karachi resolves on Windows) |
| apscheduler | 3.11.3 | MIT | ADR-0001 / ADR-0005 worker scheduler |
| deap | 1.4.3 | LGPL-3.0 | AIDR-0001 (Task-5.1 genetic algorithm); pulls in numpy 2.5.5 (BSD-3-Clause) |
| matplotlib (dev only) | 3.10.8 | Matplotlib License (PSF-based, BSD-compatible) | Task-5.2 benchmark convergence plot (AIDR-0001 §2.3); not used at runtime |
| scikit-learn (dev only) | 1.7.2 | BSD-3-Clause | AIDR-0002 (Task-5.3 training, Platt/isotonic calibration, random forest challenger); runtime uses the exported JSON model; pulls in scipy 1.18.1 (BSD-3-Clause), joblib (BSD-3-Clause), threadpoolctl (BSD-3-Clause) |
| firebase_messaging (mobile) | 17.1.0 | BSD-3-Clause | ADR-0001/ADR-0003 FCM; Task-3.8 push registration and foreground banners |
| url_launcher (mobile) | 6.3.3 | BSD-3-Clause | Task-3.5 SOS: native SMS intent and one-tap dial (FR12-03) |
| camera (mobile) | 0.12.2 | BSD-3-Clause | Task-2.2 guided document capture with a guide-frame overlay (FR02-01); microphone and storage permissions removed in the app manifest |
| image (mobile) | 4.13.1 | MIT | Task-2.2 crop, blur/darkness check and JPEG compression under 500 KB, in pure Dart (FR02-01) |
| httpx (dev) | 0.28.1 | BSD-3-Clause | Testing |
| pytest (dev) | 9.2.0 | MIT | PROFILE test runner |
| pytest-asyncio (dev) | 1.5.0 | Apache-2.0 | Testing |

## Tools (outside the repository, `D:\dev\venvs\tools`)

| Package | Version | Use |
|---|---|---|
| openapi-spec-validator | 0.9.0 | Validate `packages/contracts/openapi.yaml` |
| openapi-generator-cli | 7.28.0 (`D:\dev	ools`, SHA-1 verified, Apache-2.0) | Generate the Dart client (`dart-dio`, built_value) |

No security advisory check has been run yet.
- GitHub CLI 2.106.1 at `D:\dev\gh` (outside the repository): pushes and pull requests

## Mobile (`apps/mobile/pubspec.yaml`)

| Package / asset | Version | Licence | Basis |
|---|---|---|---|
| flutter_riverpod | 2.6.1 | MIT | ADR-0003 |
| go_router | ^18.1.5 | BSD-3-Clause | ADR-0007 |
| dio | ^5.11.1 | MIT | ADR-0003 |
| flutter_secure_storage | ^11.2.0 | BSD-3-Clause | ADR-0003 |
| built_collection | ^5.1.2 | BSD-3-Clause | Generated client |
| uuid | ^4.6.0 | MIT | Request and device IDs |
| smartride_api (generated, path package) | 0.1.1 contract | — | ADR-0001 codegen |
| firebase_core | ^5.2.0 | BSD-3-Clause | ADR-0007 |
| firebase_auth | ^7.1.0 | BSD-3-Clause | ADR-0007 |
| maplibre_gl | ^0.28.1 | BSD-3-Clause | ADR-0008 (map; built for Java 17, see apps/mobile/android/build.gradle.kts) |
| location | ^10.2.0 | MIT | ADR-0007 (driver GPS; Task-4.5 tracker shares it with the app in the background) |
| flutter_foreground_task | ^11.0.3 | MIT | ADR-0003 §2.2 (location foreground service and battery exemption, Task-4.5) |
| built_value (dev) | ^8.13.1 | BSD-3-Clause | Supporting (tests deserialise generated models) |
| Google Services Gradle plugin | 4.6.0 | Apache-2.0 | Firebase config |
| Plus Jakarta Sans (variable font, bundled) | google/fonts main, fetched 2026-12-05 | SIL OFL 1.1 (`assets/fonts/OFL.txt`) | FDR-0002 |

## Web admin (apps/web-admin, Task-4.8, ADR-0004)

| Package | Version | Licence | Basis |
|---|---|---|---|
| @tanstack/react-query | 5.108.6 | MIT | ADR-0004 |
| @tanstack/react-virtual | 3.14.32 | MIT | Task-4.8 supporting (build/test/virtualised table) |
| maplibre-gl | 6.21.0 | BSD-3-Clause | ADR-0004 |
| react | 19.3.1 | MIT | ADR-0004 |
| react-dom | 19.3.1 | MIT | ADR-0004 |
| react-map-gl | 8.1.3 | MIT | ADR-0004 |
| zustand | 5.1.0 | MIT | ADR-0004 |
| @tailwindcss/vite | 4.3.5 | MIT | ADR-0004 |
| @testing-library/jest-dom | 8.0.0 | MIT | Task-4.8 supporting (build/test/virtualised table) |
| @testing-library/react | 16.3.3 | MIT | Task-4.8 supporting (build/test/virtualised table) |
| @testing-library/user-event | 14.6.14 | MIT | Task-4.8 supporting (build/test/virtualised table) |
| @types/react | 19.3.3 | MIT | Task-4.8 supporting (build/test/virtualised table) |
| @types/react-dom | 19.3.0 | MIT | Task-4.8 supporting (build/test/virtualised table) |
| @vitejs/plugin-react | 6.3.1 | MIT | Task-4.8 supporting (build/test/virtualised table) |
| jsdom | 29.1.1 | MIT | Task-4.8 supporting (build/test/virtualised table) |
| tailwindcss | 4.3.5 | MIT | ADR-0004 |
| typescript | 7.0.2 | Apache-2.0 | ADR-0004 |
| vite | 8.4.1 | MIT | ADR-0004 |
| vitest | 5.1.2 | MIT | Task-4.8 supporting (build/test/virtualised table) |
