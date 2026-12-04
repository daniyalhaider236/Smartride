# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

@AGENTS.md

## Repository state

SmartRide is a two-person final year project (recurring-commute scheduling and carpooling) in its planning and documentation stage. **No product source, build, linter or test suite exists yet.** `services/`, `apps/`, `packages/` and `design-system/`, referenced throughout the docs and `config/project-profile.json`, are planned paths. `roadmap_wbs.md` defines the leaf tasks that will create them, starting with Task-1.1 (which includes `git init`; this is not yet a git repository).

What exists is the decision records, the Heisenberg OS governance layer, and Python scripts that produce `.docx` deliverables.

## Commands

Policy validator (run at bootstrap and before claiming completion):

```
python scripts/heisenberg_guard.py validate --workspace .
python scripts/heisenberg_guard.py validate --workspace . --require-task
```

Final documentation pipeline. The Python dependencies are `python-docx`, plus `pywin32` and Microsoft Word for the export step; there is no requirements file.

```
cd deliverables/diagrams
python _generate_mmd.py                          # rewrites all .mmd sources
python _render_mmd.py                            # renders all PNGs via the external mermaid.ink service
python _render_mmd.py fig_3_4_1_architecture     # renders only the named diagram(s)

cd ../_work                                      # qa.py and _export_pdf.py use relative paths
python build.py                                  # overwrites ../SmartRide_Final_Documentation.docx
python _export_pdf.py                            # updates TOC/figure/table lists in Word, saves, exports PDF
python qa.py                                     # exits 1 on errors
```

- Edit diagrams in `_generate_mmd.py` and document text in `ch1_2.py`, `ch3.py`, `ch4_6.py`. Edits made directly to `.mmd` files or the output `.docx` are lost on regeneration.
- `qa.py` checks heading and caption numbering, FR/UC/TC traceability across FR01–FR14, and status discipline: nothing may be marked "Implemented", test results stay "Pending", and unsourced items are marked `[TBD - source needed]`.
- A `~$...docx` lock file in `deliverables/` means the document may be open in Word; check before rebuilding.

`scripts/update_proposal*.py` and `scripts/generate_fyp1_doc.py` are one-off generators with hardcoded paths that overwrite files in `docs/`. Do not rerun them casually. Two different files are named `SmartRide Proposal Final Version - Updated.docx` (root and `docs/`); the root one is what the `SMART-RIDE-PROPOSAL-UPDATE` receipt verified. `SmartRide (Final Version).docx` is the original proposal and stays unmodified.

Once product code exists, the configured test runner is `pytest` and migrations are `alembic upgrade head`. `config/workflow.json` and `config/project-profile.json` specify that tests are run only when the user asks.

## Sources of truth

Where documents conflict, precedence is:

1. Ratified records in `docs/adr/` (index: `ADR-INDEX.md`)
2. `config/project-profile.json`
3. `docs/SMARTRIDE_MASTER_GENESIS_SPECIFICATION.md`
4. `docs/genesis/` drafts
5. The updated proposal, then the original

`deliverables/Reconciliation_Notes.md` lists the known conflicts and how each was resolved; read it before quoting a number or technology from the proposal or genesis documents. One conflict between ADR-0005 (no rider left unassigned) and AIDR-0001 (the chromosome has an "unassigned" allele) is recorded as unresolved in the proposal-update receipt.

## Planned system architecture

- **Backend:** contract-first modular monolith (Python 3.12, FastAPI). `services/backend/app/domain/` takes no vendor SDK dependencies; geocoding, storage, notifications and SMS sit behind adapter interfaces. Shared OpenAPI and envelope contracts live in `packages/contracts`, with standard success and error envelopes defined in the project profile.
- **Worker:** separate container running APScheduler. Nightly in PKT: 20:00 advisory matching, 22:00 skip lock (silence means confirmed), 22:15 binding DEAP genetic algorithm in a spawn-context process pool, with a greedy matcher fallback on crash or after 120 s.
- **Data:** PostgreSQL 16 + PostGIS is the system of record and does the matching geometry. Redis holds only ephemeral GPS cursors and rate limits. Safety events are persisted to PostgreSQL before any fanout. Seat allocation uses `SELECT ... FOR UPDATE`. Never buffer EPSG:4326 geometry by a metre value; cast to geography or project first.
- **Safety and ML:** route anomalies are deterministic 300 m corridor math, not an on-device model. Google Roads snapping is lazy and post-trip, never on the real-time path. Driver scoring blends a heuristic with a calibrated classifier.
- **Clients:** one Flutter app (Riverpod, Android-first) for rider and driver; a Vite + React web admin using MapLibre.

## Governance mechanics

`AGENTS.md` (imported above) is the contract. Points that need several files to see:

- `core/rules/` and `core/workflows/` describe a stricter graph-enabled mode and mention tools that are not in this repo (`Heisenberg/bin/doctor.py`, `state/issues.md`). `AGENTS.md` and `.heisenberg/policy.json` take precedence. GrapeRoot can be started with `scripts/start-graperoot.ps1` and is required only if a task manifest sets `requires_graperoot: true`.
- `required_skill_sets` in `.heisenberg/skills.json` determines which skills a manifest must select for its `task_type`. `.heisenberg/templates/task-manifest.json` omits `cs-domain-learning` and `cs-concepts.md`; add both when copying it, or validation fails.
- The validator checks every manifest in `.heisenberg/tasks/`, including finished ones. A `complete` task also needs `.heisenberg/receipts/<task-id>.json`.
- The write-gate hooks are wired only for other hosts (`.agents/hooks.json`; the guard accepts `antigravity` or `cursor`). Nothing blocks edits in Claude Code, so apply the gates yourself. `.agents/scripts/heisenberg_guard.py` is a copy of `scripts/heisenberg_guard.py`; keep them identical.
- The project is in team mode: once git exists, work on `feat/task-X.Y-<slug>` branches, stage only the task's files, commit as `<type>(<scope>): [Task-X.Y] <summary>`, and merge through a reviewed PR. The former 5-file / 300-line cap per roadmap leaf task was waived by the project owner on 2026-12-04 (see the note in `roadmap_wbs.md`); this overrides older wording in `core/` and `skills/`.
