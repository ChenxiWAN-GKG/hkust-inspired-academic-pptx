#!/usr/bin/env python3
"""Build a flagship 13-slide figure-first universal academic PPTX template (Final Polished).

Upgrades included:
1. Single-object visual placeholders: label text lives directly inside the placeholder
   rectangle's own text_frame (one click + Delete removes the placeholder cleanly).
2. Native OpenXML automatic slide number field (<a:fld type="slidenum">) in footer —
   automatically renumbers when slides are duplicated, inserted, or reordered.
3. Canonical academic citation styling demonstrated on Slides 04 and 05.
4. Zero external image dependencies, zero school trademark assets (safe for public GitHub!).
"""

from pathlib import Path
from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE, MSO_CONNECTOR
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.oxml.ns import qn
from pptx.oxml.xmlchemy import OxmlElement
from pptx.util import Inches, Pt

OUT_PATH = Path(__file__).resolve().parent.parent / "template" / "HKUST_Inspired_Academic_Template.pptx"

# Brand Chrome (Cover, Section Break, Closing Panel & Chrome ONLY)
HKUST_BLUE  = RGBColor(0x00, 0x33, 0x66)
HKUST_GOLD  = RGBColor(0xB8, 0x86, 0x0B)
HKUST_GOLDL = RGBColor(0xE0, 0xB4, 0x4C)

# Editorial Scientific Content Palette
PAPER       = RGBColor(0xFA, 0xFA, 0xF8)
WHITE       = RGBColor(0xFF, 0xFF, 0xFF)
MATTE       = RGBColor(0xF3, 0xF5, 0xF7)
INK         = RGBColor(0x1E, 0x24, 0x2B)
MUTED       = RGBColor(0x55, 0x60, 0x6E)
FAINT       = RGBColor(0x8B, 0x95, 0xA1)
BORDER      = RGBColor(0xDD, 0xE1, 0xE6)

TEAL        = RGBColor(0x2C, 0x6E, 0x7F)
TEAL_PALE   = RGBColor(0xEE, 0xF5, 0xF7)
SAGE        = RGBColor(0x2F, 0x7D, 0x5B)
CORAL       = RGBColor(0xC2, 0x59, 0x3F)
CORAL_PALE  = RGBColor(0xFB, 0xF1, 0xEE)
INDIGO      = RGBColor(0x4E, 0x5D, 0x94)

FONT_SANS   = "Helvetica Neue"
FONT_MONO   = "Menlo"


def set_bg(slide, color):
    fill = slide.background.fill
    fill.solid()
    fill.fore_color.rgb = color


def set_cell_border(cell, side, color_hex=None, width_pt=0.75):
    tcPr = cell._tc.get_or_add_tcPr()
    tag = f"a:ln{side}"
    existing = tcPr.find(qn(tag))
    if existing is not None:
        tcPr.remove(existing)
    ln = OxmlElement(tag)
    if color_hex is None:
        ln.append(OxmlElement("a:noFill"))
    else:
        ln.set("w", str(int(width_pt * 12700)))
        ln.set("cap", "flat")
        ln.set("cmpd", "sng")
        ln.set("algn", "ctr")
        sf = OxmlElement("a:solidFill")
        clr = OxmlElement("a:srgbClr")
        clr.set("val", color_hex)
        sf.append(clr)
        ln.append(sf)
    tcPr.append(ln)


def set_cell_margins(cell, l=0.10, r=0.10, t=0.07, b=0.07):
    cell.margin_left = Inches(l)
    cell.margin_right = Inches(r)
    cell.margin_top = Inches(t)
    cell.margin_bottom = Inches(b)


def add_rect(slide, x, y, w, h, fill=None, line=None, line_pt=0.9, dashed=False):
    sh = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(x), Inches(y), Inches(w), Inches(h))
    if fill is not None:
        sh.fill.solid()
        sh.fill.fore_color.rgb = fill
    else:
        sh.fill.background()
    if line is not None:
        sh.line.color.rgb = line
        sh.line.width = Pt(line_pt)
        if dashed:
            ln = sh.line._get_or_add_ln()
            prstDash = OxmlElement("a:prstDash")
            prstDash.set("val", "dash")
            ln.append(prstDash)
    else:
        sh.line.fill.background()
    sh.shadow.inherit = False
    return sh


def add_line(slide, x1, y1, x2, y2, color=BORDER, pt=0.9):
    conn = slide.shapes.add_connector(
        MSO_CONNECTOR.STRAIGHT, Inches(x1), Inches(y1), Inches(x2), Inches(y2)
    )
    conn.line.color.rgb = color
    conn.line.width = Pt(pt)
    conn.shadow.inherit = False
    return conn


