from pathlib import Path
from zipfile import ZipFile
from lxml import etree
from docx import Document
import hashlib
import json
import shutil

root = Path(r"D:\UBERMENSCH")
src = root / "SmartRide (Final Version).docx"
artifact = root / ".heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE"
tmp = artifact / "candidate.docx"
out = root / "SmartRide Proposal Final Version - Updated.docx"
W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
NS = {"w": W}
XML_SPACE = "{http://www.w3.org/XML/1998/namespace}space"


def text_of(el):
    return "".join(el.xpath(".//w:t/text()", namespaces=NS))


def replace_in_element(el, old, new):
    nodes = el.xpath(".//w:t", namespaces=NS)
    values = [node.text or "" for node in nodes]
    full = "".join(values)
    count = full.count(old)
    if count != 1:
        raise ValueError(f"Expected one match, found {count}: {old!r} in {full!r}")
    start = full.index(old)
    end = start + len(old)
    positions = []
    pos = 0
    for value in values:
        positions.append((pos, pos + len(value)))
        pos += len(value)
    first = next(i for i, (a, b) in enumerate(positions) if a <= start < b)
    last = next(i for i, (a, b) in enumerate(positions) if a < end <= b)
    fa, _ = positions[first]
    la, _ = positions[last]
    prefix = values[first][: start - fa]
    suffix = values[last][end - la :]
    nodes[first].text = prefix + new + (suffix if first == last else "")
    if nodes[first].text.startswith(" ") or nodes[first].text.endswith(" "):
        nodes[first].set(XML_SPACE, "preserve")
    if first != last:
        for i in range(first + 1, last):
            nodes[i].text = ""
        nodes[last].text = suffix
        if suffix.startswith(" ") or suffix.endswith(" "):
            nodes[last].set(XML_SPACE, "preserve")
    return full, text_of(el)


