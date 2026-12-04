
# -*- coding: utf-8 -*-
"""
SmartRide Proposal Surgical Update Script v2
Applies the 10 ratified architectural decisions to the original proposal DOCX.
Source:  D:/UBERMENSCH/SmartRide (Final Version).docx
Output:  D:/UBERMENSCH/docs/SmartRide Proposal Final Version - Updated.docx
"""

import sys
import io
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding="utf-8", errors="replace")

from pathlib import Path
from docx import Document

SRC  = Path("D:/UBERMENSCH/SmartRide (Final Version).docx")
DEST = Path("D:/UBERMENSCH/docs/SmartRide Proposal Final Version - Updated.docx")


# ---------------------------------------------------------------------------
# Core helper: replace text across runs while preserving per-run formatting
# ---------------------------------------------------------------------------
def replace_in_paragraph(para, old_text, new_text, case_sensitive=True):
    """
    Replaces all occurrences of old_text with new_text in the paragraph.
    Preserves run-level formatting by redistributing text back into original runs.
    Returns True if any replacement was made.
    """
    if not para.runs:
        return False

    full = "".join(r.text for r in para.runs)
    compare = full if case_sensitive else full.lower()
    target  = old_text if case_sensitive else old_text.lower()

    if target not in compare:
        return False

    changed = False
    while True:
        # Recompute each iteration because run texts change
        texts = [r.text for r in para.runs]
        full  = "".join(texts)
        comp  = full if case_sensitive else full.lower()
        tgt   = old_text if case_sensitive else old_text.lower()

        idx = comp.find(tgt)
        if idx == -1:
            break

        end_idx  = idx + len(old_text)
        new_full = full[:idx] + new_text + full[end_idx:]

        # Rebuild cumulative offsets
        offsets = []
        pos = 0
        for t in texts:
            offsets.append(pos)
            pos += len(t)

        # Find first run touching idx
        first_ri = 0
        for ri, off in enumerate(offsets):
            run_end = off + len(texts[ri])
            if off <= idx < run_end:
                first_ri = ri
                break

        # Find last run touching (end_idx - 1)
        last_ri = first_ri
        for ri, off in enumerate(offsets):
            run_end = off + len(texts[ri])
            if off < end_idx:
                last_ri = ri

        # Distribute new_full back into runs:
        # - Runs 0..first_ri-1: unchanged (their text before idx)
        # - Run first_ri: prefix_within_first + new_text + suffix_after_last
        # - Runs first_ri+1..last_ri: empty string
        # - Runs last_ri+1..: unchanged

        prefix_within_first = full[offsets[first_ri]:idx]
        suffix_after_last   = full[end_idx:]

        para.runs[first_ri].text = (
            prefix_within_first + new_text + suffix_after_last
        )
        for ri in range(first_ri + 1, last_ri + 1):
            para.runs[ri].text = ""
        # runs after last_ri already have the correct text (suffix distributed
        # into first_ri's text above; remaining runs cleared)
        # Runs after last_ri: they now contain empty string but their text
        # was already absorbed into suffix_after_last in first_ri. However,
        # runs BEFORE first_ri still hold their original text, which is correct.
        # Runs AFTER last_ri need to be cleared too since their text is in suffix.
        for ri in range(last_ri + 1, len(para.runs)):
            para.runs[ri].text = ""

        changed = True
        # Check if there are more occurrences
        # We must break here to avoid infinite loops on the redistributed text
        break  # Only do one pass per call; caller re-calls for multiple hits

    return changed


def replace_in_para_all(para, old_text, new_text, case_sensitive=True):
    """Repeat replace_in_paragraph until no more occurrences remain."""
    changed = False
    for _ in range(20):  # safety cap
        if replace_in_paragraph(para, old_text, new_text, case_sensitive):
            changed = True
        else:
            break
    return changed


def replace_everywhere(doc, old_text, new_text, case_sensitive=True):
    """Replace old_text with new_text in all paragraphs and table cells."""
    hits = []
    for para in doc.paragraphs:
        full = "".join(r.text for r in para.runs)
        comp = full if case_sensitive else full.lower()
        tgt  = old_text if case_sensitive else old_text.lower()
        if tgt in comp:
            if replace_in_para_all(para, old_text, new_text, case_sensitive):
                hits.append(("para", full[:100]))

    for table in doc.tables:
        for row in table.rows:
            for cell in row.cells:
                for para in cell.paragraphs:
                    full = "".join(r.text for r in para.runs)
                    comp = full if case_sensitive else full.lower()
                    tgt  = old_text if case_sensitive else old_text.lower()
                    if tgt in comp:
                        if replace_in_para_all(para, old_text, new_text, case_sensitive):
                            hits.append(("cell", full[:100]))
    return hits