def add_text(
    slide, x, y, w, h, text,
    size=14, bold=False, italic=False, color=INK,
    font=FONT_SANS, align=PP_ALIGN.LEFT, valign=MSO_ANCHOR.TOP,
    line_spacing=1.24, space_after=0
):
    tb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = valign
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    for idx, line in enumerate(text.split("\n")):
        p = tf.paragraphs[0] if idx == 0 else tf.add_paragraph()
        p.alignment = align
        p.line_spacing = line_spacing
        if space_after:
            p.space_after = Pt(space_after)
        r = p.add_run()
        r.text = line
        r.font.name = font
        r.font.size = Pt(size)
        r.font.bold = bold
        r.font.italic = italic
        r.font.color.rgb = color
    return tb


def add_bullets(
    slide, x, y, w, h, items,
    size=13.2, bullet_color=TEAL, space_after=11, line_spacing=1.26
):
    tb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    for idx, (lead, body) in enumerate(items):
        p = tf.paragraphs[0] if idx == 0 else tf.add_paragraph()
        p.line_spacing = line_spacing
        p.space_after = Pt(space_after)

        rb = p.add_run()
        rb.text = "▪  "
        rb.font.name = FONT_SANS
        rb.font.size = Pt(size - 2)
        rb.font.color.rgb = bullet_color

        if lead:
            rl = p.add_run()
            rl.text = lead + " "
            rl.font.name = FONT_SANS
            rl.font.size = Pt(size)
            rl.font.bold = True
            rl.font.color.rgb = INK

        rt = p.add_run()
        rt.text = body
        rt.font.name = FONT_SANS
        rt.font.size = Pt(size)
        rt.font.color.rgb = MUTED
    return tb


def add_visual_slot(slide, x, y, w, h, label="Insert Figure / Visual", dark=False):
    """Single-object visual placeholder: text lives inside the rectangle itself (one-click Delete!)."""
    if dark:
        sh = add_rect(slide, x, y, w, h, fill=RGBColor(0x09, 0x3D, 0x72),
                      line=RGBColor(0x36, 0x67, 0x96), line_pt=0.9, dashed=True)
        fg = RGBColor(0x9C, 0xC4, 0xDF)
    else:
        sh = add_rect(slide, x, y, w, h, fill=MATTE)
        fg = FAINT

    tf = sh.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = MSO_ANCHOR.MIDDLE
    tf.margin_left = Inches(0.25)
    tf.margin_right = Inches(0.25)
    tf.margin_top = Inches(0.15)
    tf.margin_bottom = Inches(0.15)

    for idx, line in enumerate(label.split("\n")):
        p = tf.paragraphs[0] if idx == 0 else tf.add_paragraph()
        p.alignment = PP_ALIGN.CENTER
        p.line_spacing = 1.35
        r = p.add_run()
        r.text = line
        r.font.name = FONT_MONO
        r.font.size = Pt(11.5)
        r.font.italic = True
        r.font.color.rgb = fg
    return sh


def add_auto_slide_number(slide, x, y, w, h, fallback_num):
    """Add a native OpenXML <a:fld type='slidenum'> auto-updating page number."""
    tb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    p = tf.paragraphs[0]
    p.alignment = PP_ALIGN.RIGHT

    fld = OxmlElement("a:fld")
    fld.set("id", "{B6F15528-F159-4107-2D45-1F7F1B681F01}")
    fld.set("type", "slidenum")

    rPr = OxmlElement("a:rPr")
    rPr.set("lang", "en-US")
    rPr.set("sz", "950")
    rPr.set("b", "1")
    rPr.set("smtClean", "0")

    solidFill = OxmlElement("a:solidFill")
    srgbClr = OxmlElement("a:srgbClr")
    srgbClr.set("val", "003366")
    solidFill.append(srgbClr)
    rPr.append(solidFill)

    latin = OxmlElement("a:latin")
    latin.set("typeface", FONT_MONO)
    rPr.append(latin)

    fld.append(rPr)

    t = OxmlElement("a:t")
    t.text = str(fallback_num)
    fld.append(t)

    p._p.append(fld)
    return tb


