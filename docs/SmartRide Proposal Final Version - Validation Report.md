# SmartRide Proposal — Validation Report

**Task:** SMART-RIDE-PROPOSAL-UPDATE  
**Date:** 2026-10-25  
**Original:** `SmartRide (Final Version).docx`  
**Validated deliverable:** `SmartRide Proposal Final Version - Updated.docx`

## Result

The revised DOCX is editable, reopens successfully, and passed content, structure, package, and visual-render comparison. The original file remains unchanged.

- **Original SHA-256:** `7ff7d4a10a2046392d18de490f2373ac697ca664ea4e4b78a91bd261cc080c3c`
- **Updated SHA-256:** `a2d67313b191dc7a353522aa4052f9a8bbef8f20bd2a79539672442d329f2c16`

## Checks performed

| Check | Result |
|---|---|
| DOCX ZIP integrity and reopen with `python-docx` | PASS |
| Exact edit scope | PASS — 29 mapped replacements in 26 approved locations; no non-target text changed |
| Superseded editable terminology | PASS — React Native, Node.js backend alternative, MongoDB, TensorFlow Lite, Random Forest, backend micro-services, Dart/JavaScript, and Roads API hot-path wording removed |
| Accepted replacement terminology | PASS — all mapped Flutter/FastAPI/PostgreSQL/PostGIS/classifier/scheduler/safety/Redis/API wording found |
| OOXML differential comparison | PASS — only approved `w:t` text values and one required `xml:space="preserve"` attribute changed |
| Formatting and structure | PASS — paragraph/run properties, styles, headings, tables, drawings, hyperlinks, relationships, and section properties unchanged |
| Document inventory | PASS — 143 body paragraphs, 3 tables, 2 inline shapes, 1 section, and 94 styles retained |
| Package preservation | PASS — all 28 parts other than `word/document.xml` are byte-identical when uncompressed, including all 7 media files and the footer |
| Page layout settings | PASS — page size, orientation, margins, header/footer distances, and section start type retained |
| Identity and evidence preservation | PASS — cover, student details, certificates, references, appendices, and evidence images were outside the edited locations and remained unchanged |
| Original-file integrity | PASS — source SHA-256 still matches the pre-edit hash |
| PDF geometry | PASS — updated page sizes match the original; zero extracted text spans fall outside page boundaries |
| Visual review | PASS — all 16 updated pages inspected; edited pages also inspected at full resolution |

## Render and pagination comparison

Both documents were rendered to PDF with Microsoft Word. The original has 15 pages; the revision has 16.

The additional page is an intentional text-reflow consequence of the expanded Web Admin & Operations Dispatcher Portal activity. “8. Comparison Picture” moves from original page 10 to updated page 11, and subsequent sections shift by one page. Dynamic footers correctly show `N of 16`. No section, heading, table row, image, or appendix was lost.

The original’s final page 15 is blank except for its footer. The revised final page 16 has the same baseline behavior; it is not an additional content-loss artifact. Visual inspection found no clipping, broken tables, altered heading hierarchy, unexpected blank content pages, or unreadable spacing.

The successful final export used the existing Microsoft Word instance: the revised DOCX was opened read-only, exported, and closed without saving; the user’s other document and Word session were left open. A final differential validation after export confirmed that Word did not modify either DOCX.

## Unresolved conflicts and retained-source limitations

1. **Assignment guarantee conflict in accepted records:** ADR-0005 §2.3 states that every confirmed commuter is guaranteed a driver before 22:30, while AIDR-0001 §2.1 permits allele `-1` for an unassigned commuter. A greedy fallback cannot itself guarantee feasibility when suitable drivers or seats are unavailable. The proposal revision does not repeat or resolve this guarantee; project owners must reconcile the records.
2. **Legacy wording inside an embedded image:** the original Gantt chart remains byte-identical as required. Its rasterized labels still include “Core Matching Logic (Rule-Based)” and “Admin Monitoring Dashboard,” and its admin timeline reflects the old label/schedule rather than the revised table text. Updating it would require replacing or editing an image, contrary to this task’s image-preservation constraint.
3. **ZIP container metadata:** Python’s ZIP writer normalized compression flag bits and host external-file attributes. Timestamps, compression methods, entry order, uncompressed content, and WordprocessingML semantics were verified; these container-level attributes are not Word formatting properties.
4. **Renderer scope:** visual verification used the available Microsoft Word renderer on Windows. Pagination in other Word versions or third-party renderers was not tested.

## Evidence

Machine-readable results and render artifacts are retained under:

- `.heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE/validation.json`
- `.heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE/edit-log.json`
- `.heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE/render-updated/pdf-comparison.json`
- `.heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE/render-original/original.pdf`
- `.heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE/render-updated/updated.pdf`
