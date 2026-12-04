from pathlib import Path
from zipfile import ZipFile
from lxml import etree
from docx import Document
import hashlib
import json

root = Path(r"D:\UBERMENSCH")
src = root / "SmartRide (Final Version).docx"
out = root / "SmartRide Proposal Final Version - Updated.docx"
artifact = root / ".heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE"
log = json.loads((artifact / "edit-log.json").read_text(encoding="utf-8"))
W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
NS = {"w": W}
WT = f"{{{W}}}t"
XML_SPACE = "{http://www.w3.org/XML/1998/namespace}space"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def text_of(el):
    return "".join(el.xpath(".//w:t/text()", namespaces=NS))


def para_locations(xml):
    return {
        f"P{i:03d}": p
        for i, p in enumerate(xml.xpath("/w:document/w:body/w:p", namespaces=NS))
    }


def table_locations(xml):
    result = {}
    for ti, table in enumerate(xml.xpath("/w:document/w:body/w:tbl", namespaces=NS)):
        for ri, row in enumerate(table.xpath("./w:tr", namespaces=NS)):
            for ci, cell in enumerate(row.xpath("./w:tc", namespaces=NS)):
                result[f"T{ti}R{ri}C{ci}"] = cell
    return result


with ZipFile(src) as zs, ZipFile(out) as zo:
    assert zs.testzip() is None
    assert zo.testzip() is None
    assert zs.namelist() == zo.namelist()
    assert zs.comment == zo.comment
    original_parts = {name: zs.read(name) for name in zs.namelist()}
    updated_parts = {name: zo.read(name) for name in zo.namelist()}
    source_infos = {i.filename: i for i in zs.infolist()}
    updated_infos = {i.filename: i for i in zo.infolist()}

unchanged_parts = []
for name in original_parts:
    if name == "word/document.xml":
        continue
    assert original_parts[name] == updated_parts[name], f"Unexpected package change: {name}"
    unchanged_parts.append({"part": name, "sha256": sha(original_parts[name])})

container_metadata_differences = []
for name in original_parts:
    a = source_infos[name]
    b = updated_infos[name]
    assert (a.date_time, a.compress_type, a.comment, a.extra, a.create_system, a.internal_attr) == (
        b.date_time,
        b.compress_type,
        b.comment,
        b.extra,
        b.create_system,
        b.internal_attr,
    ), f"Semantic ZIP metadata changed: {name}"
    if (a.flag_bits, a.external_attr) != (b.flag_bits, b.external_attr):
        container_metadata_differences.append({
            "part": name,
            "flag_bits_before": a.flag_bits,
            "flag_bits_after": b.flag_bits,
            "external_attr_before": a.external_attr,
            "external_attr_after": b.external_attr,
        })

original_xml = etree.fromstring(original_parts["word/document.xml"])
updated_xml = etree.fromstring(updated_parts["word/document.xml"])
original_tree = original_xml.getroottree()
updated_tree = updated_xml.getroottree()
original_paras = para_locations(original_xml)
updated_paras = para_locations(updated_xml)
original_cells = table_locations(original_xml)
updated_cells = table_locations(updated_xml)
assert original_paras.keys() == updated_paras.keys()
assert original_cells.keys() == updated_cells.keys()

locations = {**original_paras, **original_cells}
updated_locations = {**updated_paras, **updated_cells}
target_ids = {change["location"] for change in log["changes"]}
expected_text = {loc: text_of(el) for loc, el in locations.items() if loc in target_ids}
for change in log["changes"]:
    loc = change["location"]
    assert expected_text[loc].count(change["old"]) == 1, f"Edit-log mismatch: {change['id']}"
    expected_text[loc] = expected_text[loc].replace(change["old"], change["new"], 1)

for loc in locations:
    actual = text_of(updated_locations[loc])
    if loc in target_ids:
        assert actual == expected_text[loc], f"Unauthorized target text: {loc}"
    else:
        assert actual == text_of(locations[loc]), f"Unexpected location edit: {loc}"

allowed_text_paths = set()
for loc in target_ids:
    for node in locations[loc].xpath(".//w:t", namespaces=NS):
        allowed_text_paths.add(original_tree.getpath(node))

structural_differences = []
text_differences = []
space_attribute_changes = []


def compare(a, b):
    path = original_tree.getpath(a)
    assert a.tag == b.tag, f"Element tag changed: {path}"
    assert a.tail == b.tail, f"Element tail changed: {path}"
    assert len(a) == len(b), f"Child count changed: {path}"
    a_attrs = dict(a.attrib)
    b_attrs = dict(b.attrib)
    if a.tag == WT:
        a_space = a_attrs.pop(XML_SPACE, None)
        b_space = b_attrs.pop(XML_SPACE, None)
        if a_space != b_space:
            space_attribute_changes.append({"path": path, "before": a_space, "after": b_space})
        if (a.text or "") != (b.text or ""):
            assert path in allowed_text_paths, f"Text changed outside approved targets: {path}"
            text_differences.append({"path": path, "before": a.text or "", "after": b.text or ""})
    else:
        assert (a.text or "") == (b.text or ""), f"Non-text-node content changed: {path}"
    assert a_attrs == b_attrs, f"Attributes changed: {path}"
    for ac, bc in zip(a, b):
        compare(ac, bc)


