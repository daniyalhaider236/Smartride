"""Docx builder helpers for the SmartRide final documentation.

Mirrors the look of the reference FYP report: Letter page, 1in margins,
Times New Roman body, bold TNR headings, centred table/figure captions,
field-driven TOC / list of figures / list of tables.
"""
import os

from docx import Document
from docx.enum.section import WD_ORIENT, WD_SECTION
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor

DIAGRAMS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "diagrams")
USABLE_PORTRAIT = 6.3
USABLE_LANDSCAPE = 9.0
MAX_FIG_HEIGHT = 8.2


def new_document():
    doc = Document()
    sec = doc.sections[0]
    sec.page_width = Inches(8.5)
    sec.page_height = Inches(11)
    for attr in ("top_margin", "bottom_margin", "left_margin", "right_margin"):
        setattr(sec, attr, Inches(1))

    st = doc.styles["Normal"]
    st.font.name = "Times New Roman"
    st.font.size = Pt(12)
    st.element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")
    pf = st.paragraph_format
    pf.line_spacing_rule = WD_LINE_SPACING.ONE_POINT_FIVE
    pf.space_after = Pt(0)
    pf.space_before = Pt(0)

    specs = {
        "Heading 1": (16, 18, 12),
        "Heading 2": (14, 14, 6),
        "Heading 3": (12, 12, 6),
        "Heading 4": (12, 10, 4),
    }
    for name, (size, before, after) in specs.items():
        s = doc.styles[name]
        s.font.name = "Times New Roman"
        s.font.size = Pt(size)
        s.font.bold = True
        s.font.color.rgb = RGBColor(0, 0, 0)
        s.element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")
        s.paragraph_format.space_before = Pt(before)
        s.paragraph_format.space_after = Pt(after)
        s.paragraph_format.line_spacing_rule = WD_LINE_SPACING.SINGLE
        s.paragraph_format.keep_with_next = True

    for name in ("Caption", "FigCaption", "TabCaption"):
        if name in [s.name for s in doc.styles]:
            s = doc.styles[name]
        else:
            s = doc.styles.add_style(name, 1)
        s.font.name = "Times New Roman"
        s.font.size = Pt(10)
        s.font.bold = True
        s.font.italic = False
        s.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
        s.paragraph_format.line_spacing_rule = WD_LINE_SPACING.SINGLE
        s.paragraph_format.space_before = Pt(6)
        s.paragraph_format.space_after = Pt(6)
        s.paragraph_format.keep_with_next = True
    doc.styles["FigCaption"].paragraph_format.keep_with_next = False
    doc.styles["FigCaption"].paragraph_format.keep_with_lines = True

    for name in ("TOCHeading",):
        s = doc.styles.add_style(name, 1)
        s.font.name = "Times New Roman"
        s.font.size = Pt(14)
        s.font.bold = True
        s.paragraph_format.space_before = Pt(12)
        s.paragraph_format.space_after = Pt(12)
        s.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
    return doc


def add_field(paragraph, instruction):
    run = paragraph.add_run()
    fld = OxmlElement("w:fldChar")
    fld.set(qn("w:fldCharType"), "begin")
    run._r.append(fld)
    run2 = paragraph.add_run()
    instr_text = OxmlElement("w:instrText")
    instr_text.set(qn("xml:space"), "preserve")
    instr_text.text = instruction
    run2._r.append(instr_text)
    run3 = paragraph.add_run()
    fld2 = OxmlElement("w:fldChar")
    fld2.set(qn("w:fldCharType"), "separate")
    run3._r.append(fld2)
    run4 = paragraph.add_run("[update fields in Word: Ctrl+A then F9]")
    run5 = paragraph.add_run()
    fld3 = OxmlElement("w:fldChar")
    fld3.set(qn("w:fldCharType"), "end")
    run5._r.append(fld3)
    return paragraph


def heading(doc, level, text):
    p = doc.add_heading(text, level=level)
    return p