P = "paragraph"
T = "table"
changes = [
    ("C01", P, 27, "and maximizing the sharing of the routes in the booking", "and minimizing cumulative detour while accounting for cost savings and driver safety ratings", "AIDR-0001 §2.2"),
    ("C02", P, 31, "Logistic Regression or Random Forests", "Logistic Regression or Gradient Boosting", "AIDR-0002 §2.2"),
    ("C03", P, 40, "and then switch to the supervised machine-learning approach", "and then blend it with the supervised machine-learning approach", "AIDR-0002 §2.1"),
    ("C04", P, 42, "which will maximize the route overlap (groups)", "which will minimize cumulative detour while accounting for cost savings and driver safety ratings", "AIDR-0001 §2.2"),
    ("C05", P, 45, "automatically identifying the major deviations or unscheduled stops as potential security hazards by comparing the real-time GPS positions with the predetermined recurring route.", "automatically identifying the major deviations or unscheduled stops as potential security hazards by comparing the real-time GPS positions with the predetermined recurring route. Route deviations require at least 60 seconds outside a 300-meter corridor, and unplanned stops require speed below 3 km/h for at least 300 seconds outside scheduled zones. SOS and anomaly events are persisted before alerts are sent to the dispatcher and emergency contacts, with an Android SMS Intent fallback containing a live tracking URL.", "AIDR-0003 §§2.1–2.3; ADR-0003 §2.3; ADR-0002 §2.3"),
    ("C06", P, 63, " built on cross-platform frameworks (e.g., Flutter or React Native) to work with both Android and iOS users.", " Flutter 3.24+ (Dart 3.5+) with Riverpod 2.x, using one codebase for Android and iOS and prioritizing Android for live campus trials.", "ADR-0003 §§2.1, 3"),
    ("C07", P, 64, " A Python or Node.js server to perform business operations, fare negotiation, and auto-assignment of drivers.", " A Python 3.12 + FastAPI modular monolith to perform business operations, fare negotiation, and auto-assignment of drivers.", "ADR-0001 §§2.1, 3"),
    ("C08", P, 65, " A real time database (e.g. Firebase or MongoDB) that will store rider profiles, driver availability schedules and preferred areas of operation.", " PostgreSQL 16 with PostGIS 3.4 to store rider profiles, driver availability schedules and preferred areas of operation.", "ADR-0002 §§2.1–2.2"),
    ("C09", P, 68, "Rule-Based AI Scoring Mechanism", "Hybrid AI-Driven Scoring Mechanism", "AIDR-0002 §2"),
    ("C10", P, 70, "Supervised machine learning classifier (Logistic Regression or Random Forest) is trained", "A calibrated supervised machine-learning classifier (Logistic Regression or Gradient Boosting) is trained", "AIDR-0002 §2.2"),
    ("C11", P, 72, "The blending weight 'a' will automatically diminish with the number of training samples, and the system can learn non-linear interactions safely over time.", "The blending weight 'a' is max(0.2, 1.0 - N_trips/30), so the heuristic contribution decreases with completed trips while retaining a 20% minimum.", "AIDR-0002 §2.1"),
    ("C12", P, 73, "Only feasible groups are then optimized to maximize overlap of routes and to minimize added distance.", "Only feasible groups are then optimized to minimize cumulative detour while maximizing cost savings and driver safety ratings.", "AIDR-0001 §2.2"),
    ("C13", P, 77, " Phase of AI matching algorithm and fare negotiation chat integration.", " AI matching algorithm and fare negotiation chat integration, with a dedicated APScheduler 3.x worker running provisional matching at 20:00 and binding optimization at 22:15 after the 22:00 confirmation lock.", "ADR-0005 §§2.1–2.2"),
    ("C14", P, 86, " Successful implementation of the intelligent matching algorithm, which correctly identifies compatible drivers for the rider.", " Successful implementation of the intelligent matching algorithm, which correctly identifies compatible drivers for the rider. Driver risk classifiers must achieve a Brier Score below 0.15 with reliability diagrams.", "AIDR-0002 §2.2"),
    ("C15", P, 89, " Successful implementation of the application’s ability to create groups of riders with similar routes and time schedules.", " Successful implementation of the application’s ability to create groups of riders with similar routes and time schedules. The Genetic Algorithm must demonstrate at least 65% route overlap efficiency improvement and lower mean detour time than the greedy baseline on synthetic and real campus commute rosters.", "AIDR-0001 §2.3"),
    ("C16", T, (2, 3, 1), " (Firebase/Identity logic).", " (Firebase Phone OTP with FastAPI JWT exchange).", "ADR-0001 §2.3"),
    ("C17", T, (2, 7, 1), " on all backend micro-services.", " on all backend modular-monolith modules.", "ADR-0001 §§2, 3"),
    ("C18", T, (2, 15, 1), "Admin Monitoring Dashboard", "Web Admin & Operations Dispatcher Portal (Vite + React + MapLibre GL JS)", "ADR-0004 §§2.1–2.3"),
    ("C19", T, (2, 15, 2), "April 2027", "March 2027", "ADR-0004 §2.4"),
    ("C20", P, 110, "Flutter / React Native", "Flutter 3.24+ (Dart 3.5+)", "ADR-0003 §2.1"),
    ("C21", P, 111, "Node.js / Python", "Python 3.12 + FastAPI", "ADR-0001 §2.1"),
    ("C22a", P, 112, "Dart / JavaScript", "Dart / Python / TypeScript", "ADR-0001 §2.1; ADR-0004 §2.1; ADR-0005 §2.1"),
    ("C22b", P, 112, "Basic languages of programming for both frontend and backend development.", "Used for the Flutter mobile app, FastAPI backend and worker, and Vite + React web admin portal.", "ADR-0001 §2.1; ADR-0004 §2.1; ADR-0005 §2.1"),
    ("C23a", P, 113, "Machine Learning:", "Geospatial Analysis & Machine Learning:", "AIDR-0003 §2"),
    ("C23b", P, 113, "TensorFlow Lite for Anomaly models; Scikit-Learn for ETA, Hybrid Scoring, and Cancellation Risk models;", "Shapely/PostGIS for deterministic route anomaly detection; Scikit-Learn for ETA and calibrated Logistic Regression / Gradient Boosting for Hybrid Scoring and Cancellation Risk models;", "AIDR-0003 §2; AIDR-0002 §2.2"),
    ("C24", P, 115, "Google Maps Roads API (to enhance the detection of anomalies through the ‘snap’ of GPS positions to the actual road).", "Google Maps Roads API is used only for deferred background road snapping for trip summaries and audit evidence, never for real-time anomaly detection.", "AIDR-0003 §2.2"),
    ("C25a", P, 117, "Firebase / MongoDB", "PostgreSQL 16 + PostGIS 3.4", "ADR-0002 §2.1"),
    ("C25b", P, 117, ": A real-time database to store riders, drivers, recurring schedules, and driver availability keeping them in sync.", ": The primary relational and geospatial database for riders, drivers, recurring schedules, and driver availability. Redis 7.x is limited to ephemeral GPS cursors and API rate limiting.", "ADR-0002 §§2.1–2.3"),
    ("C26", P, 118, ": Used for real-time location tracking, route compatibility analysis for carpooling, and distance calculations.", ": Used for initial route distance calculations, route compatibility analysis for carpooling, and polyline generation.", "config/project-profile.json §6; AIDR-0003 §2.2"),
]

