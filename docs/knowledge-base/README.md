# SmartRide Knowledge Base

Prepared 2026-12-03 from the repository documents. It is a **derived** summary. It does not replace or amend any source, and where it disagrees with a ratified record, the record wins.

## Documents

| File | Contents |
|---|---|
| [PROJECT_UNDERSTANDING_REPORT.md](PROJECT_UNDERSTANDING_REPORT.md) | Report and development-readiness assessment |
| [PROJECT_OVERVIEW.md](PROJECT_OVERVIEW.md) | Product, users, scope, success criteria |
| [SYSTEM_ARCHITECTURE.md](SYSTEM_ARCHITECTURE.md) | Components and communication |
| [FUNCTIONAL_REQUIREMENTS.md](FUNCTIONAL_REQUIREMENTS.md) | FR01–FR14, NFRs, traceability |
| [BUSINESS_RULES.md](BUSINESS_RULES.md) | Rules, thresholds, timelines, workflows |
| [MOBILE_APP_SPECIFICATION.md](MOBILE_APP_SPECIFICATION.md) | Screens, navigation, states, design conflicts |
| [DATA_AND_API_SPECIFICATION.md](DATA_AND_API_SPECIFICATION.md) | Entities and API contracts |
| [AI_AND_OPTIMIZATION.md](AI_AND_OPTIMIZATION.md) | GA, scoring, no-show, ETA, anomaly engine |
| [SECURITY_AND_SAFETY.md](SECURITY_AND_SAFETY.md) | Auth, privacy, SOS, failure handling |
| [ARCHITECTURAL_DECISIONS.md](ARCHITECTURAL_DECISIONS.md) | Decision records and their standing |
| [OPEN_QUESTIONS_AND_RISKS.md](OPEN_QUESTIONS_AND_RISKS.md) | Findings with IDs (B, C, G, T, S, R) |

## Evidence tags

| Tag | Meaning |
|---|---|
| **[A]** | Approved: a record marked ACCEPTED in `docs/adr/` |
| **[P]** | Profile: `config/project-profile.json` |
| **[G]** | Genesis: consolidated specification or domain drafts; not itself a ratified record |
| **[D]** | Derived deliverable or proposal: documented, not ratified |
| **[I]** | Interpretation by this audit |
| **[OPEN]** | Unresolved or undocumented |

Precedence on conflict: **[A]** > **[P]** > consolidated Genesis > Genesis drafts > updated proposal > original proposal (CLAUDE.md; RECON). The final documentation is a restatement and sits below the sources it cites.

## Source codes

| Code | Path |
|---|---|
| ADR-000n, DDR-0001, AIDR-000n, FDR-000n, ADR-INDEX | `docs/adr/` |
| PROFILE | `config/project-profile.json` |
| Genesis Qx.y | `docs/SMARTRIDE_MASTER_GENESIS_SPECIFICATION.md` |
| domain 00–06, Dn, An | `docs/genesis/` (deltas D1–D23, amendments A1–A3) |
| PROP | `SmartRide Proposal Final Version - Updated.docx` (repository root) |
| FINAL | `deliverables/SmartRide_Final_Documentation.docx` |
| RECON | `deliverables/Reconciliation_Notes.md` |
| FYP1 | `docs/SmartRide_FYP1_Updated_Architecture_and_Specifications.docx` |
| ROADMAP | `roadmap_wbs.md` |
| STITCH | `stitch_smartride_mobile_app_ui_design/` |
| VALIDATION | `docs/SmartRide Proposal Final Version - Validation Report.md` |

## Source register (what was actually inspected)

| Source | Coverage |
|---|---|
| All 10 decision records and ADR-INDEX | Read in full |
| Master Genesis Specification; genesis README and domains 00–06 | Read in full |
| PROFILE, `config/workflow.json`, ROADMAP, CLAUDE.md, AGENTS.md, `.heisenberg/policy.json`, UI workflow, task templates and schemas | Read in full |
| RECON; proposal change report and validation report | Read in full |
| FINAL (Word text) | Read in full except repetitive table boilerplate; test cases read with boilerplate filtered |
| Diagrams (`.mmd`) | Architecture, class, ERD, Gantt and sequences UC02, UC06, UC09, UC10, UC12 read; other activity and sequence diagrams not opened. Rendered PNGs not reviewed |
| PROP (root) and its `docs/` variant | Root read in full; variant compared by text diff |
| FYP1 | Read in full |
| Original proposal | **The `.docx` is not present in the folder.** Inspected only through the extracted text (partially) and one rendered page in `.heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE/` |
| STITCH | Visible text of all 35 `code.html` files; `smartride_light_mobile/DESIGN.md`; rendered previews for 16. **18 `screen.png` files are the same solid black placeholder and `smartride_available_drivers_1` is also black;** `smartride_commute_booking_flow` has no preview. HTML was not opened in a browser |
| Prior task artifacts (`.heisenberg/artifacts/`) | Headings and selected sections; historical analysis written before ratification, not authority |
| `core/rules`, `core/workflows`, `skills/`, `UItasteskills/` | Governance and skill guidance, not product sources; only relevant parts opened |
| `.dual-graph/`, `.zwork/`, `deliverables/_work/ref_mql5.txt` | Tool caches, an unrelated screenshot and task prompt, and a report for a different project (formatting reference). No SmartRide requirements |
| Images embedded in Word files, Turnitin appendices, `scripts/*.py` generators | Not reviewed |
| Remote repository named in PROFILE; Figma or other external material | Not accessed |

## Maintenance

Update these files when a decision is ratified, and cite the new record. Resolve an item in OPEN_QUESTIONS_AND_RISKS.md by recording the decision there and in the affected document.
