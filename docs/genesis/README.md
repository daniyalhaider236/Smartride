# ⚗️ SmartRide — Multi-Domain Genesis Interview Architecture

> **HEISENBERG OS STAGE 0 GENESIS SPECIFICATION**  
> **Project:** SmartRide (Intelligent Recurring Ride Scheduling & Carpooling Platform)  
> **Engineering Team:**  
> - **Daniyal Haider** (fa23-bse-107) — Group Leader & Backend Architect  
> - **Umer Khalid** (fa23-bse-188) — Lead Developer & AI Specialist  
> **Mode:** Team Mode (`workflow.json` $\to$ `mode: "team"`, `require_pull_request: true`)

---

> **⟳ ARCHITECT REVIEW — ROUND 2 APPLIED (2026-09-28) — PENDING APPROVAL:** All six domain drafts were reviewed against the `SmartRide (Final Version).docx` proposal. The consolidated answer set, recommended stack, proposal reconciliation, **Round 1 deltas D1–D9**, and **Round 2 deltas D10–D23 with mandatory amendments A1–A3** are in **[`00-architect-recommendations.md`](./00-architect-recommendations.md)** (§6). Changed questions in `01`–`06` are tagged inline **`⟳ Architect revision:`** (R1) or **`⟳ R2:`** (R2). Review doc `00` first, then approve/amend the deltas. Round 2 highlights: GA moved to 22:15 after the confirmation lock (fixes a real timing contradiction), safety events persist-before-fanout, OEM battery-exemption screen, APScheduler replaces Celery (ADR-0005), lazy/batched Roads snapping, and a full test+CI strategy.

---

## 1. Purpose & Heisenberg Governance

Standard AI projects rush into writing boilerplate before the architecture, edge cases, and user expectations are defined. Under **Heisenberg OS Rule 02 (WBS Lifecycle)** and **Rule 03 (ADR Governance)**, all technical pillars must be locked before product code is touched.

This directory establishes a **120-Question Comprehensive Genesis Interview** partitioned across 6 critical domains:

| # | Genesis Document | Questions | Primary Domain Owner | Downstream Heisenberg Records |
|---|---|---|---|---|
| **00** | [`00-architect-recommendations.md`](./00-architect-recommendations.md) | — (synthesis) | Architect pass | Consolidated stack + deltas D1–D9 |
| **01** | [`01-frontend-web-genesis.md`](./01-frontend-web-genesis.md) | 20 | Daniyal & Umer | `ADR-0004` (Web Framework), `FDR-0001` |
| **02** | [`02-mobile-app-genesis.md`](./02-mobile-app-genesis.md) | 20 | Umer Khalid | `ADR-0002` (Mobile App Architecture & State) |
| **03** | [`03-user-perspective-genesis.md`](./03-user-perspective-genesis.md) | 20 | Daniyal Haider | User Stories, PACT Specifications, Acceptance Criteria |
| **04** | [`04-ai-ml-integration-genesis.md`](./04-ai-ml-integration-genesis.md) | 20 | Umer Khalid | `AIDR-0001` (DEAP GA), `AIDR-0002` (Hybrid Scoring & Risk) |
| **05** | [`05-system-backend-design-genesis.md`](./05-system-backend-design-genesis.md) | 20 | Daniyal Haider | `ADR-0001` (Tech Stack), `DDR-0001` (PostGIS Schema) |
| **06** | [`06-ui-ux-hci-genesis.md`](./06-ui-ux-hci-genesis.md) | 20 | Daniyal & Umer | `FDR-0002` (Design Tokens & Picasso Archetype) |

---

## 2. Git Teamwork Policy (Rule 05 Alignment)

Because the project is driven by two developers, the system is permanently locked to **`mode: "team"`**:
1. **Zero Direct Commits to `main`:** All work happens on task-isolated branches: `feat/task-X.Y-<slug>`.
2. **Selective Staging:** Never use `git add .`. Only stage declared task files.
3. **Conventional Commits:** `<type>(<scope>): [Task-X.Y] <imperative summary>`.
4. **Worktree / Branch Separation:** When Daniyal works on Backend/Data (`Epic 2` & `Epic 3`) and Umer works on Mobile/AI (`Epic 4` & AI Models), isolated branches or Git worktrees prevent merge collisions.
5. **Human PR Acceptance Gate:** Pull requests require code review and approval before merging into `main`.

---

## 3. Decision Record Pipeline

Once the team answers each questionnaire:
1. Architectural decisions will be synthesized into formal records in `docs/adr/`.
2. The master index `docs/adr/ADR-INDEX.md` will track status (`PROPOSED` $\to$ `ACCEPTED`).
3. Heisenberg OS will scaffold the master Work Breakdown Structure (`roadmap_wbs.md`).
