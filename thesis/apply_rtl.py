# One-time RTL pass for thesis docx: word-mcp-live cannot set paragraph
# direction (w:bidi) or complex-script fonts (w:cs/szCs); this does.
# Idempotent: rerun freely after any MCP editing round. Word must be closed.
import sys
from docx import Document
from docx.oxml.ns import qn
from docx.oxml import OxmlElement


def mk(tag):
    return OxmlElement(tag)


def insert_before_any(parent, el, tags):
    for t in tags:
        after = parent.find(qn(t))
        if after is not None:
            after.addprevious(el)
            return
    parent.append(el)


def set_bidi(pPr):
    if pPr.find(qn("w:bidi")) is None:
        insert_before_any(pPr, mk("w:bidi"), ("w:jc", "w:rPr", "w:sectPr"))


path = sys.argv[1]
doc = Document(path)

doc.core_properties.author = "فيديل اسرائيل، بيير نصر، هاشم"

for s in doc.sections:
    if s._sectPr.find(qn("w:bidi")) is None:
        insert_before_any(s._sectPr, mk("w:bidi"), ("w:rtlGutter", "w:docGrid", "w:printerSettings"))

normal = doc.styles["Normal"].element.get_or_add_rPr()
rf = normal.find(qn("w:rFonts")) or insert_before_any(normal, mk("w:rFonts"), ("w:b",)) or normal.find(qn("w:rFonts"))
if rf is None:
    rf = mk("w:rFonts")
    normal.insert(0, rf)
rf.set(qn("w:cs"), "Simplified Arabic")

for p in doc.paragraphs:
    set_bidi(p._p.get_or_add_pPr())
    for r in p.runs:
        rPr = r._r.get_or_add_rPr()
        if rPr.find(qn("w:rtl")) is None:
            insert_before_any(rPr, mk("w:rtl"), ("w:lang",))
        rfonts = rPr.find(qn("w:rFonts"))
        ascii_font = rfonts.get(qn("w:ascii")) if rfonts is not None else None
        if rfonts is None:
            rfonts = mk("w:rFonts")
            rPr.insert(0, rfonts)
        rfonts.set(qn("w:cs"), ascii_font or "Simplified Arabic")
        sz = rPr.find(qn("w:sz"))
        if sz is not None and rPr.find(qn("w:szCs")) is None:
            szcs = mk("w:szCs")
            szcs.set(qn("w:val"), sz.get(qn("w:val")))
            sz.addnext(szcs)

doc.save(path)
print("rtl applied to", path)
