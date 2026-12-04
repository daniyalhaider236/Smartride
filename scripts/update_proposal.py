"""
SmartRide Proposal Surgical Update Script
=========================================
Applies the 10 ratified architectural decisions from the ADR/Genesis documents
to the original proposal DOCX, preserving all formatting, styles, and structure.

Source:  D:\UBERMENSCH\SmartRide (Final Version).docx
Output:  D:\UBERMENSCH\docs\SmartRide Proposal Final Version - Updated.docx
"""

import re
import copy
from pathlib import Path
import docx
from docx import Document
from docx.oxml.ns import qn

# ─────────────────────────────────────────────────────────────────────────────
# Helpers
# ─────────────────────────────────────────────────────────────────────────────

def paragraph_full_text(para):
    return "".join(run.text for run in para.runs)


def replace_in_paragraph(para, old_text, new_text, *, case_sensitive=True):
    """
    Replace *old_text* with *new_text* inside *para*, preserving run-level
    formatting.  Returns True if at least one replacement was made.

    Strategy
    --------
    1. Rebuild the full paragraph string from runs.
    2. If *old_text* is not in that string → return False immediately.
    3. Flatten all text into the *first* run that touches the match, clear the
       remaining runs that were consumed.  This preserves the font/bold/italic
       of the first matching run while safely consuming multi-run spans.
    """
    if not para.runs:
        return False

    full = "".join(r.text for r in para.runs)

    compare_full = full if case_sensitive else full.lower()
    compare_old  = old_text if case_sensitive else old_text.lower()

    if compare_old not in compare_full:
        return False

    # Build cumulative offsets for each run
    offsets = []
    pos = 0
    for run in para.runs:
        offsets.append(pos)
        pos += len(run.text)

    changed = False
    while True:
        compare_full = "".join(r.text for r in para.runs)
        if not case_sensitive:
            idx = compare_full.lower().find(old_text.lower())
        else:
            idx = compare_full.find(old_text)
        if idx == -1:
            break

        end_idx = idx + len(old_text)
        new_full = compare_full[:idx] + new_text + compare_full[end_idx:]

        # Rebuild offsets
        offsets = []
        pos2 = 0
        for run in para.runs:
            offsets.append(pos2)
            pos2 += len(run.text)

        # Distribute new_full back into runs proportionally by original lengths
        # Simple approach: write entire new string into run[0], blank out rest
        run_lengths = [len(r.text) for r in para.runs]
        # find first run touching idx
        first_run_idx = 0
        for ri, off in enumerate(offsets):
            if off <= idx < off + run_lengths[ri]:
                first_run_idx = ri
                break
        # find last run touching end_idx-1
        last_run_idx = first_run_idx
        for ri, off in enumerate(offsets):
            if off < end_idx:
                last_run_idx = ri

        # Rebuild: keep text before idx in runs before first_run_idx,
        # put replacement + tail into first_run_idx, clear runs in between.
        prefix = compare_full[:idx]
        suffix = compare_full[end_idx:]

        # Re-distribute prefix into the runs before first_run_idx
        p_pos = 0
        for ri in range(first_run_idx):
            chunk_len = run_lengths[ri]
            para.runs[ri].text = prefix[p_pos:p_pos + chunk_len]
            p_pos += chunk_len
        # First affected run gets the replacement text
        # Determine how many characters of prefix this run originally had
        chars_before_in_first = idx - offsets[first_run_idx]
        prefix_in_first = compare_full[offsets[first_run_idx]:idx]
        # Clear all runs from first to last
        para.runs[first_run_idx].text = prefix_in_first + new_text + suffix
        for ri in range(first_run_idx + 1, last_run_idx + 1):
            para.runs[ri].text = ""

        changed = True
        # Loop again in case there are multiple occurrences
        # (unlikely given surgical nature but safe)
        continue

    return changed


def replace_in_cell(cell, old_text, new_text, *, case_sensitive=True):
    """Apply replace_in_paragraph across all paragraphs inside a table cell."""
    changed = False
    for para in cell.paragraphs:
        if replace_in_paragraph(para, old_text, new_text,
                                case_sensitive=case_sensitive):
            changed = True
    return changed


