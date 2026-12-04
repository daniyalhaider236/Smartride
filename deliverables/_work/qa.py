"""QA pass over the built docx: numbering, IDs, traceability, forbidden wording."""
import re
import sys
import zipfile
from xml.etree import ElementTree as ET

W = '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'
PATH = sys.argv[1] if len(sys.argv) > 1 else "../SmartRide_Final_Documentation.docx"

root = ET.fromstring(zipfile.ZipFile(PATH).read("word/document.xml"))
body = root.find(W + "body")

paras = []
for p in body.iter(W + "p"):
    style = ""
    pPr = p.find(W + "pPr")
    if pPr is not None:
        ps = pPr.find(W + "pStyle")
        if ps is not None:
            style = ps.get(W + "val")
    text = "".join(t.text or "" for t in p.iter(W + "t"))
    paras.append((style, text))

errors, warnings = [], []

# 1. heading structure
heads = [(s, t) for s, t in paras if s in ("Heading1", "Heading2", "Heading3", "Heading4",
                                           "Heading 1", "Heading 2", "Heading 3", "Heading 4")]
h1 = [t for s, t in heads if s in ("Heading1", "Heading 1")]
print("== H1 sequence ==")
for t in h1:
    print("  ", t)

# 2. numbered heading continuity per chapter
cur_ch = None
seen2, seen3 = {}, {}
for s, t in heads:
    if s in ("Heading1", "Heading 1"):
        m = re.match(r"Chapter (\d+)\.", t) or re.match(r"(Appendix [A-Z])", t)
        cur_ch = m.group(1) if m else t
        seen2, seen3 = {}, {}
        continue
    if s in ("Heading2", "Heading 2"):
        m = re.match(r"(\d+)\.(\d+)\s", t)
        if m:
            key = (m.group(1), int(m.group(2)))
            if cur_ch and m.group(1) != str(cur_ch):
                errors.append(f"H2 chapter mismatch: '{t}' under '{cur_ch}'")
            exp = seen2.get(m.group(1), 0) + 1
            if int(m.group(2)) != exp:
                errors.append(f"H2 numbering gap/dup: '{t}' expected {m.group(1)}.{exp}")
            seen2[m.group(1)] = int(m.group(2))
            seen3 = {}
    if s in ("Heading3", "Heading 3"):
        m = re.match(r"(\d+)\.(\d+)\.(\d+)\s", t)
        if m:
            exp = seen3.get((m.group(1), m.group(2)), 0) + 1
            if int(m.group(3)) != exp:
                errors.append(f"H3 numbering gap/dup: '{t}' expected {m.group(1)}.{m.group(2)}.{exp}")
            seen3[(m.group(1), m.group(2))] = int(m.group(3))

# 3. figure / table caption numbering
fig_nums, tab_nums = {}, {}
cur_sec = None
for s, t in heads:
    if s in ("Heading2", "Heading 2"):
        cur_sec = t
for s, t in paras:
    if s not in ("FigCaption", "TabCaption"):
        continue
    m = re.match(r"Figure (\d+)\.(\d+)\.(\d+)\s", t)
    if m:
        key = (m.group(1), m.group(2))
        exp = fig_nums.get(key, 0) + 1
        if int(m.group(3)) != exp:
            errors.append(f"Figure caption out of sequence: '{t}' expected {key[0]}.{key[1]}.{exp}")
        fig_nums[key] = int(m.group(3))
    m = re.match(r"Table (\d+)\.(\d+)\.(\d+)\s", t)
    if m:
        key = (m.group(1), m.group(2))
        exp = tab_nums.get(key, 0) + 1
        if int(m.group(3)) != exp:
            errors.append(f"Table caption out of sequence: '{t}' expected {key[0]}.{key[1]}.{exp}")
        tab_nums[key] = int(m.group(3))

