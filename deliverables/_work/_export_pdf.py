"""Update TOC/LOF/LOT fields in Word and export PDF.

Updating the main TOC inserts hundreds of HYPERLINK/PAGEREF fields, which shifts
field indices; therefore the three top-level TOC fields are re-located by their
instruction text on every pass instead of being addressed by index once.
"""
import os

import pythoncom
import win32com.client

pythoncom.CoInitialize()
src = os.path.abspath("../SmartRide_Final_Documentation.docx")
pdf = os.path.abspath("../SmartRide_Final_Documentation.pdf")
word = win32com.client.Dispatch("Word.Application")
word.Visible = False
try:
    doc = word.Documents.Open(src)
    for _pass in range(3):
        idx = 1
        targets = []
        while idx <= doc.Fields.Count:
            try:
                code = doc.Fields(idx).Code.Text.strip()
            except Exception:
                code = ""
            if code.startswith("TOC"):
                targets.append(idx)
            idx += 1
        for i in targets:
            try:
                doc.Fields(i).Update()
            except Exception as e:
                print("update fail", i, e)
    doc.Save()
    doc.ExportAsFixedFormat(pdf, 17)
    print("pages:", doc.ComputeStatistics(2))
    doc.Close(False)
finally:
    word.Quit()
print("pdf:", os.path.exists(pdf))
