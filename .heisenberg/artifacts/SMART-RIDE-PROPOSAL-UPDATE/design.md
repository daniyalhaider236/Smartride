# Surgical Design — SMART-RIDE-PROPOSAL-UPDATE

**Task ID:** SMART-RIDE-PROPOSAL-UPDATE  
**Selected skills:** concept-to-code-bridge 2.1.0; narrsistic-pluto 2.1.0; codebase-design 2.1.0; cs-domain-learning 2.1.0; testing-verification 2.1.0  
**Evidence:** `change-matrix.md`; original structure inventory; accepted ADRs.  
**Files in scope:** Updated DOCX and two requested reports. GrapeRoot evidence: **UNKNOWN / unavailable and not required**.

## 1. Current-state topology

```mermaid
graph TD
    O[Original DOCX read-only] --> Z[29 ZIP parts]
    Z --> D[word/document.xml]
    Z --> S[Styles, settings, relationships]
    Z --> M[Seven media files]
    Z --> F[Footer and other parts]
```

The baseline is preserved. References in text boxes, the footer, cover details, images, tables, section settings, and 94 styles are in the preservation oracle.

## 2. Target topology

```mermaid
graph TD
    O[Original DOCX] --> C[New updated DOCX]
    M[27 approved text replacements] --> C
    C --> V[Reopen and compare]
    O --> V
    V --> R[Change report + validation report]
```

No paragraphs, runs, tables, images, headings, sections, or styles are added, deleted, or redefined.

## 3. File-by-file blueprint

- **[UNCHANGED]** `SmartRide (Final Version).docx`: source opened read-only; SHA-256 compared after work.
- **[NEW]** `SmartRide Proposal Final Version - Updated.docx`: duplicate package; patch only exact `w:t` mappings in `word/document.xml` listed in `change-matrix.md`.
- **[NEW]** `docs/SmartRide Proposal Final Version - Change Report.md`: group material edits by proposal section with authoritative sources.
- **[NEW]** `docs/SmartRide Proposal Final Version - Validation Report.md`: record executed checks, evidence, unresolved conflict, and limitations.
- **[NEW task artifacts]** `.heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE/`: audit, matrix, receipts, logs, and render evidence.

## 4. Blast radius

Within `word/document.xml`, only the text values of mapped nodes may change. Every other ZIP part must have identical uncompressed SHA-256. Within the edited XML, tags, attributes, run properties, paragraph properties, table properties, drawings, section properties, and node counts must remain identical.

## 5. Regression risk matrix

| Risk | Severity | Mitigation |
|---|---|---|
| Superseded term remains | High | Full OOXML text search after editing |
| Unapproved content inserted | High | Matrix-to-diff reconciliation |
| Character formatting altered | High | XML structure/property comparison |
| Table dimensions or dates changed accidentally | High | Coordinate-specific edits and table comparison |
| Pagination shift from longer wording | Medium | Minimize wording; render and inspect all pages |
| Original file modification | High | Source hash verification |

## 6. Contract stability

No software contract changes. Document structure contract: 143 direct body paragraphs, 3 tables, 1 section, 2 inline shapes, 7 media parts, and 29 package parts remain unchanged. SemVer analogy: PATCH.

## 7. Operational impact

Processing is linear in XML text size, with memory bounded by this approximately 1.5 MB document package. No server, credentials, network API, database, or product runtime is used. Word is invoked locally only for PDF export.

## 8. Security and privacy

No student names, registration numbers, email addresses, phone numbers, signatures, or certificate images are edited. No document content is uploaded to third-party conversion services. Local paths are fixed; no untrusted path or shell interpolation is used.

## 9. Quality invariants

- Exact old-text match exactly once at each specified location.
- Preserve prefix/suffix nodes and existing run properties.
- No global replacement or whole-paragraph assignment.
- No proposed-only D4/D19 additions, Random Forest, exact React major, or unsupported performance claims.
- Keep original filename and older `docs/` generated revision untouched.

## 10. Rollback runbook

The output is disposable and the original remains authoritative. If validation fails, regenerate `SmartRide Proposal Final Version - Updated.docx` from the original and reapply only the approved matrix. No Git or destructive restore command is needed. Time to restore: under one minute, excluding rendering.

### Architectural verification stamp

- **Design reviewer:** Heisenberg document-revision workflow
- **GrapeRoot:** Unavailable/not required; repository and OOXML evidence used
- **Blast radius:** One DOCX text part plus reports
- **Rollback:** Regenerate from preserved original
- **Next stage:** Controlled implementation