source_hash = hashlib.sha256(src.read_bytes()).hexdigest()
with ZipFile(src, "r") as zin:
    infos = zin.infolist()
    payload = {info.filename: zin.read(info.filename) for info in infos}
    comment = zin.comment

xml = etree.fromstring(payload["word/document.xml"])
body_paras = xml.xpath("/w:document/w:body/w:p", namespaces=NS)
tables = xml.xpath("/w:document/w:body/w:tbl", namespaces=NS)
log = []
for cid, kind, loc, old, new, source in changes:
    if kind == P:
        el = body_paras[loc]
        location = f"P{loc:03d}"
    else:
        ti, ri, ci = loc
        el = tables[ti].xpath("./w:tr", namespaces=NS)[ri].xpath("./w:tc", namespaces=NS)[ci]
        location = f"T{ti}R{ri}C{ci}"
    before, after = replace_in_element(el, old, new)
    log.append({"id": cid, "location": location, "old": old, "new": new, "source": source, "paragraph_before": before, "paragraph_after": after})

payload["word/document.xml"] = etree.tostring(xml, xml_declaration=True, encoding="UTF-8", standalone=True)
with ZipFile(tmp, "w") as zout:
    zout.comment = comment
    for info in infos:
        zout.writestr(info, payload[info.filename])

with ZipFile(tmp, "r") as check:
    assert check.testzip() is None
    assert len(check.namelist()) == len(infos)
check_doc = Document(tmp)
assert len(check_doc.paragraphs) == 143
assert len(check_doc.tables) == 3
assert len(check_doc.inline_shapes) == 2
assert len(check_doc.sections) == 1
shutil.copyfile(tmp, out)
assert hashlib.sha256(src.read_bytes()).hexdigest() == source_hash

report = {
    "task_id": "SMART-RIDE-PROPOSAL-UPDATE",
    "source": str(src),
    "output": str(out),
    "source_sha256": source_hash,
    "output_sha256": hashlib.sha256(out.read_bytes()).hexdigest(),
    "replacement_count": len(log),
    "changes": log,
}
(artifact / "edit-log.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps({"output": str(out), "replacements": len(log), "source_unchanged": True, "paragraphs": len(check_doc.paragraphs), "tables": len(check_doc.tables), "inline_shapes": len(check_doc.inline_shapes)}, indent=2))