def replace_everywhere(doc, old_text, new_text, *, case_sensitive=True):
    """Replace *old_text* with *new_text* in every paragraph and table cell."""
    hits = []

    for para in doc.paragraphs:
        full = paragraph_full_text(para)
        cmp_full = full if case_sensitive else full.lower()
        cmp_old  = old_text if case_sensitive else old_text.lower()
        if cmp_old in cmp_full:
            if replace_in_paragraph(para, old_text, new_text,
                                    case_sensitive=case_sensitive):
                hits.append(("para", para.text[:80]))

    for table in doc.tables:
        for row in table.rows:
            for cell in row.cells:
                for para in cell.paragraphs:
                    full = paragraph_full_text(para)
                    cmp_full = full if case_sensitive else full.lower()
                    cmp_old  = old_text if case_sensitive else old_text.lower()
                    if cmp_old in cmp_full:
                        if replace_in_paragraph(para, old_text, new_text,
                                                case_sensitive=case_sensitive):
                            hits.append(("cell", para.text[:80]))

    return hits


# ─────────────────────────────────────────────────────────────────────────────
# Main
# ─────────────────────────────────────────────────────────────────────────────

SRC  = Path(r"D:\UBERMENSCH\SmartRide (Final Version).docx")
DEST = Path(r"D:\UBERMENSCH\docs\SmartRide Proposal Final Version - Updated.docx")

print(f"Loading: {SRC}")
doc = Document(str(SRC))

change_log = []   # [(change_id, location, old_snippet, new_snippet, source)]

# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 1 — Database: "Firebase or MongoDB" → PostgreSQL 16 + PostGIS 3.4
# Sources: ADR-0002, ADR-0001
# ─────────────────────────────────────────────────────────────────────────────
# Para [65]: "Cloud Database: A real time database (e.g. Firebase or MongoDB)..."
old1a = "A real time database (e.g. Firebase or MongoDB) that will store rider profiles, driver availability schedules and preferred areas of operation."
new1a = "PostgreSQL 16 with the PostGIS 3.4 spatial extension: stores rider profiles, driver availability schedules, recurring route geometries, and preferred areas of operation with full ACID guarantees and GiST R-tree spatial indexing."
hits = replace_everywhere(doc, old1a, new1a)
if hits:
    change_log.append(("C1a", str(hits), old1a[:80], new1a[:80], "ADR-0002"))

# Para [117]: "Firebase / MongoDB: A real-time database to store..."
old1b = "Firebase / MongoDB: A real-time database to store riders, drivers, recurring schedules, and driver availability keeping them in sync."
new1b = "PostgreSQL 16 + PostGIS 3.4: The primary relational and geospatial database storing riders, drivers, recurring schedules, spatial route polylines, and driver availability with full ACID transactional guarantees and sub-10ms spatial queries via GiST R-tree indexes. Redis 7.x is used exclusively as an ephemeral in-memory cache for live GPS cursors (GEOADD with 30-second TTL) and API rate limiting."
hits = replace_everywhere(doc, old1b, new1b)
if hits:
    change_log.append(("C1b", str(hits), old1b[:80], new1b[:80], "ADR-0002"))

# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 2 — Backend: "Python or Node.js" → Python 3.12 + FastAPI
# Source: ADR-0001
# ─────────────────────────────────────────────────────────────────────────────
old2a = "Backend Server: A Python or Node.js server to perform business operations, fare negotiation, and auto-assignment of drivers."
new2a = "Backend Server: Python 3.12 + FastAPI (Modular Monolith) running on Uvicorn with uvloop, responsible for all business operations, fare negotiation, auto-assignment of drivers, and real-time WebSocket telemetry. Direct in-process access to DEAP, Shapely, and Scikit-Learn eliminates polyglot cross-service overhead."
hits = replace_everywhere(doc, old2a, new2a)
if hits:
    change_log.append(("C2a", str(hits), old2a[:80], new2a[:80], "ADR-0001"))

old2b = "Node.js / Python: To develop the backend server responsible for processing the AI matching logic and fare negotiation."
new2b = "Python 3.12 + FastAPI: The backend server framework running on Uvicorn/uvloop, responsible for all REST endpoints, WebSocket channels, AI matching logic, and fare negotiation. Python is non-negotiable as the single language bridging the API and the scientific AI stack (DEAP, Scikit-Learn, Shapely, NumPy)."
hits = replace_everywhere(doc, old2b, new2b)
if hits:
    change_log.append(("C2b", str(hits), old2b[:80], new2b[:80], "ADR-0001"))

# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 3 — Mobile: "Flutter or React Native" → Flutter 3.24+ with Riverpod 2.x
# Source: ADR-0003
# ─────────────────────────────────────────────────────────────────────────────
old3a = "Mobile Front-End: built on cross-platform frameworks (e.g., Flutter or React Native) to work with both Android and iOS users."
new3a = "Mobile Front-End: Flutter 3.24+ (Dart 3.5+) with Riverpod 2.x Clean Architecture, targeting Android as the primary platform (Android Foreground Service for reliable background GPS telemetry) with iOS as best-effort. A single unified codebase supports both Rider and Driver role-switching modes."
hits = replace_everywhere(doc, old3a, new3a)
if hits:
    change_log.append(("C3a", str(hits), old3a[:80], new3a[:80], "ADR-0003"))

old3b = "Flutter / React Native: For building a cross-platform mobile application that ensures a consistent user experience on both Android and iOS."
new3b = "Flutter 3.24+ (Dart 3.5+): Single-codebase cross-platform mobile framework with Riverpod 2.x state management and Clean Architecture (presentation / domain / data layers). Android Foreground Service with OEM battery-optimization exemption screen ensures reliable GPS telemetry on Xiaomi/OPPO/Infinix/Tecno devices dominant in the Lahore beta fleet."
hits = replace_everywhere(doc, old3b, new3b)
if hits:
    change_log.append(("C3b", str(hits), old3b[:80], new3b[:80], "ADR-0003"))

# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 4 — Background worker: Celery+RabbitMQ → APScheduler in dedicated container
# Source: ADR-0005, D17, A3
# ─────────────────────────────────────────────────────────────────────────────
# The original proposal doesn't explicitly mention Celery by name in paragraphs
# but check all potential references:
hits = replace_everywhere(doc, "Celery", "APScheduler 3.x (in a dedicated worker container)", case_sensitive=True)
if hits:
    change_log.append(("C4a", str(hits), "Celery", "APScheduler 3.x (in a dedicated worker container)", "ADR-0005"))

hits = replace_everywhere(doc, "RabbitMQ", "APScheduler ProcessPoolExecutor", case_sensitive=True)
if hits:
    change_log.append(("C4b", str(hits), "RabbitMQ", "APScheduler ProcessPoolExecutor", "ADR-0005"))

# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 5 — Anomaly detection: TFLite → Deterministic 300m Shapely/PostGIS corridor
# Source: AIDR-0003, D3
# ─────────────────────────────────────────────────────────────────────────────
old5 = "Machine Learning: TensorFlow Lite for Anomaly models; Scikit-Learn for ETA, Hybrid Scoring, and Cancellation Risk models; DEAP (Distributed Evolutionary Algorithms in Python) for the Genetic Algorithm optimization."
new5 = "Machine Learning & Geospatial Analysis: Deterministic 300-meter Shapely/PostGIS corridor buffering (metric EPSG:3857 projection) for real-time route anomaly detection — no TensorFlow Lite dependency. Scikit-Learn (Calibrated Logistic Regression production model + Random Forest challenger) for ETA prediction, Hybrid Driver Scoring, and Cancellation Risk classification. DEAP (Distributed Evolutionary Algorithms in Python) for the Genetic Algorithm carpool optimization with Greedy Insertion baseline comparator."
hits = replace_everywhere(doc, old5, new5)
if hits:
    change_log.append(("C5", str(hits), old5[:80], new5[:80], "AIDR-0003 / D3"))

# Also handle the geospatial line referencing TFLite-adjacent snap approach
old5b = "Geospatial: Google Maps Roads API (to enhance the detection of anomalies through the \u2018snap\u2019 of GPS positions to the actual road)."
new5b = "Geospatial: Shapely + PostGIS ST_Buffer for deterministic 300-meter corridor anomaly detection (sub-millisecond, 100% explainable). Google Roads API is used lazily in deferred background batches for trip evidence enrichment only — never on the real-time safety hot path, preventing API quota exhaustion and rate-limit exposure."
hits = replace_everywhere(doc, old5b, new5b)
if hits:
    change_log.append(("C5b", str(hits), old5b[:80], new5b[:80], "AIDR-0003 / D11"))

# Handle the unicode variant of the 'snap' quote
old5c = "Geospatial: Google Maps Roads API (to enhance the detection of anomalies through the \u2018snap\u2019 of GPS positions to the actual road)."
new5c = new5b
hits = replace_everywhere(doc, old5c, new5c)
if hits:
    change_log.append(("C5c", str(hits), old5c[:80], new5c[:80], "AIDR-0003 / D11"))

