from pathlib import Path
import json
import sys
import fitz
import win32com.client

root = Path(r"D:\UBERMENSCH")
artifact = root / ".heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE"
control = len(sys.argv) > 1 and sys.argv[1] == "original"
source = root / ("SmartRide (Final Version).docx" if control else "SmartRide Proposal Final Version - Updated.docx")
render_dir = artifact / ("render-word-control" if control else "render-updated")
render_dir.mkdir(exist_ok=True)
pdf_path = render_dir / ("original-control.pdf" if control else "updated.pdf")
status_path = render_dir / "render-status.log"


def stage(message):
    print(message, flush=True)
    with status_path.open("a", encoding="utf-8") as stream:
        stream.write(message + "\n")


stage("Starting isolated Word automation")
word = win32com.client.DispatchEx("Word.Application")
word.Visible = False
word.DisplayAlerts = 0
word.AutomationSecurity = 3
stage("Word automation started")
doc = None
try:
    doc = word.Documents.Open(
        str(source),
        ConfirmConversions=False,
        ReadOnly=True,
        AddToRecentFiles=False,
        Visible=False,
    )
    stage("DOCX opened read-only")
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
        stage("DOCX closed without saving")
    word.Quit()
    stage("Word automation closed")

pdf = fitz.open(pdf_path)
pages = []
for index, page in enumerate(pdf):
    pix = page.get_pixmap(matrix=fitz.Matrix(1.7, 1.7), alpha=False)
    image_path = render_dir / f"page-{index + 1:02d}.png"
    pix.save(image_path)
    pages.append({
        "page": index + 1,
        "width_points": page.rect.width,
        "height_points": page.rect.height,
        "text_characters": len(page.get_text()),
        "image": str(image_path),
    })
result = {
    "renderer": "Microsoft Word COM ExportAsFixedFormat",
    "docx": str(source),
    "pdf": str(pdf_path),
    "pdf_page_count": len(pdf),
    "pages": pages,
}
(render_dir / "render-report.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
print(json.dumps({"pdf": str(pdf_path), "pages": len(pdf), "page_text_characters": [p["text_characters"] for p in pages]}, indent=2))