# 4. ID consistency
full = "\n".join(t for _, t in paras)
fr_ids = sorted(set(re.findall(r"FR\d{2}-\d{2}", full)))
uc_ids = sorted(set(re.findall(r"\bUC\d{2}\b", full)))
tc_ids = sorted(set(re.findall(r"\bTC-\d{2}\b", full)))
print("== IDs ==", len(fr_ids), "FR,", len(uc_ids), "UC,", len(tc_ids), "TC")
for i in range(1, 15):
    gid = f"FR{i:02d}"
    members = [f for f in fr_ids if f.startswith(gid + "-")]
    if not members:
        errors.append(f"missing FR group {gid}")
    if f"UC{i:02d}" not in uc_ids:
        errors.append(f"missing UC{i:02d}")
    if f"TC-{i:02d}" not in tc_ids:
        errors.append(f"missing TC-{i:02d}")
    # traceability: matrix rows must carry the matching UC / figures / TC
    for m in members:
        found = False
        for tbl in body.iter(W + "tbl"):
            trs = tbl.findall(W + "tr")
            if not trs:
                continue
            hdr = " | ".join("".join(t.text or "" for t in tc.iter(W + "t")) for tc in trs[0].findall(W + "tc"))
            if "Use case" not in hdr or "Test case" not in hdr:
                continue
            for tr in trs[1:]:
                rowtxt = " | ".join("".join(t.text or "" for t in tc.iter(W + "t")) for tc in tr.findall(W + "tc"))
                if rowtxt.startswith(m):
                    found = True
                    want = [f"UC{i:02d}", f"Fig 3.2.{i + 1}", f"Fig 3.3.{i}", f"TC-{i:02d}", "Planned"]
                    for wv in want:
                        if wv not in rowtxt:
                            errors.append(f"matrix row for {m} missing '{wv}': {rowtxt[:100]}")
        if not found:
            errors.append(f"no traceability matrix row for {m}")

# 5. forbidden wording from the reference domain
for bad in [r"MQL5", r"MetaTrader", r"backtest", r"\btrading\b", r"\bLLM\b", r"\bWine\b",
            r"strategy input", r"prompt builder", r"\.ex5", r"\bForex\b"]:
    hits = [t for _, t in paras if re.search(bad, t, re.I)]
    if hits:
        errors.append(f"forbidden wording '{bad}' in {len(hits)} paragraph(s): {hits[0][:80]}")

# 6. status discipline
if re.search(r"\bImplemented\b", full):
    errors.append("found 'Implemented' marking")
for bad in ["Pass/Fail\", \"Pass", '"Pass"']:
    if bad in full:
        errors.append(f"found premature Pass: {bad}")
if "Executed by" in full:
    pass
m = re.search(r"Executed by", full)
# ensure blank execution fields: check table cells via raw xml text pairs
cells = [ "".join(t.text or "" for t in tc.iter(W+'t')) for tc in body.iter(W+'tc') ]
for label in ["Executed by", "Execution Date", "Actual Result"]:
    idxs = [i for i, c in enumerate(cells) if c.strip() == label]
    for i in idxs:
        if i + 1 < len(cells) and cells[i + 1].strip() != "":
            errors.append(f"{label} not blank: '{cells[i+1][:40]}'")
pf = [cells[i + 1] for i, c in enumerate(cells) if c.strip() == "Pass/Fail" and i + 1 < len(cells)]
if pf and any(v.strip() not in ("Pending", "") for v in pf):
    errors.append(f"Pass/Fail values not all Pending: {set(pf)}")

# 7. TBD markers present where required
if "[TBD - source needed]" not in full:
    warnings.append("no TBD markers found")

print("\n== figure caption keys ==", sorted(fig_nums.items()))
print("== table caption keys ==", sorted(tab_nums.items()))
print("\n== ERRORS ==", len(errors))
for e in errors:
    print("  E:", e)
print("== WARNINGS ==", len(warnings))
for w in warnings:
    print("  W:", w)
sys.exit(1 if errors else 0)
