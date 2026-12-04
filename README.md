# SmartRide

Recurring-commute scheduling and carpooling platform. Final year project, COMSATS University Islamabad, Lahore Campus.

**Status:** setup stage. No product code yet.

## Layout

| Path | Contents |
|---|---|
| `apps/mobile/` | Flutter app (planned) |
| `apps/web-admin/` | Admin portal (planned) |
| `services/` | Backend API and worker (planned) |
| `packages/contracts/` | Shared API definition (planned) |
| `docs/adr/` | Decision records; start with `ADR-INDEX.md` |
| `docs/knowledge-base/` | Project understanding, open questions and risks |
| `docs/MOBILE_IMPLEMENTATION_SEQUENCE.md` | Mobile build order and gates |
| `roadmap_wbs.md` | Task list |

## Setup

- Flutter 3.24 or later, Java 17, Android SDK (`scripts/setup-android-sdk.ps1` on Windows).
- Copy `.env.example` to `.env` and fill in local values.

## Working rules

Read `AGENTS.md`. Each task has its own branch (`feat/task-X.Y-<slug>`) and a reviewed pull request. Check policy with:

```
python scripts/heisenberg_guard.py validate --workspace .
```

Keep any remote repository **private**: project documents contain personal details.
