from pathlib import Path
import json
import fitz
import win32com.client

root = Path(r"D:\UBERMENSCH")
artifact = root / ".heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE"
source = root / "SmartRide Proposal Final Version - Updated.docx"
render_dir = artifact / "render-updated"
render_dir.mkdir(exist_ok=True)
pdf_path = render_dir / "updated.pdf"
status_path = render_dir / "existing-word-render-status.log"


def stage(message):
    print(message, flush=True)
    with status_path.open("a", encoding="utf-8") as stream:
        stream.write(message + "\n")


stage("Attaching to existing Word instance")
word = win32com.client.GetObject(None, "Word.Application")
stage("Attached; user Word instance will remain open")
doc = None
try:
    doc = word.Documents.Open(
        str(source),
        ConfirmConversions=False,
        ReadOnly=True,
        AddToRecentFiles=False,
        Visible=False,
    )
    stage("Updated DOCX opened read-only")
    doc.ExportAsFixedFormat(
        str(pdf_path),
        ExportFormat=17,
        OpenAfterExport=False,
        OptimizeFor=0,
        Range=0,
    )
    stage("PDF export completed")
finally:
    if doc is not None:
        doc.Close(SaveChanges=0)
        stage("Only the updated DOCX was closed, without saving")

pdf = fitz.open(pdf_path)
pages = []
for index, page in enumerate(pdf):
    image_path = render_dir / f"page-{index + 1:02d}.png"
    page.get_pixmap(matrix=fitz.Matrix(1.7, 1.7), alpha=False).save(image_path)
    pages.append({
        "page": index + 1,
        "width_points": page.rect.width,
        "height_points": page.rect.height,
        "text_characters": len(page.get_text()),
        "image": str(image_path),
    })
result = {
    "renderer": "Microsoft Word ExportAsFixedFormat via existing instance",
    "docx": str(source),
    "pdf": str(pdf_path),
    "pdf_page_count": len(pdf),
    "pages": pages,
    "user_word_instance_left_open": True,
}
(render_dir / "render-report.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
print(json.dumps({"pdf": str(pdf_path), "pages": len(pdf)}, indent=2), flush=True)
