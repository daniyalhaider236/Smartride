# Understanding — SMART-RIDE-PROPOSAL-UPDATE

**Task ID:** SMART-RIDE-PROPOSAL-UPDATE  
**Selected skills:** concept-to-code-bridge 2.1.0; narrsistic-pluto 2.1.0; codebase-design 2.1.0; cs-domain-learning 2.1.0; testing-verification 2.1.0  
**Evidence:** `docs/adr/ADR-INDEX.md`; ten ACCEPTED records in `docs/adr/`; `roadmap_wbs.md`; `config/project-profile.json`; `SmartRide (Final Version).docx`; `original-text.txt`; `original-all-ooxml-text.txt`; `original-structure.json`; `render-original/original.pdf`.  
**Files in scope:** `SmartRide Proposal Final Version - Updated.docx`; the two requested reports under `docs/`. GrapeRoot graph evidence: **UNKNOWN / unavailable and not required**.

## 1. Visual architecture and system topology

```mermaid
graph TD
    U[User revision brief] --> A[Accepted ADR ledger]
    U --> O[Original DOCX]
    A --> M[Evidence-backed change matrix]
    O --> M
    M --> E[Localized WordprocessingML text edits]
    E --> C[Updated DOCX copy]
    O --> V[Text, OOXML, and rendered comparison]
    C --> V
    V --> R[Change and validation reports]
```

## 2. Physical analogy and breakdown point

The original DOCX is a bound book whose typography, page geometry, images, and binding must remain intact. The revision changes only approved words on existing lines, like an editor working on a duplicate manuscript while the original stays archived. This analogy breaks down because a DOCX is a ZIP package of XML and binary parts: replacing text nodes can be exact, but Word repagination still depends on fonts and layout software.

## 3. Why and what triad

- **Why:** The proposal names rejected alternatives and outdated algorithms that conflict with ACCEPTED decisions.
- **What:** Controlled documentary alignment, not product architecture design or visual redesign.
- **If skipped:** The proposal would misstate the implementation contract, evaluation metrics, safety behavior, and schedule.

## 4. Six-tier abstraction map

| Tier | Relevant state | Task touches? |
|---|---|---|
| User experience | Original academic structure and visual identity | Content only; no restyling |
| Application | SmartRide requirements and accepted architecture | Yes, statements only |
| Framework | FastAPI, Flutter, React, APScheduler specifications | Yes, names and responsibilities |
| Library/SDK | python-docx inspection; lxml/OOXML editing; Word rendering | Yes |
| Runtime | Python ZIP/XML processing and Word COM layout | Yes, locally |
| OS/hardware | Windows file I/O and installed fonts/Word renderer | Yes, verification only |

## 5. Sequence and decision flow

```mermaid
sequenceDiagram
    participant A as Agent
    participant D as Original DOCX
    participant L as Accepted ledger
    participant W as Microsoft Word
    A->>D: Extract all body, table, text-box, footer text
    A->>L: Verify ACCEPTED status and decisions
    A->>A: Record minimal change matrix
    A->>D: Copy package and patch only w:t values
    A->>W: Render original and revised files
    W-->>A: PDFs and page counts
    A->>A: Compare content, formatting, and pages
```

```mermaid
flowchart TD
    S[Candidate statement] --> Q{Contradicts or omits an accepted decision?}
    Q -- No --> K[Retain verbatim]
    Q -- Yes --> R{Resolved by accepted source?}
    R -- No --> U[Report unresolved; do not invent]
    R -- Yes --> E[Smallest sourced text replacement]
```

## 6. Data-flow trace

1. Read the original without saving it.
2. Parse all WordprocessingML paragraphs, including tables and text boxes.
3. Read status headers and the ratified ledger before using a decision.
4. Match each candidate statement to an accepted source.
5. Patch only the mapped `w:t` text nodes in the duplicate package.
6. Reopen and extract the revised file independently.
7. Compare all package parts and XML formatting structure.
8. Render both with the same Word installation and inspect all pages.

## 7. Cognitive model to workspace anchors

| Concept | Workspace anchor | Guardrail |
|---|---|---|
| Single source of truth | `docs/adr/ADR-INDEX.md` | Only ACCEPTED records govern |
| Immutable baseline | `SmartRide (Final Version).docx` | Read-only source; hash before/after |
| Surgical seam | `word/document.xml::w:t` | No paragraph/run/style reconstruction |
| Test oracle | `change-matrix.md` | Each replacement must match exactly once |

## 8. Runtime mechanics

DOCX is an Open Packaging Convention ZIP container. Text is stored in `w:t` nodes inside runs (`w:r`) and paragraphs (`w:p`). Character formatting resides in run properties and paragraph formatting in paragraph properties, so changing only text-node values retains those properties. Word performs pagination when rendering; line and page movement may therefore occur when replacement lengths differ. Library behavior was checked against the current python-docx documentation on 2026-10-25; direct OOXML patching is preferred over paragraph reconstruction.

## 9. Five approaches

| Approach | Benefit | Rejection/selection reason |
|---|---|---|
| Direct OOXML text-node patch | Maximum preservation | **Selected:** only document text changes |
| python-docx run edits | Convenient object model | Viable, but package rewriting is broader |
| Word COM find/replace | Native Word behavior | May update fields/settings and alter unrelated XML |
| Pandoc conversion | Easy text transformation | Rejected: reconstructs document and loses fidelity |
| New document generation | Simple authoring | Explicitly prohibited |

## 10. Production rationale and failure modes

Single-source-of-truth and defensive-copy principles prevent both technical drift and accidental destruction of the baseline. Failure mode A: replacing whole paragraphs destroys mixed bold/highlight formatting. Failure mode B: trusting extracted text alone misses text-box references or headers/footers. Failure mode C: relying on the older generated DOCX imports superseded Random Forest and unapproved content. The change matrix and package-level diff mitigate these failures.

### Concept grill result

Analogy limits, execution trace, concurrent source modification, partial output failure, linear processing complexity, untrusted-path handling, beginner explanation, current library check, rollback by replacing the new copy, and user alignment through the explicit brief were considered. No product runtime behavior is claimed or changed.

**Human alignment:** The requested baseline, output name, authoritative-source rule, and preservation rule are explicit in the attached brief; no new architecture is proposed.