# ---------------------------------------------------------------------------
# Load document
# ---------------------------------------------------------------------------
print("Loading: {}".format(SRC))
doc = Document(str(SRC))

change_log = []  # list of (id, locations, old_snippet, new_snippet, source)


def log(cid, hits, old, new, src):
    if hits:
        change_log.append((cid, hits, old[:120], new[:120], src))
        print("  [{}] {} hit(s) for: {}...".format(cid, len(hits), old[:60]))
    else:
        print("  [{}] NO MATCH for: {}...".format(cid, old[:60]))


# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 1 — Database: Firebase/MongoDB -> PostgreSQL 16 + PostGIS 3.4
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- C1: Database ---")
old = ("A real time database (e.g. Firebase or MongoDB) that will store rider profiles, "
       "driver availability schedules and preferred areas of operation.")
new = ("PostgreSQL 16 with the PostGIS 3.4 spatial extension: stores rider profiles, "
       "driver availability schedules, recurring route geometries, and preferred areas "
       "of operation with full ACID guarantees and GiST R-tree spatial indexing.")
log("C1a", replace_everywhere(doc, old, new), old, new, "ADR-0002")

old = ("Firebase / MongoDB: A real-time database to store riders, drivers, recurring "
       "schedules, and driver availability keeping them in sync.")
new = ("PostgreSQL 16 + PostGIS 3.4: Primary relational and geospatial database storing "
       "riders, drivers, recurring schedules, spatial route polylines, and driver "
       "availability with full ACID transactional guarantees and sub-10ms spatial "
       "queries via GiST R-tree indexes. Redis 7.x is used as an ephemeral in-memory "
       "cache for live GPS cursors (30-second TTL) and API rate limiting only.")
log("C1b", replace_everywhere(doc, old, new), old, new, "ADR-0002")

# Fallback: shorter phrase
log("C1c", replace_everywhere(doc, "Firebase or MongoDB", "PostgreSQL 16 + PostGIS 3.4"), 
    "Firebase or MongoDB", "PostgreSQL 16 + PostGIS 3.4", "ADR-0002")

log("C1d", replace_everywhere(doc, "Firebase / MongoDB", "PostgreSQL 16 + PostGIS 3.4"), 
    "Firebase / MongoDB", "PostgreSQL 16 + PostGIS 3.4", "ADR-0002")


# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 2 — Backend: Python or Node.js -> Python 3.12 + FastAPI
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- C2: Backend ---")
old = ("Backend Server: A Python or Node.js server to perform business operations, "
       "fare negotiation, and auto-assignment of drivers.")
new = ("Backend Server: Python 3.12 + FastAPI (Modular Monolith) on Uvicorn/uvloop, "
       "responsible for all business operations, fare negotiation, auto-assignment of "
       "drivers, and real-time WebSocket telemetry. Direct in-process access to DEAP, "
       "Shapely, and Scikit-Learn eliminates polyglot cross-service overhead.")
log("C2a", replace_everywhere(doc, old, new), old, new, "ADR-0001")

old = ("Node.js / Python: To develop the backend server responsible for processing "
       "the AI matching logic and fare negotiation.")
new = ("Python 3.12 + FastAPI: Backend server framework on Uvicorn/uvloop, "
       "responsible for all REST endpoints, WebSocket channels, AI matching logic, "
       "and fare negotiation. Python is non-negotiable as the single language "
       "bridging the API and the scientific AI stack (DEAP, Scikit-Learn, Shapely, NumPy).")
log("C2b", replace_everywhere(doc, old, new), old, new, "ADR-0001")

# Shorter fallbacks
log("C2c", replace_everywhere(doc, "Python or Node.js", "Python 3.12 + FastAPI"),
    "Python or Node.js", "Python 3.12 + FastAPI", "ADR-0001")
log("C2d", replace_everywhere(doc, "Node.js / Python", "Python 3.12 + FastAPI"),
    "Node.js / Python", "Python 3.12 + FastAPI", "ADR-0001")


# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 3 — Mobile: Flutter or React Native -> Flutter 3.24+ Riverpod
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- C3: Mobile ---")
old = ("Mobile Front-End: built on cross-platform frameworks (e.g., Flutter or React "
       "Native) to work with both Android and iOS users.")
new = ("Mobile Front-End: Flutter 3.24+ (Dart 3.5+) with Riverpod 2.x Clean "
       "Architecture, targeting Android as the primary platform (Android Foreground "
       "Service with OEM battery-optimization exemption screen for reliable GPS "
       "telemetry). A single unified codebase supports both Rider and Driver modes.")
log("C3a", replace_everywhere(doc, old, new), old, new, "ADR-0003")

old = ("Flutter / React Native: For building a cross-platform mobile application "
       "that ensures a consistent user experience on both Android and iOS.")
new = ("Flutter 3.24+ (Dart 3.5+): Single-codebase cross-platform mobile framework "
       "with Riverpod 2.x state management and Clean Architecture. Android Foreground "
       "Service with OEM battery-optimization exemption screen ensures reliable GPS "
       "telemetry on Xiaomi/OPPO/Infinix/Tecno devices dominant in the Lahore beta fleet.")
log("C3b", replace_everywhere(doc, old, new), old, new, "ADR-0003")

log("C3c", replace_everywhere(doc, "Flutter or React Native", "Flutter 3.24+"),
    "Flutter or React Native", "Flutter 3.24+", "ADR-0003")
log("C3d", replace_everywhere(doc, "Flutter / React Native", "Flutter 3.24+ (Dart 3.5+)"),
    "Flutter / React Native", "Flutter 3.24+ (Dart 3.5+)", "ADR-0003")


# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 4 — Task queue: Celery/RabbitMQ -> APScheduler in dedicated container
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- C4: Task Queue ---")
log("C4a", replace_everywhere(doc, "Celery", "APScheduler 3.x (dedicated worker container)"),
    "Celery", "APScheduler 3.x (dedicated worker container)", "ADR-0005")
log("C4b", replace_everywhere(doc, "RabbitMQ", "APScheduler ProcessPoolExecutor"),
    "RabbitMQ", "APScheduler ProcessPoolExecutor", "ADR-0005")


# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 5 — Anomaly: TFLite -> Deterministic 300m Shapely/PostGIS corridor
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- C5: Anomaly Detection ---")
old = ("Machine Learning: TensorFlow Lite for Anomaly models; Scikit-Learn for ETA, "
       "Hybrid Scoring, and Cancellation Risk models; DEAP (Distributed Evolutionary "
       "Algorithms in Python) for the Genetic Algorithm optimization.")
new = ("Machine Learning & Geospatial Analysis: Deterministic 300-meter "
       "Shapely/PostGIS corridor buffering (metric EPSG:3857 projection) for "
       "real-time route anomaly detection (no TensorFlow Lite). Scikit-Learn "
       "(Calibrated Logistic Regression + Random Forest challenger) for ETA, Hybrid "
       "Driver Scoring, and Cancellation Risk classification. DEAP for Genetic "
       "Algorithm carpool optimization with Greedy Insertion baseline comparator.")
log("C5a", replace_everywhere(doc, old, new), old, new, "AIDR-0003 / D3")

log("C5b", replace_everywhere(doc, "TensorFlow Lite", "Shapely/PostGIS deterministic 300m corridor geometry (AIDR-0003)"),
    "TensorFlow Lite", "Shapely/PostGIS 300m corridor", "AIDR-0003")

# Geospatial roads API sentence (may have curly quotes)
for quote_snap in ["\u2018snap\u2019", "'snap'", "\u201csnap\u201d"]:
    old_geo = ("Geospatial: Google Maps Roads API (to enhance the detection of anomalies "
               "through the " + quote_snap + " of GPS positions to the actual road).")
    new_geo = ("Geospatial: Shapely + PostGIS ST_Buffer for deterministic 300-meter "
               "corridor anomaly detection (sub-millisecond, fully explainable). "
               "Google Roads API is used lazily in deferred background batches for "
               "trip evidence enrichment only -- never on the real-time safety hot path.")
    hits = replace_everywhere(doc, old_geo, new_geo)
    if hits:
        log("C5c", hits, old_geo, new_geo, "AIDR-0003 / D11")
        break

