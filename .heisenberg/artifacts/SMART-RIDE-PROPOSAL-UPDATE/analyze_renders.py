from pathlib import Path
import json
import fitz
from PIL import Image, ImageDraw

root = Path(r"D:\UBERMENSCH")
artifact = root / ".heisenberg/artifacts/SMART-RIDE-PROPOSAL-UPDATE"
original_pdf_path = artifact / "render-original/original.pdf"
updated_pdf_path = artifact / "render-updated/updated.pdf"
original_dir = artifact / "render-original"
updated_dir = artifact / "render-updated"


def inspect_pdf(path, output_dir):
    pdf = fitz.open(path)
    pages = []
    for index, page in enumerate(pdf):
        image_path = output_dir / f"page-{index + 1:02d}.png"
        if not image_path.exists():
            page.get_pixmap(matrix=fitz.Matrix(1.7, 1.7), alpha=False).save(image_path)
        text = page.get_text()
        outside = []
        for block in page.get_text("dict")["blocks"]:
            if block.get("type") != 0:
                continue
            for line in block.get("lines", []):
                for span in line.get("spans", []):
                    box = fitz.Rect(span["bbox"])
                    if box.x0 < -1 or box.y0 < -1 or box.x1 > page.rect.width + 1 or box.y1 > page.rect.height + 1:
                        outside.append({"text": span["text"], "bbox": list(box)})
        pages.append({
            "page": index + 1,
            "width_points": page.rect.width,
            "height_points": page.rect.height,
            "text_characters": len(text),
            "images": len(page.get_images(full=True)),
            "blank_or_footer_only": len(text.strip()) < 20 and not page.get_images(full=True),
            "text_spans_outside_page": outside,
            "image": str(image_path),
        })
    return pdf, pages


original_pdf, original_pages = inspect_pdf(original_pdf_path, original_dir)
updated_pdf, updated_pages = inspect_pdf(updated_pdf_path, updated_dir)
assert len(original_pdf) == 15
assert all(not p["text_spans_outside_page"] for p in updated_pages)

contact_sheets = []
for start in range(0, len(updated_pages), 4):
    group = updated_pages[start:start + 4]
    thumbs = []
    for page in group:
        image = Image.open(page["image"]).convert("RGB")
        width = 650
        height = round(image.height * width / image.width)
        image = image.resize((width, height), Image.Resampling.LANCZOS)
        canvas = Image.new("RGB", (width, height + 34), "white")
        canvas.paste(image, (0, 34))
        ImageDraw.Draw(canvas).text((12, 10), f"Updated page {page['page']}", fill="black")
        thumbs.append(canvas)
    cell_width = max(i.width for i in thumbs)
    cell_height = max(i.height for i in thumbs)
    sheet = Image.new("RGB", (cell_width * 2, cell_height * 2), "#b8b8b8")
    for i, image in enumerate(thumbs):
        sheet.paste(image, ((i % 2) * cell_width, (i // 2) * cell_height))
    sheet_path = updated_dir / f"contact-{start + 1:02d}-{start + len(group):02d}.jpg"
    sheet.save(sheet_path, quality=90)
    contact_sheets.append(str(sheet_path))

report = {
    "original_pdf": str(original_pdf_path),
    "updated_pdf": str(updated_pdf_path),
    "original_page_count": len(original_pdf),
    "updated_page_count": len(updated_pdf),
    "original_pages": original_pages,
    "updated_pages": updated_pages,
    "updated_page_sizes_match_original": all(
        (p["width_points"], p["height_points"]) == (original_pages[0]["width_points"], original_pages[0]["height_points"])
        for p in updated_pages
    ),
    "updated_text_spans_outside_page": sum(len(p["text_spans_outside_page"]) for p in updated_pages),
    "contact_sheets": contact_sheets,
}
(updated_dir / "pdf-comparison.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps({
    "original_pages": len(original_pdf),
    "updated_pages": len(updated_pdf),
    "original_text_characters": [p["text_characters"] for p in original_pages],
    "updated_text_characters": [p["text_characters"] for p in updated_pages],
    "updated_blank_or_footer_only": [p["page"] for p in updated_pages if p["blank_or_footer_only"]],
    "updated_text_spans_outside_page": report["updated_text_spans_outside_page"],
    "updated_page_sizes_match_original": report["updated_page_sizes_match_original"],
    "contact_sheets": contact_sheets,
}, indent=2))