def add_chrome(slide, kicker, title, slide_num, citation=None):
    set_bg(slide, PAPER)
    add_rect(slide, 0.62, 0.34, 0.34, 0.04, fill=HKUST_BLUE)
    add_text(slide, 1.06, 0.28, 8.5, 0.24, kicker.upper(),
             size=9.6, bold=True, color=HKUST_GOLD, font=FONT_MONO)
    add_text(slide, 0.62, 0.58, 12.1, 0.48, title,
             size=23.5, bold=True, color=INK, font=FONT_SANS)
    add_line(slide, 0.62, 1.15, 12.71, 1.15, color=BORDER, pt=0.9)

    add_line(slide, 0.62, 7.06, 12.71, 7.06, color=BORDER, pt=0.6)
    add_rect(slide, 0.62, 7.05, 0.48, 0.03, fill=HKUST_GOLD)
    add_text(slide, 0.62, 7.12, 5.2, 0.26,
             "Presentation Title  ·  Author / Institution",
             size=9.5, color=FAINT, font=FONT_SANS)

    if citation:
        add_text(slide, 5.85, 7.12, 5.75, 0.26, citation,
                 size=8.8, italic=True, color=FAINT, font=FONT_SANS, align=PP_ALIGN.RIGHT)

    add_auto_slide_number(slide, 11.75, 7.12, 0.96, 0.26, slide_num)