# Fallback shorter
log("C5d", replace_everywhere(doc, "Google Maps Roads API", 
    "Google Roads API (lazy batch enrichment only -- never on anomaly hot path)"),
    "Google Maps Roads API", "lazy batch enrichment", "D11")


# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 6 — Admin map: Mapbox -> MapLibre GL JS
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- C6: Admin Map ---")
log("C6a", replace_everywhere(doc, "Mapbox GL JS", "MapLibre GL JS (open-source, zero per-MAU billing)"),
    "Mapbox GL JS", "MapLibre GL JS", "ADR-0004")
log("C6b", replace_everywhere(doc, "Mapbox", "MapLibre GL JS"),
    "Mapbox", "MapLibre GL JS", "ADR-0004")


# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 7 — GA Schedule timing
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- C7: GA Schedule ---")
log("C7a", replace_everywhere(doc, "8:00 PM", 
    "8:00 PM (provisional GA run) / 10:00 PM (confirmation lock -- silence = confirmed) / 10:15 PM (binding GA run)"),
    "8:00 PM", "provisional/lock/binding schedule", "D10 / ADR-0005")
log("C7b", replace_everywhere(doc, "20:00", 
    "20:00 (Provisional advisory run) / 22:00 (Confirmation lock -- silence = confirmed) / 22:15 (Binding GA run on locked roster)"),
    "20:00", "provisional/22:00/22:15", "D10 / ADR-0005")


# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 8 — SOS: basic button -> dual-vector safety pipeline
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- C8: SOS Safety Pipeline ---")
old = ('Safety: "The Anomaly Detection module must identify route deviations '
       'with 95% accuracy in simulated tests."')
new = ('Safety: "The Anomaly Detection module (deterministic 300m Shapely corridor) '
       'must identify route deviations with >=95% accuracy in simulated tests. '
       'The dual-vector SOS pipeline: (1) server-side persist-before-fanout '
       '(zero rider action required -- works if rider is incapacitated or phone is '
       'confiscated); (2) Android OS SMS Intent with live tracking URL dispatched '
       'from the rider\'s own SIM card, requiring no mobile data."')
log("C8", replace_everywhere(doc, old, new), old, new, "D13 / A1 / ADR-0003")


# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 9 — Payment: implied real gateway -> simulated wallet + cash ledger
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- C9: Payment ---")
old = ('Fare Negotiation Interface backed by a "Market-Fair" recommendation that '
       'utilizes fuel and distance indices in order to facilitate speedy financial '
       'transactions between passengers and drivers.')
new = ('Fare Negotiation Interface backed by a "Market-Fair" recommendation that '
       'utilizes fuel and distance indices to facilitate fair financial transactions. '
       'Payment is implemented as a simulated in-app escrow wallet with a weekly '
       'cash-settlement ledger (no live payment gateway integration in FYP scope -- '
       'no JazzCash/Easypaisa/Nayapay merchant account required).')
log("C9", replace_everywhere(doc, old, new), old, new, "D4")


# ─────────────────────────────────────────────────────────────────────────────
# CHANGE 10 — Safety metric: 100% positive -> >=90% Likert + SUS >= 70
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- C10: Safety Metric ---")
log("C10a", replace_everywhere(doc, "100% positive", ">=90% agreement on 'felt safer' Likert item + SUS >= 70", case_sensitive=False),
    "100% positive", ">=90% Likert + SUS>=70", "D19")
log("C10b", replace_everywhere(doc, "100 percent positive", ">=90% agreement on 'felt safer' Likert item + SUS >= 70", case_sensitive=False),
    "100 percent positive", ">=90% Likert + SUS>=70", "D19")


# ─────────────────────────────────────────────────────────────────────────────
# SAVE OUTPUT
# ─────────────────────────────────────────────────────────────────────────────
DEST.parent.mkdir(parents=True, exist_ok=True)
doc.save(str(DEST))
print("\n\nSaved output: {}".format(DEST))


# ─────────────────────────────────────────────────────────────────────────────
# PRINT FINAL CHANGE LOG
# ─────────────────────────────────────────────────────────────────────────────
print("\n" + "=" * 70)
print("CHANGE LOG SUMMARY")
print("=" * 70)
if change_log:
    for (cid, hits, old, new, src) in change_log:
        print("\n[{}] Source: {}".format(cid, src))
        print("  OLD: {}".format(old))
        print("  NEW: {}".format(new))
        print("  Locations: {}".format(len(hits)))
else:
    print("WARNING: No changes were recorded!")
