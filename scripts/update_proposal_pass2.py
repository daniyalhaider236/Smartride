
# -*- coding: utf-8 -*-
"""
SmartRide Proposal Surgical Update Script - Pass 2
Handles remaining items: admin map reference, APScheduler in doc, D19 metric,
and does final validation.
"""

import sys
import io
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding="utf-8", errors="replace")

from pathlib import Path
from docx import Document

SRC  = Path("D:/UBERMENSCH/docs/SmartRide Proposal Final Version - Updated.docx")
DEST = Path("D:/UBERMENSCH/docs/SmartRide Proposal Final Version - Updated.docx")


def replace_in_para_all(para, old_text, new_text, case_sensitive=True):
    for _ in range(20):
        if not para.runs:
            return False
        texts = [r.text for r in para.runs]
        full = "".join(texts)
        comp = full if case_sensitive else full.lower()
        tgt  = old_text if case_sensitive else old_text.lower()
        idx  = comp.find(tgt)
        if idx == -1:
            return False
        end_idx = idx + len(old_text)
        # Build cumulative offsets
        offsets = []
        pos = 0
        for t in texts:
            offsets.append(pos)
            pos += len(t)
        # Find first run touching idx
        first_ri = 0
        for ri, off in enumerate(offsets):
            if off <= idx < off + len(texts[ri]):
                first_ri = ri
                break
        # Find last run touching end_idx-1
        last_ri = first_ri
        for ri, off in enumerate(offsets):
            if off < end_idx:
                last_ri = ri
        prefix_in_first = full[offsets[first_ri]:idx]
        suffix = full[end_idx:]
        para.runs[first_ri].text = prefix_in_first + new_text + suffix
        for ri in range(first_ri + 1, last_ri + 1):
            para.runs[ri].text = ""
        for ri in range(last_ri + 1, len(para.runs)):
            para.runs[ri].text = ""
    return True


def replace_everywhere(doc, old_text, new_text, case_sensitive=True):
    hits = []
    for para in doc.paragraphs:
        full = "".join(r.text for r in para.runs)
        comp = full if case_sensitive else full.lower()
        tgt  = old_text if case_sensitive else old_text.lower()
        if tgt in comp:
            replace_in_para_all(para, old_text, new_text, case_sensitive)
            hits.append(("para", full[:100]))
    for table in doc.tables:
        for row in table.rows:
            for cell in row.cells:
                for para in cell.paragraphs:
                    full = "".join(r.text for r in para.runs)
                    comp = full if case_sensitive else full.lower()
                    tgt  = old_text if case_sensitive else old_text.lower()
                    if tgt in comp:
                        replace_in_para_all(para, old_text, new_text, case_sensitive)
                        hits.append(("cell", full[:100]))
    return hits


print("Loading: {}".format(SRC))
doc = Document(str(SRC))

change_log = []


# ─────────────────────────────────────────────────────────────────────────────
# Add APScheduler context to background job description
# The implementation roadmap Phase 3 mentions AI matching
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- APScheduler: Background Job description ---")
old = "Phase 3: Phase of AI matching algorithm and fare negotiation chat integration."
new = ("Phase 3: Implementation of the AI matching algorithm (DEAP Genetic Algorithm) "
       "running in a dedicated APScheduler 3.x worker container (isolated from the "
       "FastAPI API process), fare negotiation chat integration. GA schedule: "
       "20:00 provisional run / 22:00 confirmation lock (silence = confirmed) / "
       "22:15 binding GA run on locked roster.")
hits = replace_everywhere(doc, old, new)
if hits:
    change_log.append(("P2-C1", hits, old[:80], new[:80], "ADR-0005 / D10"))
    print("  HIT: APScheduler + schedule added to Phase 3")
else:
    print("  NO MATCH for Phase 3 text")

# ─────────────────────────────────────────────────────────────────────────────
# Admin Monitoring Dashboard - update to mention MapLibre GL JS
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- MapLibre: Admin Dashboard in WBS table ---")
old = "Activity 07: Designing the Admin Monitoring Dashboard for real-time anomaly tracking."
new = ("Activity 07: Designing the Web Admin & Operations Dispatcher Portal "
       "(Vite + React 18/19 SPA + MapLibre GL JS -- open-source, zero per-MAU billing) "
       "for real-time fleet anomaly tracking, SOS alert queue management, and driver "
       "verification document review.")
hits = replace_everywhere(doc, old, new)
if hits:
    change_log.append(("P2-C2", hits, old[:80], new[:80], "ADR-0004 / D1"))
    print("  HIT: MapLibre added to Admin Dashboard activity")
else:
    print("  NO MATCH for Admin Dashboard activity")

# ─────────────────────────────────────────────────────────────────────────────
# Add D19 metric to Punctuality line (companion to Safety bullet)
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- D19: Gender-safety metric in Success Criterion ---")
old = ("Punctuality: \"The Probabilistic ETA must reduce the 'late-arrival' rate by "
       "at least 20% compared to standard distance/speed estimates.\"")
new = ("Punctuality: \"The Probabilistic ETA must reduce the 'late-arrival' rate by "
       "at least 20% compared to standard distance/speed estimates.\"\n"
       "Gender-Safety Perception (D19): >=90% of female beta participants agree on a "
       "'I felt safer using SmartRide' Likert survey item, plus System Usability Scale "
       "(SUS) score >= 70 (above-average usability) across all beta users -- collected "
       "via post-beta survey and reported at the defense.")
hits = replace_everywhere(doc, old, new)
if hits:
    change_log.append(("P2-C3", hits, old[:80], new[:80], "D19"))
    print("  HIT: D19 metric added")
else:
    print("  NO MATCH for Punctuality line -- trying shorter match")
    # Try shorter
    old2 = "Punctuality: \"The Probabilistic ETA must reduce the 'late-arrival' rate"
    new2 = ("Punctuality: \"The Probabilistic ETA must reduce the 'late-arrival' rate "
            "by at least 20% compared to standard distance/speed estimates. "
            "Gender-Safety (D19): >=90% female beta agreement on 'felt safer' Likert "
            "item + SUS >= 70 across all users.")
    hits2 = replace_everywhere(doc, old2, new2)
    if hits2:
        change_log.append(("P2-C3b", hits2, old2[:80], new2[:80], "D19"))
        print("  HIT (shorter match): D19 metric added")
    else:
        print("  STILL NO MATCH")

# ─────────────────────────────────────────────────────────────────────────────
# Verify the Firebase-as-auth-only mention is correct
# ─────────────────────────────────────────────────────────────────────────────
print("\n--- Verify: Firebase FCM (legitimate, not DB) ---")
for para in doc.paragraphs:
    t = "".join(r.text for r in para.runs)
    if "Firebase" in t:
        print("  Firebase mention: {}".format(t[:200]))

# ─────────────────────────────────────────────────────────────────────────────
# Save
# ─────────────────────────────────────────────────────────────────────────────
doc.save(str(DEST))
print("\nSaved: {}".format(DEST))

print("\n" + "=" * 70)
print("PASS 2 CHANGE LOG")
print("=" * 70)
for (cid, hits, old, new, src) in change_log:
    print("\n[{}] Source: {}".format(cid, src))
    print("  OLD: {}".format(old))
    print("  NEW: {}".format(new))
    print("  Locations: {}".format(len(hits)))