# Fallback: search by simpler substring
old5d_search = "TensorFlow Lite"
new5d_replace = "Deterministic Shapely/PostGIS corridor geometry (replacing TensorFlow Lite — see AIDR-0003)"
hits = replace_everywhere(doc, old5d_search, new5d_replace)
if hits:
    change_log.append(("C5d", str(hits), old5d_search, new5d_replace, "AIDR-0003"))

# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 6 — Admin map: Mapbox GL JS → MapLibre GL JS
# Source: ADR-0004, D1
# ─────────────────────────────────────────────────────────────────────────────
hits = replace_everywhere(doc, "Mapbox GL JS", "MapLibre GL JS (open-source, zero per-MAU billing)")
if hits:
    change_log.append(("C6a", str(hits), "Mapbox GL JS", "MapLibre GL JS", "ADR-0004"))

hits = replace_everywhere(doc, "Mapbox", "MapLibre GL JS", case_sensitive=True)
if hits:
    change_log.append(("C6b", str(hits), "Mapbox", "MapLibre GL JS", "ADR-0004"))

# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 7 — GA scheduling: 20:00 before skip deadline → 20:00 provisional / 22:00 lock / 22:15 binding
# Source: D10, ADR-0005
# ─────────────────────────────────────────────────────────────────────────────
# Check if the proposal mentions specific GA scheduling times
hits = replace_everywhere(doc, "20:00", "20:00 (Provisional advisory run) / 22:00 (confirmation lock — silence = confirmed) / 22:15 (Binding GA run on locked roster)")
if hits:
    change_log.append(("C7", str(hits), "20:00", "20:00 provisional / 22:00 lock / 22:15 binding", "D10 / ADR-0005"))

# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 8 — SOS: basic button → dual-vector safety pipeline
# Source: D13, A1, ADR-0003
# ─────────────────────────────────────────────────────────────────────────────
old8 = "Safety: \"The Anomaly Detection module must identify route deviations with 95% accuracy in simulated tests.\""
new8 = ("Safety: \"The Anomaly Detection module (deterministic 300m Shapely corridor) must identify route deviations "
        "with \u226595% accuracy in simulated tests. The dual-vector SOS safety pipeline: (1) server-side "
        "persist-before-fanout vector (zero rider action required \u2014 works if rider is incapacitated or phone "
        "is confiscated), and (2) Android OS SMS Intent with pre-populated live tracking URL dispatched from the "
        "rider\u2019s own SIM card without requiring mobile data.\"")
hits = replace_everywhere(doc, old8, new8)
if hits:
    change_log.append(("C8a", str(hits), old8[:80], new8[:80], "D13 / A1 / ADR-0003"))

# Also handle any plain-text mention of SOS as basic button
old8b = "Triggers 3 simultaneous safety vectors: 1) Sends emergency distress payload"
new8b_partial = "Triggers dual-vector safety pipeline: Vector 1 (server-side automated) \u2014 SOS event persisted to database before any fan-out, broadcast to dispatcher console and emergency contacts with zero additional rider action required; Vector 2 (rider-initiated OS SMS) \u2014 Android SMS Intent pre-populated with live tracking URL dispatched from rider\u2019s own SIM. Sends emergency distress payload"
hits = replace_everywhere(doc, old8b, new8b_partial)
if hits:
    change_log.append(("C8b", str(hits), old8b[:80], new8b_partial[:80], "D13 / A1"))

# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 9 — Payment: implied real gateway → simulated escrow wallet + cash ledger
# Source: D4
# ─────────────────────────────────────────────────────────────────────────────
# The proposal mentions wallet/payment in objectives and tools sections
old9 = "Fare Negotiation Interface backed by a \"Market-Fair\" recommendation that utilizes fuel and distance indices in order to facilitate speedy financial transactions between passengers and drivers."
new9 = ("Fare Negotiation Interface backed by a \"Market-Fair\" recommendation that utilizes fuel and distance "
        "indices to facilitate fair financial transactions between passengers and drivers. Payment is implemented "
        "as a simulated in-app escrow wallet with a weekly cash-settlement ledger recorded between rider and driver. "
        "No live payment gateway (JazzCash/Easypaisa/Nayapay) integration is included in FYP scope, avoiding "
        "merchant account, KYC, and PCI-style obligations.")
