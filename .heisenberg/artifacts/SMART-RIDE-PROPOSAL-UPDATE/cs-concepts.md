# CS First Principles — SMART-RIDE-PROPOSAL-UPDATE

**Task ID:** SMART-RIDE-PROPOSAL-UPDATE  
**Selected skills:** concept-to-code-bridge 2.1.0; narrsistic-pluto 2.1.0; codebase-design 2.1.0; cs-domain-learning 2.1.0; testing-verification 2.1.0  
**Evidence:** Original DOCX ZIP/XML inventory, accepted ADRs, local tool availability checks.  
**Files in scope:** Updated DOCX and requested reports. GrapeRoot evidence: **UNKNOWN / unavailable and not required**.

## 1. Executive synthesis

The core computer-science problem is controlled state transformation. The original and revised DOCX files are separate states; a deterministic mapping defines the allowed transition. A diff acts as a test oracle: any state difference outside that mapping is a defect.

A DOCX is not a flat text file. It is a ZIP archive containing an XML tree, relationships, style definitions, and binary media. Preserving semantics therefore requires both text-level and tree/package-level reasoning.

## 2. Domain topology

```mermaid
graph TD
    Z[ZIP container] --> X[XML tree]
    X --> P[Paragraph nodes]
    P --> R[Run nodes and formatting properties]
    R --> T[Text nodes]
    Z --> B[Binary media]
    Z --> L[Relationships and settings]
    T --> D[Allowed text diff]
    X --> S[Structure invariant]
    B --> H[Byte-hash invariant]
```

## 3. Domain deep dives

### Data structures and tree editing

- **Beginner:** A paragraph is like a sentence split across styled fragments; replacing the whole sentence can erase the fragments' styling.
- **Staff view:** WordprocessingML is an ordered tree. The edit maps a character interval over concatenated descendant `w:t` values back to node-local intervals. Prefix and suffix text remain in their original nodes; replacement text inherits the first affected run.
- **Invariant:** Node counts and all non-text XML content remain unchanged.

### Hashing and differential verification

- **Beginner:** A hash is a fingerprint used to detect change.
- **Staff view:** SHA-256 over each uncompressed package part isolates intentional differences from ZIP recompression and timestamps. A second diff over canonicalized XML distinguishes text changes from property changes.
- **Invariant:** All parts except `word/document.xml` are byte-identical; only approved text values differ within it.

### Rendering and layout

- **Beginner:** Changing word length can move lines and pages even when fonts stay the same.
- **Staff view:** Word performs font shaping, line breaking, table layout, floating-object placement, and pagination. XML equality cannot prove visual equality, so same-version Word PDF rendering supplies a separate oracle.

## 4. Cross-domain intersections

| Intersection | Failure controlled |
|---|---|
| Tree editing + formatting | Prevent run/property destruction |
| Hashing + ZIP semantics | Avoid mistaking recompression for content change |
| Text length + pagination | Detect unavoidable local layout effects |
| Requirements traceability + diff | Detect unsupported additions |

## 5. Concept evolution

| Level | Mental model |
|---|---|
| Beginner | Edit a copy and compare it |
| Intermediate | Edit runs without replacing styles |
| Advanced | Patch XML text intervals and verify package hashes |
| Staff | Combine structural, semantic, and renderer-specific oracles; disclose what each cannot prove |

## 6. Vocabulary

- **DOCX:** ZIP-based Office Open XML document package.
- **OOXML:** XML representation of document content and properties.
- **Run (`w:r`):** Contiguous text region with character properties.
- **Text node (`w:t`):** XML node containing actual characters.
- **Canonical diff:** Comparison that ignores irrelevant serialization differences but exposes meaningful ones.
- **SHA-256:** Cryptographic digest used here as a change detector, not for password storage.

## 7. Catastrophic scenarios

1. **Whole-paragraph overwrite:** mixed bold/highlight formatting is lost; prevented by text-node-only edits.
2. **Silent global replacement:** a technology name in an unrelated context changes; prevented by paragraph/table coordinates and exact-match counts.
3. **Original corruption:** baseline evidence is destroyed; prevented by separate output and source hashes.
4. **False formatting claim:** XML looks valid but layout breaks; mitigated by Word PDF rendering and page inspection.
5. **Partial failed write:** truncated deliverable; mitigated by writing a temporary candidate, reopening it, and replacing only the new output after validation.

## 8. Complexity and resource budget

For `T` total text characters and `R = 27` replacements, naive interval searches are `O(R × T)` time and `O(T)` memory; this small document makes that negligible. Package comparison is `O(B)` in uncompressed bytes `B`, with `O(P)` hashes for `P = 29` parts. No asymptotic product-performance claim is made.

## 9. Hardware and operating-system considerations

Local disk I/O and RAM dominate processing. Word rendering additionally depends on installed fonts and Windows layout behavior. PDF comparison does not establish identical rendering on another Word version or operating system; that limitation must be reported.

## 10. Concept grill self-audit

- Dual-audience explanations: complete.
- Acronyms and mechanical analogies: defined.
- Real workspace anchors: original package parts and document nodes; no invented code symbols.
- Five-tier trace: covered through user, XML library, Python runtime, Windows file I/O/Word, and hardware dependencies.
- Complexity, cross-domain interactions, maturity timeline, and five failure scenarios: complete.
- No unsolicited product test/build command: respected; user-requested document validation is performed.

## 11. Authoritative references

Primary evidence is local: ECMA WordprocessingML structures as present in the original package, current python-docx documentation checked 2026-10-25, and the ACCEPTED SmartRide decision records. No external claim is used to override project decisions.

## 12. Handover

The implementation must be a deterministic, reversible transformation of a copy. Completion requires semantic, formatting, package, and visual evidence rather than a successful save call alone.