def build_flagship_template():
    prs = Presentation()
    prs.slide_width = Inches(13.333)
    prs.slide_height = Inches(7.500)
    blank = prs.slide_layouts[6]

    # =========================================================================
    # SLIDE 1: COVER — HKUST Classic Blue + Gold Bar + Single-Click Visual Slot
    # =========================================================================
    s1 = prs.slides.add_slide(blank)
    set_bg(s1, HKUST_BLUE)

    add_rect(s1, 0.72, 1.42, 0.08, 4.55, fill=HKUST_GOLDL)

    add_text(s1, 1.06, 1.45, 7.2, 0.28,
             "INSTITUTION  ·  CONFERENCE / SEMINAR",
             size=10.6, bold=True, color=HKUST_GOLDL, font=FONT_MONO)

    add_text(s1, 1.06, 1.98, 7.2, 1.90,
             "Presentation Title\nGoes Here",
             size=44.0, bold=True, color=WHITE, line_spacing=1.08)

    add_text(s1, 1.06, 3.96, 7.0, 1.02,
             "Optional subtitle introducing the core theme\nor research contribution",
             size=18.2, color=RGBColor(0xC7, 0xDB, 0xEE), line_spacing=1.35)

    add_line(s1, 1.06, 5.26, 7.20, 5.26, color=RGBColor(0x2B, 0x5B, 0x8A), pt=0.9)

    add_text(s1, 1.06, 5.48, 7.1, 0.65,
             "Author Name  ·  Department / Institution\nLocation  ·  Month Year",
             size=13.0, color=RGBColor(0x9C, 0xBC, 0xD8), line_spacing=1.45)

    add_visual_slot(s1, 8.55, 1.12, 4.20, 5.20,
                    "Optional Cover Graphic\n(Click once & press Delete to remove)",
                    dark=True)

    # =========================================================================
    # SLIDE 2: CONTENTS
    # =========================================================================
    s2 = prs.slides.add_slide(blank)
    add_chrome(s2, "Overview", "Contents", 2)

    sections = [
        ("01", "Background & Motivation", "Context, central question, and objectives", TEAL),
        ("02", "Approach & Framework", "Methodology, design, or theoretical foundation", INDIGO),
        ("03", "Key Results", "Main findings, comparisons, and analysis", CORAL),
        ("04", "Discussion & Conclusion", "Implications, limitations, and future outlook", SAGE),
    ]
    sy = 1.62
    for num, title, sub, col in sections:
        add_rect(s2, 0.62, sy, 12.09, 1.08, fill=WHITE, line=BORDER, line_pt=0.9)
        add_rect(s2, 0.62, sy, 0.07, 1.08, fill=col)
        add_text(s2, 0.96, sy, 0.85, 1.08, num, size=24.0, bold=True, color=col,
                 font=FONT_MONO, valign=MSO_ANCHOR.MIDDLE)
        add_text(s2, 1.96, sy + 0.16, 10.2, 0.38, title, size=17.5, bold=True, color=INK)
        add_text(s2, 1.96, sy + 0.58, 10.2, 0.34, sub, size=13.0, color=MUTED)
        sy += 1.32

    # =========================================================================
    # SLIDE 3: SECTION BREAK
    # =========================================================================
    s3 = prs.slides.add_slide(blank)
    set_bg(s3, HKUST_BLUE)

    add_text(s3, 0.96, 2.25, 1.9, 1.25, "01",
             size=68.0, bold=True, color=HKUST_GOLDL, font=FONT_MONO)
    add_rect(s3, 2.98, 2.38, 0.05, 2.45, fill=RGBColor(0x2B, 0x5B, 0x8A))

    add_text(s3, 3.48, 2.40, 8.8, 0.28, "SECTION",
             size=10.5, bold=True, color=HKUST_GOLDL, font=FONT_MONO)
    add_text(s3, 3.48, 2.82, 8.8, 1.00, "Section Title",
             size=42.0, bold=True, color=WHITE)
    add_text(s3, 3.48, 3.92, 8.5, 0.85,
             "Concise one-line transition framing the topic of this section.",
             size=17.5, color=RGBColor(0xC7, 0xDB, 0xEE), line_spacing=1.35)

    # =========================================================================
    # SLIDE 4: VISUAL LAYOUT A — TEXT LEFT + VISUAL RIGHT + CITATION EXAMPLE
    # =========================================================================
    s4 = prs.slides.add_slide(blank)
    add_chrome(s4, "Visual Layout A", "Text & Figure Split (Standard Narrative Slide)", 4,
               citation="Ref: Author et al., Nature 2025, 630, 123–129.")

    add_rect(s4, 0.62, 1.44, 4.92, 3.96, fill=WHITE, line=BORDER, line_pt=0.9)
    add_rect(s4, 0.62, 1.44, 4.92, 0.06, fill=TEAL)
    add_text(s4, 0.88, 1.68, 4.40, 0.36, "Main Points", size=16.5, bold=True, color=INK)
    add_bullets(s4, 0.88, 2.18, 4.40, 3.00, [
        ("Key point 1:", "Concise observation explaining the visual on the right."),
        ("Key point 2:", "Supporting evidence, mechanism, or quantitative metric."),
        ("Key point 3:", "Broader context or comparison with prior work."),
    ], size=13.2, bullet_color=TEAL, space_after=14)

    add_rect(s4, 0.62, 5.62, 4.92, 1.18, fill=TEAL_PALE, line=TEAL, line_pt=0.8)
    add_text(s4, 0.88, 5.74, 4.40, 0.22, "KEY TAKEAWAY", size=9.4, bold=True, color=TEAL, font=FONT_MONO)
    add_text(s4, 0.88, 6.02, 4.40, 0.66, "One clear sentence summarizing what the audience should remember.",
             size=12.4, color=INK, line_spacing=1.24)

    add_rect(s4, 5.82, 1.44, 6.89, 5.36, fill=WHITE, line=BORDER, line_pt=0.9)
    add_visual_slot(s4, 6.04, 1.66, 6.45, 4.92, "Figure / Chart / Image\n(Click once & Delete to replace)")

    # =========================================================================
    # SLIDE 5: VISUAL LAYOUT B — HERO DATA PLOT + 2 CALLOUTS + TAKEAWAY BAR
    # =========================================================================
    s5 = prs.slides.add_slide(blank)
    add_chrome(s5, "Visual Layout B", "Hero Data Plot + Two Side Callouts + Bottom Takeaway", 5,
               citation="Source: Dataset / Method citation (optional)")

    add_rect(s5, 0.62, 1.42, 8.38, 4.30, fill=WHITE, line=BORDER, line_pt=0.9)
    add_visual_slot(s5, 0.84, 1.64, 7.94, 3.86,
                    "Hero Data Chart / Multi-Panel Plot\n(~2 : 1 ratio, 300 DPI · Click once & Delete)")

    add_rect(s5, 9.26, 1.42, 3.45, 2.02, fill=WHITE, line=BORDER, line_pt=0.9)
    add_rect(s5, 9.26, 1.42, 0.07, 2.02, fill=TEAL)
    add_text(s5, 9.52, 1.60, 3.00, 0.24, "PRIMARY OBSERVATION", size=9.6, bold=True, color=TEAL, font=FONT_MONO)
    add_text(s5, 9.52, 1.94, 3.00, 1.32,
             "Headline quantitative result shown in the plot.\n\nCite exact range, error bar, or sample size.",
             size=12.4, color=MUTED, line_spacing=1.28)

    add_rect(s5, 9.26, 3.70, 3.45, 2.02, fill=CORAL_PALE, line=CORAL, line_pt=0.9)
    add_text(s5, 9.52, 3.88, 3.00, 0.24, "KEY INSIGHT", size=9.6, bold=True, color=CORAL, font=FONT_MONO)
    add_text(s5, 9.52, 4.22, 3.00, 1.32,
             "Highlight the single most unexpected or decisive conclusion drawn from this figure.",
             size=12.4, color=INK, line_spacing=1.28)

    add_rect(s5, 0.62, 5.96, 12.09, 0.84, fill=WHITE, line=TEAL, line_pt=1.0)
    add_text(s5, 0.88, 6.04, 11.55, 0.68,
             "Bottom-line impact: One crisp sentence translating the chart above into clear broader significance.",
             size=13.0, color=INK, valign=MSO_ANCHOR.MIDDLE, line_spacing=1.24)

    # =========================================================================
    # SLIDE 6: VISUAL LAYOUT C — HERO DIAGRAM LEFT + 3 GROUPED CARDS RIGHT
    # =========================================================================
    s6 = prs.slides.add_slide(blank)
    add_chrome(s6, "Visual Layout C", "Visual Synthesis (Venn / Mechanism / Map) + Three-Part Breakdown", 6)

    add_rect(s6, 0.62, 1.40, 8.65, 5.42, fill=WHITE, line=BORDER, line_pt=0.9)
    add_visual_slot(s6, 0.84, 1.62, 8.21, 4.98,
                    "Synthesis Visual  ·  Venn Diagram  ·  Mechanism Schematic\n(~1.65 : 1 ratio, 300 DPI · Click once & Delete)")

    add_text(s6, 9.52, 1.40, 3.20, 0.28, "THREE KEY THEMES",
             size=9.8, bold=True, color=CORAL, font=FONT_MONO)

    groups = [
        ("1. First Theme", "Concise 2–3 line interpretation of the first highlighted region or mechanism.", CORAL),
        ("2. Second Theme", "Concise 2–3 line interpretation of the second group, gap, or interaction.", INDIGO),
        ("3. Third Theme", "Concise 2–3 line interpretation of the third practical or scientific dimension.", TEAL),
    ]
    gy = 1.78
    for gtitle, gbody, gcol in groups:
        add_rect(s6, 9.52, gy, 3.19, 1.56, fill=WHITE, line=BORDER, line_pt=0.9)
        add_rect(s6, 9.52, gy, 0.06, 1.56, fill=gcol)
        add_text(s6, 9.74, gy + 0.14, 2.82, 0.28, gtitle, size=12.8, bold=True, color=gcol)
        add_text(s6, 9.74, gy + 0.48, 2.82, 0.96, gbody, size=11.4, color=MUTED, line_spacing=1.24)
        gy += 1.74

    # =========================================================================
    # SLIDE 7: VISUAL LAYOUT D — FULL-WIDTH FIGURE + BOTTOM CAPTION BAR
    # =========================================================================
    s7 = prs.slides.add_slide(blank)
    add_chrome(s7, "Visual Layout D", "Full-Width Figure, Panorama, or Equation", 7)

    add_rect(s7, 0.62, 1.42, 12.09, 4.38, fill=WHITE, line=BORDER, line_pt=0.9)
    add_visual_slot(s7, 0.84, 1.64, 11.65, 3.94,
                    "Wide Visual Canvas  ·  Spectrum  ·  Architecture  ·  Derivation\n(Click once & Delete to replace)")

    add_rect(s7, 0.62, 6.00, 12.09, 0.80, fill=WHITE, line=TEAL, line_pt=1.0)
    add_text(s7, 0.88, 6.08, 11.55, 0.64,
             "Summary caption: One concise sentence stating the main conclusion from the figure above.",
             size=13.2, color=INK, valign=MSO_ANCHOR.MIDDLE)

    # =========================================================================
    # SLIDE 8: VISUAL LAYOUT E — DUAL SIDE-BY-SIDE FIGURES + COMPARISON
    # =========================================================================
    s8 = prs.slides.add_slide(blank)
    add_chrome(s8, "Visual Layout E", "Side-by-Side Visual Comparison (Figure A vs. Figure B)", 8)

    add_rect(s8, 0.62, 1.44, 5.88, 5.36, fill=WHITE, line=BORDER, line_pt=0.9)
    add_rect(s8, 0.62, 1.44, 5.88, 0.06, fill=TEAL)
    add_text(s8, 0.90, 1.66, 5.30, 0.24, "PANEL A", size=9.6, bold=True, color=TEAL, font=FONT_MONO)
    add_text(s8, 0.90, 1.94, 5.30, 0.36, "First Plot or Case", size=18.5, bold=True, color=INK)
    add_visual_slot(s8, 0.90, 2.44, 5.32, 2.30, "Figure / Plot A (~2.3 : 1)\nClick once & Delete")
    add_bullets(s8, 0.90, 4.94, 5.30, 1.68, [
        ("Key trend:", "Primary quantitative observation from Panel A."),
        ("Implication:", "Direct takeaway or baseline comparison."),
    ], size=12.6, bullet_color=TEAL, space_after=8)

    add_rect(s8, 6.83, 1.44, 5.88, 5.36, fill=WHITE, line=BORDER, line_pt=0.9)
    add_rect(s8, 6.83, 1.44, 5.88, 0.06, fill=CORAL)
    add_text(s8, 7.11, 1.66, 5.30, 0.24, "PANEL B", size=9.6, bold=True, color=CORAL, font=FONT_MONO)
    add_text(s8, 7.11, 1.94, 5.30, 0.36, "Second Plot or Case", size=18.5, bold=True, color=INK)
    add_visual_slot(s8, 7.11, 2.44, 5.32, 2.30, "Figure / Plot B (~2.3 : 1)\nClick once & Delete")
    add_bullets(s8, 7.11, 4.94, 5.30, 1.68, [
        ("Key trend:", "Direct visual contrast against Panel A."),
        ("Implication:", "What changes and why it matters."),
    ], size=12.6, bullet_color=CORAL, space_after=8)

    # =========================================================================
    # SLIDE 9: THREE-COLUMN HIGHLIGHTS
    # =========================================================================
    s9 = prs.slides.add_slide(blank)
    add_chrome(s9, "Structure · 3 Columns", "Three-Column Highlights", 9)

    cols = [
        ("01", "First Heading", TEAL,
         "Short overview sentence introducing this theme, metric, or contribution.",
         [("Detail A:", "Concise supporting fact or evidence."), ("Detail B:", "Key quantitative or practical takeaway.")]),
        ("02", "Second Heading", CORAL,
         "Short overview sentence introducing this theme, metric, or contribution.",
         [("Detail A:", "Concise supporting fact or evidence."), ("Detail B:", "Key quantitative or practical takeaway.")]),
        ("03", "Third Heading", SAGE,
         "Short overview sentence introducing this theme, metric, or contribution.",
         [("Detail A:", "Concise supporting fact or evidence."), ("Detail B:", "Key quantitative or practical takeaway.")]),
    ]
    cw, cgap = 3.85, 0.27
    for i, (num, title, col, desc, blts) in enumerate(cols):
        cx = 0.62 + i * (cw + cgap)
        add_rect(s9, cx, 1.44, cw, 5.36, fill=WHITE, line=BORDER, line_pt=0.9)
        add_rect(s9, cx, 1.44, cw, 0.06, fill=col)
        add_text(s9, cx + 0.24, 1.68, cw - 0.48, 0.56, num, size=32.0, bold=True, color=col, font=FONT_MONO)
        add_text(s9, cx + 0.24, 2.34, cw - 0.48, 0.36, title, size=16.5, bold=True, color=INK)
        add_line(s9, cx + 0.24, 2.82, cx + cw - 0.24, 2.82, color=BORDER, pt=0.7)
        add_text(s9, cx + 0.24, 3.00, cw - 0.48, 1.10, desc, size=12.6, color=MUTED, line_spacing=1.28)
        add_bullets(s9, cx + 0.24, 4.30, cw - 0.48, 2.25, blts, size=12.4, bullet_color=col, space_after=12)

    # =========================================================================
    # SLIDE 10: FOUR-PART GRID (2x2)
    # =========================================================================
    s10 = prs.slides.add_slide(blank)
    add_chrome(s10, "Structure · 2×2 Grid", "Four-Part Grid", 10)

    quads = [
        ("01", "First Topic", "Concise 2–3 line description of a key finding, sub-topic, challenge, or open question.", CORAL),
        ("02", "Second Topic", "Concise 2–3 line description keeping visual density balanced across all four quadrants.", TEAL),
        ("03", "Third Topic", "Concise 2–3 line description; any quadrant can also hold a compact figure panel.", INDIGO),
        ("04", "Fourth Topic", "Concise 2–3 line description suitable for results, hypotheses, or discussion points.", SAGE),
    ]
    qw, qh, qgx, qgy = 5.88, 2.50, 0.33, 0.32
    for idx, (num, title, body, col) in enumerate(quads):
        ci = idx % 2
        ri = idx // 2
        qx = 0.62 + ci * (qw + qgx)
        qy = 1.46 + ri * (qh + qgy)

        add_rect(s10, qx, qy, qw, qh, fill=WHITE, line=BORDER, line_pt=0.9)
        add_rect(s10, qx, qy, 0.07, qh, fill=col)
        add_text(s10, qx + 0.26, qy + 0.24, 0.72, 0.48, num, size=24.0, bold=True, color=col, font=FONT_MONO)
        add_text(s10, qx + 1.02, qy + 0.24, qw - 1.24, 0.48, title, size=16.5, bold=True, color=INK, valign=MSO_ANCHOR.MIDDLE)
        add_line(s10, qx + 0.26, qy + 0.86, qx + qw - 0.24, qy + 0.86, color=BORDER, pt=0.6)
        add_text(s10, qx + 0.26, qy + 1.04, qw - 0.50, 1.25, body, size=13.0, color=MUTED, line_spacing=1.30)

    # =========================================================================
    # SLIDE 11: PROCESS & TIMELINE (4-Step Sequence)
    # =========================================================================
    s11 = prs.slides.add_slide(blank)
    add_chrome(s11, "Structure · Sequence", "Process & Timeline", 11)

    steps = [
        ("01", "Stage One", "Brief description of the opening stage, input, or milestone.", TEAL),
        ("02", "Stage Two", "Brief description of the second stage or core step.", INDIGO),
        ("03", "Stage Three", "Brief description of the third stage or evaluation.", CORAL),
        ("04", "Stage Four", "Brief description of the final stage or outcome.", SAGE),
    ]
    sw, sgap = 2.82, 0.27
    add_line(s11, 1.00, 2.08, 12.10, 2.08, color=BORDER, pt=2.0)
    for i, (num, title, desc, col) in enumerate(steps):
        sx = 0.62 + i * (sw + sgap)
        add_rect(s11, sx, 1.82, 0.56, 0.52, fill=col)
        add_text(s11, sx, 1.82, 0.56, 0.52, num, size=14.0, bold=True, color=WHITE,
                 font=FONT_MONO, align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE)
        add_rect(s11, sx, 2.58, sw, 2.95, fill=WHITE, line=BORDER, line_pt=0.9)
        add_rect(s11, sx, 2.58, sw, 0.05, fill=col)
        add_text(s11, sx + 0.22, 2.86, sw - 0.44, 0.36, title, size=16.0, bold=True, color=INK)
        add_text(s11, sx + 0.22, 3.34, sw - 0.44, 1.95, desc, size=13.0, color=MUTED, line_spacing=1.34)

    add_rect(s11, 0.62, 5.86, 12.09, 0.90, fill=WHITE, line=BORDER, line_pt=0.9)
    add_rect(s11, 0.62, 5.86, 0.07, 0.90, fill=TEAL)
    add_text(s11, 0.90, 5.94, 11.55, 0.74,
             "Optional summary note describing overall progression, dependencies, or timeline.",
             size=13.0, color=INK, valign=MSO_ANCHOR.MIDDLE)

    # =========================================================================
    # SLIDE 12: OPTIONAL COMPACT THREE-LINE TABLE
    # =========================================================================
    s12 = prs.slides.add_slide(blank)
    add_chrome(s12, "Optional · Table", "Compact Data Table (Use Sparingly)", 12)

    headers = ["Category", "Column A", "Column B", "Column C", "Notes"]
    rows = [
        ["Entry 1", "Value", "Value", "Value", "Brief annotation"],
        ["Entry 2", "Value", "Value", "Value", "Brief annotation"],
        ["Entry 3 (Highlight)", "Value", "Value", "Value", "Key result"],
        ["Entry 4", "Value", "Value", "Value", "Brief annotation"],
    ]
    col_widths = [2.60, 2.25, 2.25, 2.25, 2.74]
    shape = s12.shapes.add_table(len(rows) + 1, len(headers), Inches(0.62), Inches(1.62), Inches(12.09), Inches(3.85))
    tbl = shape.table
    for ci, cw_i in enumerate(col_widths):
        tbl.columns[ci].width = Inches(cw_i)
    tbl.rows[0].height = Inches(0.50)
    for ri in range(1, len(rows) + 1):
        tbl.rows[ri].height = Inches(0.84)

    for ci, htext in enumerate(headers):
        cell = tbl.cell(0, ci)
        cell.fill.solid()
        cell.fill.fore_color.rgb = PAPER
        cell.vertical_anchor = MSO_ANCHOR.MIDDLE
        set_cell_margins(cell, l=0.10, r=0.10)
        set_cell_border(cell, "T", "1E242B", 1.5)
        set_cell_border(cell, "B", "1E242B", 0.9)
        set_cell_border(cell, "L", None)
        set_cell_border(cell, "R", None)
        p = cell.text_frame.paragraphs[0]
        r = p.add_run()
        r.text = htext.upper()
        r.font.name = FONT_MONO
        r.font.size = Pt(9.8)
        r.font.bold = True
        r.font.color.rgb = MUTED

    for ri, row in enumerate(rows):
        is_last = (ri == len(rows) - 1)
        is_hl = (ri == 2)
        bg = TEAL_PALE if is_hl else (WHITE if ri % 2 == 0 else PAPER)
        for ci, val in enumerate(row):
            cell = tbl.cell(ri + 1, ci)
            cell.fill.solid()
            cell.fill.fore_color.rgb = bg
            cell.vertical_anchor = MSO_ANCHOR.MIDDLE
            set_cell_margins(cell, l=0.10, r=0.10)
            set_cell_border(cell, "T", None)
            set_cell_border(cell, "B", "1E242B" if is_last else "DDE1E6", 1.4 if is_last else 0.7)
            set_cell_border(cell, "L", None)
            set_cell_border(cell, "R", None)
            p = cell.text_frame.paragraphs[0]
            r = p.add_run()
            r.text = val
            r.font.name = FONT_SANS
            r.font.size = Pt(12.8)
            r.font.bold = (ci == 0 or is_hl)
            r.font.color.rgb = TEAL if (ci == 0 or is_hl) else MUTED

    add_rect(s12, 0.62, 5.84, 12.09, 0.78, fill=MATTE, line=BORDER, line_pt=0.8)
    add_text(s12, 0.88, 5.90, 11.58, 0.66,
             "Footnote: Prefer plots (Slides 04–08) whenever visualizing trends; reserve tables for exact reference numbers.",
             size=11.8, italic=True, color=MUTED, valign=MSO_ANCHOR.MIDDLE)

    # =========================================================================
    # SLIDE 13: SUMMARY & CLOSING / THANK YOU
    # =========================================================================
    s13 = prs.slides.add_slide(blank)
    add_chrome(s13, "Conclusion", "Summary & Takeaways", 13)

    takeaways = [
        ("01", "Key Takeaway One", "One concise sentence highlighting the primary result or message.", TEAL),
        ("02", "Key Takeaway Two", "One concise sentence highlighting the core insight or contribution.", CORAL),
        ("03", "Key Takeaway Three", "One concise sentence pointing to future impact or next steps.", SAGE),
    ]
    ty = 1.54
    for num, title, body, col in takeaways:
        add_rect(s13, 0.62, ty, 7.20, 1.54, fill=WHITE, line=BORDER, line_pt=0.9)
        add_rect(s13, 0.62, ty, 0.07, 1.54, fill=col)
        add_text(s13, 0.90, ty + 0.22, 0.68, 0.44, num, size=22.0, bold=True, color=col, font=FONT_MONO)
        add_text(s13, 1.66, ty + 0.24, 5.90, 0.36, title, size=16.0, bold=True, color=INK)
        add_text(s13, 1.66, ty + 0.68, 5.90, 0.66, body, size=12.8, color=MUTED, line_spacing=1.28)
        ty += 1.82

    add_rect(s13, 8.15, 1.54, 4.56, 5.18, fill=HKUST_BLUE)
    add_rect(s13, 8.15, 1.54, 4.56, 0.08, fill=HKUST_GOLDL)
    add_text(s13, 8.55, 2.08, 3.76, 0.28, "QUESTIONS & DISCUSSION", size=10.2, bold=True, color=HKUST_GOLDL, font=FONT_MONO)
    add_text(s13, 8.55, 2.52, 3.76, 1.10, "Thank You", size=38.0, bold=True, color=WHITE)
    add_line(s13, 8.55, 3.74, 12.10, 3.74, color=RGBColor(0x2B, 0x5B, 0x8A), pt=0.9)
    add_text(s13, 8.55, 4.02, 3.76, 2.35,
             "Author Name\nDepartment / Institution\nemail@institution.edu\n\nAcknowledgments\nCollaborators · Funding",
             size=13.0, color=RGBColor(0xC7, 0xDB, 0xEE), line_spacing=1.45)

    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    prs.save(OUT_PATH)
    print(f"Saved final polished 13-slide academic template -> {OUT_PATH}")


if __name__ == "__main__":
    build_flagship_template()