hits = replace_everywhere(doc, old9, new9)
if hits:
    change_log.append(("C9", str(hits), old9[:80], new9[:80], "D4"))

# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 10 — Safety metric: "100% positive" → ≥90% Likert + SUS ≥ 70
# Source: D19
# ─────────────────────────────────────────────────────────────────────────────
hits = replace_everywhere(doc, "100% positive", "\u226590% agreement on 'felt safer' Likert item + SUS \u226570", case_sensitive=False)
if hits:
    change_log.append(("C10a", str(hits), "100% positive", "≥90% Likert / SUS≥70", "D19"))

# Additional targeted replacement for safety perception phrasing
old10b = "100 percent positive safety perception"
new10b = "\u226590% agreement on a 'felt safer' Likert item among female beta participants, plus System Usability Scale (SUS) \u226570 across all beta users"
hits = replace_everywhere(doc, old10b, new10b, case_sensitive=False)
if hits:
    change_log.append(("C10b", str(hits), old10b[:80], new10b[:80], "D19"))

# ─────────────────────────────────────────────────────────────────────────────
# ADDITIONAL TARGETED FIXES from reading the full DOCX content
# ─────────────────────────────────────────────────────────────────────────────

# Para [63]: "Flutter or React Native"
hits = replace_everywhere(doc, "Flutter or React Native", "Flutter 3.24+")
if hits:
    change_log.append(("CX1", str(hits), "Flutter or React Native", "Flutter 3.24+", "ADR-0003"))

# Para [64]: "Python or Node.js"
hits = replace_everywhere(doc, "Python or Node.js", "Python 3.12 + FastAPI")
if hits:
    change_log.append(("CX2", str(hits), "Python or Node.js", "Python 3.12 + FastAPI", "ADR-0001"))

# Para [110]: "Flutter / React Native"
hits = replace_everywhere(doc, "Flutter / React Native", "Flutter 3.24+ (Dart 3.5+)")
if hits:
    change_log.append(("CX3", str(hits), "Flutter / React Native", "Flutter 3.24+ (Dart 3.5+)", "ADR-0003"))

# Para [111]: "Node.js / Python" — already handled above as "Node.js / Python"
hits = replace_everywhere(doc, "Node.js / Python", "Python 3.12 + FastAPI (Modular Monolith on Uvicorn/uvloop)")
if hits:
    change_log.append(("CX4", str(hits), "Node.js / Python", "Python 3.12 + FastAPI", "ADR-0001"))

# Table 2 row 3: "Firebase/Identity logic" in Activity 03
old_act3 = "Activity 03: Development of the Authentication & Gender-Verification Module (Firebase/Identity logic)."
new_act3 = "Activity 03: Development of the Authentication & Gender-Verification Module (Firebase Phone OTP → FastAPI JWT exchange; PostgreSQL gender-safety enforcement at database query level)."
hits = replace_everywhere(doc, old_act3, new_act3)
if hits:
    change_log.append(("CX5", str(hits), old_act3[:80], new_act3[:80], "ADR-0001 / ADR-0003"))

# Para [113]: already caught by C5 above; catch residual TFLite mentions
hits = replace_everywhere(doc, "TensorFlow Lite", "Shapely/PostGIS deterministic 300m corridor (replacing TensorFlow Lite per AIDR-0003)")
if hits:
    change_log.append(("CX6", str(hits), "TensorFlow Lite", "Shapely/PostGIS 300m corridor", "AIDR-0003"))

# ─────────────────────────────────────────────────────────────────────────────
# SAVE
# ─────────────────────────────────────────────────────────────────────────────
DEST.parent.mkdir(parents=True, exist_ok=True)
doc.save(str(DEST))
print(f"\nSaved: {DEST}")

# ─────────────────────────────────────────────────────────────────────────────
# CHANGE LOG REPORT
# ─────────────────────────────────────────────────────────────────────────────
print("\n" + "="*72)
print("CHANGE LOG")
print("="*72)
if change_log:
    for entry in change_log:
        cid, loc, old, new, src = entry
        print(f"\n[{cid}] Source: {src}")
        print(f"  Location: {loc}")
        print(f"  OLD: {old}")
        print(f"  NEW: {new}")
else:
    print("WARNING: No changes were recorded! Check old-text strings.")

print("\n" + "="*72)
print("DONE")