compare(original_xml, updated_xml)
assert text_differences, "No text changes detected"
assert {d["path"] for d in text_differences} <= allowed_text_paths

original_doc = Document(src)
updated_doc = Document(out)
assert len(original_doc.paragraphs) == len(updated_doc.paragraphs) == 143
assert len(original_doc.tables) == len(updated_doc.tables) == 3
assert len(original_doc.inline_shapes) == len(updated_doc.inline_shapes) == 2
assert len(original_doc.sections) == len(updated_doc.sections) == 1
assert len(original_doc.styles) == len(updated_doc.styles) == 94
assert [p.style.name for p in original_doc.paragraphs] == [p.style.name for p in updated_doc.paragraphs]
assert [len(p.runs) for p in original_doc.paragraphs] == [len(p.runs) for p in updated_doc.paragraphs]
assert [[len(t.rows) for t in original_doc.tables]] == [[len(t.rows) for t in updated_doc.tables]]
assert [[len(r.cells) for t in original_doc.tables for r in t.rows]] == [
    [len(r.cells) for t in updated_doc.tables for r in t.rows]
]

section_fields = [
    "page_width",
    "page_height",
    "top_margin",
    "bottom_margin",
    "left_margin",
    "right_margin",
    "orientation",
    "start_type",
    "header_distance",
    "footer_distance",
]
for a, b in zip(original_doc.sections, updated_doc.sections):
    for field in section_fields:
        assert getattr(a, field) == getattr(b, field), f"Section setting changed: {field}"

all_updated_text = "\n".join(updated_parts["word/document.xml"].decode("utf-8").splitlines())
updated_visible_text = "\n".join(text_of(p) for p in updated_xml.xpath(".//w:p", namespaces=NS))
for obsolete in [
    "React Native",
    "Python or Node.js",
    "Node.js / Python",
    "MongoDB",
    "TensorFlow Lite",
    "Random Forest",
    "backend micro-services",
    "Dart / JavaScript",
    "Firebase/Identity logic",
    "Admin Monitoring Dashboard",
    "Google Maps Roads API (to enhance",
    "real-time location tracking, route compatibility analysis",
]:
    assert obsolete not in updated_visible_text, f"Superseded wording remains: {obsolete}"

for required in [
    "Flutter 3.24+ (Dart 3.5+)",
    "Python 3.12 + FastAPI",
    "PostgreSQL 16",
    "PostGIS 3.4",
    "Gradient Boosting",
    "max(0.2, 1.0 - N_trips/30)",
    "APScheduler 3.x",
    "Brier Score below 0.15",
    "at least 65% route overlap efficiency improvement",
    "300-meter corridor",
    "below 3 km/h for at least 300 seconds",
    "Android SMS Intent fallback",
    "Redis 7.x is limited to ephemeral GPS cursors and API rate limiting",
    "polyline generation",
]:
    assert required in updated_visible_text, f"Required wording absent: {required}"

firebase_lines = sorted({line for line in updated_visible_text.splitlines() if "Firebase" in line})
media_parts = [p for p in unchanged_parts if p["part"].startswith("word/media/")]
report = {
    "task_id": "SMART-RIDE-PROPOSAL-UPDATE",
    "source_sha256": sha(src.read_bytes()),
    "updated_sha256": sha(out.read_bytes()),
    "source_hash_matches_edit_log": sha(src.read_bytes()) == log["source_sha256"],
    "zip_reopen": "PASS",
    "package_part_count": len(original_parts),
    "unchanged_non_document_parts": len(unchanged_parts),
    "unchanged_media_parts": media_parts,
    "body_paragraphs": 143,
    "tables": 3,
    "inline_shapes": 2,
    "sections": 1,
    "styles": 94,
    "authorized_locations": sorted(target_ids),
    "authorized_location_count": len(target_ids),
    "replacement_count": len(log["changes"]),
    "changed_text_nodes": len(text_differences),
    "xml_space_attribute_changes": space_attribute_changes,
    "structural_differences": structural_differences,
    "all_xml_except_text_and_xml_space_preserved": True,
    "all_non_target_text_preserved": True,
    "all_non_document_package_parts_byte_identical": True,
    "semantic_zip_entry_metadata_preserved": True,
    "container_metadata_differences": container_metadata_differences,
    "section_settings_preserved": True,
    "paragraph_styles_and_run_counts_preserved": True,
    "firebase_references_retained": firebase_lines,
    "superseded_terms_absent": True,
    "required_terms_present": True,
}
assert report["source_hash_matches_edit_log"]
(artifact / "validation.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
(artifact / "updated-all-ooxml-text.txt").write_text(updated_visible_text, encoding="utf-8")
print(json.dumps({k: v for k, v in report.items() if k not in {"unchanged_media_parts", "xml_space_attribute_changes", "firebase_references_retained", "authorized_locations"}}, ensure_ascii=False, indent=2))
