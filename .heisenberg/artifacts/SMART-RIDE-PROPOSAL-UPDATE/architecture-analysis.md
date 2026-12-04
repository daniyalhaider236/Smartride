# Architectural and QA/SRE Analysis — SMART-RIDE-PROPOSAL-UPDATE

**Task ID:** SMART-RIDE-PROPOSAL-UPDATE  
**Selected skills:** concept-to-code-bridge 2.1.0; narrsistic-pluto 2.1.0; codebase-design 2.1.0; cs-domain-learning 2.1.0; testing-verification 2.1.0  
**Evidence:** Accepted ADR ledger and records; original DOCX inventory and 15-page Word rendering; `change-matrix.md`.  
**Files in scope:** Updated DOCX and requested reports only. GrapeRoot impact analysis: **UNKNOWN / unavailable and not required**.

## 1. Executive summary

- **Recommendation:** Patch only mapped `w:t` values in a copy of the original DOCX.
- **Change class:** Documentation PATCH; no software API, schema, or runtime change.
- **Risk:** Medium for document fidelity, low for product runtime because no product code is touched.
- **Rollout:** Produce a new root-level deliverable without overwriting either the original or older generated revision.

## 2. Definition of ready

| Check | Status | Evidence |
|---|---|---|
| Falsifiable acceptance criteria | PASS | Every matrix replacement matches once; forbidden superseded terms absent; original unchanged |
| Authoritative decisions | PASS | Ledger and all ten records read; status ACCEPTED |
| Complete original inspection | PASS | 143 body paragraphs, 338 total OOXML paragraphs, 3 tables, 29 package parts, 15 rendered pages |
| Assumptions | PASS | Microsoft Word available; no unresolved assumption needed for selected edits |

## 3. Topology and blast radius

Only `word/document.xml` text values should differ. Styles, numbering, settings, relationships, footer, media, custom XML, section properties, tables, and text-box/reference content must remain byte-identical outside the edited part. No third-party dependency is introduced. Existing scripts and older generated DOCX files are excluded from the output path and authority chain.

## 4. Defect analysis

The defect is documentary drift, not a production incident. Root cause: the proposal predates ratification and retains multiple candidate technologies. Dependent passages repeat those candidates, so isolated replacement would leave contradictions. The matrix therefore covers the abstract, objectives, architecture, operational logic, success criteria, schedule table, and tools list.

## 5. Approaches and trade-offs

| Option | Maintainability | Fidelity | Verification | Decision |
|---|---|---|---|---|
| Direct OOXML patch | Explicit mapping, deterministic | Highest | Package hashes + XML diff | Selected |
| python-docx localized runs | Readable object model | Good, broader package save | Text + style comparison | Fallback only |
| Word automation | Native layout | Possible metadata/field churn | PDF comparison | Rendering only |
| Pandoc reconstruction | Simple conversion | Poor for this baseline | Not acceptable | Rejected |

Current OOXML editing mechanics were checked against python-docx documentation on 2026-10-25. No new package or external service is required.

## 6. QA rigour and rollback

| Risk | Severity | Mitigation |
|---|---|---|
| Wrong source status | High | Read each status header; exclude proposed Genesis claims |
| Replacement hits wrong occurrence | High | Paragraph/table coordinates plus exact old text and one-match assertion |
| Mixed formatting loss | High | Patch text nodes only; compare run/property XML |
| Original overwritten | High | Separate output path and before/after SHA-256 |
| Unexpected page/table flow | Medium | Same-renderer PDF comparison and all-page inspection |
| Unresolved ADR conflict | Medium | Do not reconcile; disclose in validation report |

**Rollback trigger:** Any non-target text difference, non-document package-part difference, formatting-element difference, missing image, or unapproved extra edit invalidates the candidate. Restore by regenerating the copy from the untouched original; estimated recovery under one minute. No ADR stub is needed because no architecture decision changes.

## 7. Accepted-source conflict

ADR-0005 states that every confirmed commuter is guaranteed an assignment, while AIDR-0001 explicitly permits `-1` (unassigned) when no feasible assignment exists. The proposal will not repeat or resolve that guarantee. React remains `18/19` where mentioned indirectly; no exact major is invented.