def para(doc, text, bold=False, italic=False, align=None, size=None, style=None):
    p = doc.add_paragraph(style=style) if style else doc.add_paragraph()
    r = p.add_run(text)
    r.bold = bold
    r.italic = italic
    if size:
        r.font.size = Pt(size)
    if align == "center":
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    elif align == "justify":
        p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    return p


def bullets(doc, items, numbered=False):
    for it in items:
        p = doc.add_paragraph(style="List Number" if numbered else "List Bullet")
        p.add_run(it)
        p.paragraph_format.line_spacing_rule = WD_LINE_SPACING.ONE_POINT_FIVE
        p.paragraph_format.space_after = Pt(2)


def _set_cell(cell, text, bold=False, size=10):
    cell.text = ""
    p = cell.paragraphs[0]
    p.paragraph_format.line_spacing_rule = WD_LINE_SPACING.SINGLE
    p.paragraph_format.space_after = Pt(2)
    p.paragraph_format.space_before = Pt(2)
    r = p.add_run(text)
    r.bold = bold
    r.font.size = Pt(size)
    r.font.name = "Times New Roman"


def table(doc, caption, headers, rows, widths=None, size=10, first_col_bold=False):
    if caption:
        p = doc.add_paragraph(style="TabCaption")
        p.add_run(caption)
    t = doc.add_table(rows=1, cols=len(headers))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, h in enumerate(headers):
        _set_cell(t.rows[0].cells[i], h, bold=True, size=size)
    for row in rows:
        cells = t.add_row().cells
        for i, val in enumerate(row):
            _set_cell(cells[i], val, bold=(first_col_bold and i == 0), size=size)
    if widths:
        for r in t.rows:
            for i, w in enumerate(widths):
                r.cells[i].width = Inches(w)
    doc.add_paragraph().paragraph_format.space_after = Pt(2)
    return t


def figure(doc, png_name, caption, width=None, landscape=False):
    from PIL import Image
    path = os.path.join(DIAGRAMS, png_name)
    w_px, h_px = Image.open(path).size
    ar = h_px / w_px
    if width is None:
        usable = USABLE_LANDSCAPE if landscape else USABLE_PORTRAIT
        width = min(usable, MAX_FIG_HEIGHT / ar) if ar > 0 else usable
        width = min(width, usable)
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.keep_with_next = True
    p.add_run().add_picture(path, width=Inches(width))
    cp = doc.add_paragraph(style="FigCaption")
    cp.add_run(caption)
    return width


def page_break(doc):
    doc.add_page_break()


def landscape_section(doc):
    sec = doc.add_section(WD_SECTION.NEW_PAGE)
    sec.orientation = WD_ORIENT.LANDSCAPE
    sec.page_width = Inches(11)
    sec.page_height = Inches(8.5)
    for attr in ("top_margin", "bottom_margin", "left_margin", "right_margin"):
        setattr(sec, attr, Inches(1))
    return sec


def portrait_section(doc):
    sec = doc.add_section(WD_SECTION.NEW_PAGE)
    sec.orientation = WD_ORIENT.PORTRAIT
    sec.page_width = Inches(8.5)
    sec.page_height = Inches(11)
    for attr in ("top_margin", "bottom_margin", "left_margin", "right_margin"):
        setattr(sec, attr, Inches(1))
    return sec


def add_page_numbers(doc):
    sec = doc.sections[0]
    footer = sec.footer
    p = footer.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run()
    fld = OxmlElement("w:fldChar")
    fld.set(qn("w:fldCharType"), "begin")
    run._r.append(fld)
    run2 = p.add_run()
    it = OxmlElement("w:instrText")
    it.set(qn("xml:space"), "preserve")
    it.text = " PAGE "
    run2._r.append(it)
    run3 = p.add_run()
    fld2 = OxmlElement("w:fldChar")
    fld2.set(qn("w:fldCharType"), "end")
    run3._r.append(fld2)


def break_before(paragraph):
    paragraph.paragraph_format.page_break_before = True
    return paragraph
