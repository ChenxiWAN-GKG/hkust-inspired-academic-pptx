#!/usr/bin/env python3
"""Build a 13-slide HKUST-inspired academic PPTX template (Editorial Triad v2).

Design upgrades:
1. Zero redundant bottom-left running footer or footer rule: only a quiet
   auto-updating page number bottom-right, plus optional italic citation bottom-left.
2. Restored iconic vertical-gold-bar asymmetric Cover (Dark Navy) + matching
   Light Cover twin (Warm Ivory + vertical Navy/Gold bar).
3. Middle-ground "Editorial Academic Triad" palette:
   - Cool pair: Deep Navy (#003366) + Slate Cerulean (#2B6287)
   - Warm counterpoint: Warm Ochre Gold (#B5852A) + Muted Terracotta (#A84A32)
   - Matching soft 8% highlight tints so key equations, definitions, theorems,
     and takeaways pop cleanly without noisy boxed card clutter.
4. Dedicated slides for Graphical Concept Diagrams, Annotated Equation Anatomy,
   and Formal Theory (Definition + Theorem + Physical Intuition).
5. Native East-Asian (<a:ea>) CJK font fallback embedded on every text run.

Usage:
    python scripts/build_template.py          # Build clean template PPTX
    python scripts/build_template.py --demo   # Also build demo PPTX with real figures
"""

import argparse
from pathlib import Path

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_CONNECTOR, MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.oxml.ns import qn
from pptx.oxml.xmlchemy import OxmlElement
from pptx.util import Inches, Pt

ROOT = Path(__file__).resolve().parent.parent
OUT_TEMPLATE = ROOT / "template" / "HKUST_Inspired_Academic_Template.pptx"
OUT_DEMO = ROOT / "assets" / "HKUST_Inspired_Academic_Demo.pptx"
DEMO_FIGS = ROOT / "assets" / "demo-figures"

# =============================================================================
# Editorial Academic Triad Palette (Synced 1:1 with Typst & Matplotlib)
# =============================================================================
# Cool pair (Structure, Operators, Theory)
NAVY            = RGBColor(0x00, 0x33, 0x66)
NAVY_RULE       = RGBColor(0x2B, 0x5B, 0x8A)
CERULEAN        = RGBColor(0x2B, 0x62, 0x87)

# Warm earth counterpoint (Highlights, Intuition, Critical Findings)
GOLD_LIGHT      = RGBColor(0xE0, 0xB4, 0x4C)   # Luminous antique gold on dark navy
GOLD            = RGBColor(0xB5, 0x85, 0x2A)   # Warm ochre gold on light canvas
TERRACOTTA      = RGBColor(0xA8, 0x4A, 0x32)   # Muted brick/terracotta focal pop

# Soft 8-10% Highlight Tints (Borderless semantic elevation)
TINT_NAVY       = RGBColor(0xED, 0xF2, 0xF7)   # Ice-blue: Theorems & key rows
TINT_CERULEAN   = RGBColor(0xEA, 0xF3, 0xF8)   # Mist-blue: Definitions & operators
TINT_GOLD       = RGBColor(0xFA, 0xF4, 0xE6)   # Warm parchment: Intuition & examples
TINT_TERRACOTTA = RGBColor(0xF9, 0xEE, 0xEC)   # Soft clay: Key takeaways & focal terms

# Neutrals
CANVAS          = RGBColor(0xFC, 0xFC, 0xFA)   # Warm ivory editorial paper
WHITE           = RGBColor(0xFF, 0xFF, 0xFF)
SURFACE         = RGBColor(0xF2, 0xF4, 0xF7)   # Neutral slot background
INK             = RGBColor(0x1A, 0x1F, 0x26)
MUTED           = RGBColor(0x55, 0x60, 0x6E)
FAINT           = RGBColor(0x8A, 0x94, 0xA0)
RULE            = RGBColor(0xDC, 0xE2, 0xE9)
ICE_SUB         = RGBColor(0xC7, 0xDB, 0xEE)
ICE_META        = RGBColor(0x9C, 0xBC, 0xD8)

FONT_SANS       = "Helvetica Neue"
FONT_CJK        = "PingFang SC"
FONT_SERIF      = "Georgia"
FONT_MONO       = "Menlo"

# 16:9 Widescreen Geometry
W = 13.333
H = 7.500
MX = 0.72
CW = W - 2 * MX


# =============================================================================
# Low-level OpenXML Helpers
# =============================================================================
def set_bg(slide, color: RGBColor) -> None:
    fill = slide.background.fill
    fill.solid()
    fill.fore_color.rgb = color


def set_run_fonts(run, latin_font: str, ea_font: str = FONT_CJK) -> None:
    """Set Latin font + East-Asian fallback (<a:ea>) for seamless Chinese text."""
    run.font.name = latin_font
    rPr = run._r.get_or_add_rPr()
    existing_ea = rPr.find(qn("a:ea"))
    if existing_ea is not None:
        rPr.remove(existing_ea)
    ea = OxmlElement("a:ea")
    ea.set("typeface", ea_font)
    rPr.append(ea)


def set_cell_border(cell, side: str, color_hex: str | None = None, width_pt: float = 0.75) -> None:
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


def set_cell_margins(cell, l: float = 0.12, r: float = 0.12, t: float = 0.08, b: float = 0.08) -> None:
    cell.margin_left = Inches(l)
    cell.margin_right = Inches(r)
    cell.margin_top = Inches(t)
    cell.margin_bottom = Inches(b)


def add_rect(slide, x: float, y: float, w: float, h: float,
             fill: RGBColor | None = None,
             line: RGBColor | None = None, line_pt: float = 0.75,
             dashed: bool = False, rounded: bool = False):
    shape_type = MSO_SHAPE.ROUNDED_RECTANGLE if rounded else MSO_SHAPE.RECTANGLE
    sh = slide.shapes.add_shape(shape_type, Inches(x), Inches(y), Inches(w), Inches(h))
    if rounded and len(sh.adjustments) > 0:
        sh.adjustments[0] = 0.08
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


def add_line(slide, x1: float, y1: float, x2: float, y2: float,
             color: RGBColor = RULE, pt: float = 0.7, arrow_end: bool = False):
    conn = slide.shapes.add_connector(
        MSO_CONNECTOR.STRAIGHT, Inches(x1), Inches(y1), Inches(x2), Inches(y2)
    )
    conn.line.color.rgb = color
    conn.line.width = Pt(pt)
    if arrow_end:
        ln = conn.line._get_or_add_ln()
        tail = OxmlElement("a:tailEnd")
        tail.set("type", "triangle")
        tail.set("w", "med")
        tail.set("len", "med")
        ln.append(tail)
    conn.shadow.inherit = False
    return conn


def add_text(
    slide, x: float, y: float, w: float, h: float, text: str,
    size: float = 15.5, bold: bool = False, italic: bool = False,
    color: RGBColor = INK, font: str = FONT_SANS,
    align=PP_ALIGN.LEFT, valign=MSO_ANCHOR.TOP,
    line_spacing: float = 1.32, space_after: float = 0,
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
        set_run_fonts(r, font)
        r.font.size = Pt(size)
        r.font.bold = bold
        r.font.italic = italic
        r.font.color.rgb = color
    return tb


def add_rich_paragraphs(
    slide, x: float, y: float, w: float, h: float,
    paragraphs: list[list[tuple[str, dict]]],
    line_spacing: float = 1.34, space_after: float = 10,
    align=PP_ALIGN.LEFT, valign=MSO_ANCHOR.TOP,
):
    tb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = valign
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    for idx, runs in enumerate(paragraphs):
        p = tf.paragraphs[0] if idx == 0 else tf.add_paragraph()
        p.alignment = align
        p.line_spacing = line_spacing
        p.space_after = Pt(space_after)
        for txt, style in runs:
            r = p.add_run()
            r.text = txt
            set_run_fonts(r, style.get("font", FONT_SANS))
            r.font.size = Pt(style.get("size", 15.5))
            r.font.bold = style.get("bold", False)
            r.font.italic = style.get("italic", False)
            r.font.color.rgb = style.get("color", INK)
    return tb


def add_quiet_list(
    slide, x: float, y: float, w: float, h: float,
    items: list[str], size: float = 15.5, color: RGBColor = INK,
    marker: str = "–  ", marker_color: RGBColor = CERULEAN,
    space_after: float = 14, line_spacing: float = 1.36,
):
    tb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    for idx, text in enumerate(items):
        p = tf.paragraphs[0] if idx == 0 else tf.add_paragraph()
        p.line_spacing = line_spacing
        p.space_after = Pt(space_after)

        rm = p.add_run()
        rm.text = marker
        set_run_fonts(rm, FONT_SANS)
        rm.font.size = Pt(size)
        rm.font.bold = True
        rm.font.color.rgb = marker_color

        rt = p.add_run()
        rt.text = text
        set_run_fonts(rt, FONT_SANS)
        rt.font.size = Pt(size)
        rt.font.color.rgb = color
    return tb


def add_highlight_block(
    slide, x: float, y: float, w: float, h: float,
    title: str, body: str,
    accent: RGBColor = NAVY, tint: RGBColor = TINT_NAVY,
    title_size: float = 14.5, body_size: float = 14.5,
):
    """Selective academic highlight: soft semantic tint + crisp left accent, zero outer border."""
    add_rect(slide, x, y, w, h, fill=tint)
    add_rect(slide, x, y, 0.05, h, fill=accent)
    add_text(slide, x + 0.24, y + 0.16, w - 0.38, 0.32, title,
             size=title_size, bold=True, color=accent)
    add_text(slide, x + 0.24, y + 0.52, w - 0.38, h - 0.64, body,
             size=body_size, color=INK, line_spacing=1.34)


def add_figure_or_slot(
    slide, x: float, y: float, w: float, h: float,
    label: str = "Figure Placeholder\nClick once and press Delete to insert your figure",
    demo_image: Path | None = None,
    dark: bool = False,
):
    if demo_image is not None and demo_image.exists():
        from PIL import Image
        with Image.open(demo_image) as im:
            iw, ih = im.size
        box_aspect = w / h
        img_aspect = iw / ih
        if img_aspect > box_aspect:
            pw, ph = w, w / img_aspect
        else:
            ph, pw = h, h * img_aspect
        px = x + (w - pw) / 2.0
        py = y + (h - ph) / 2.0
        return slide.shapes.add_picture(str(demo_image), Inches(px), Inches(py), Inches(pw), Inches(ph))

    if dark:
        sh = add_rect(slide, x, y, w, h, fill=RGBColor(0x09, 0x3D, 0x72),
                      line=RGBColor(0x36, 0x67, 0x96), line_pt=0.9, dashed=True)
        fg_main, fg_sub = RGBColor(0xC7, 0xDB, 0xEE), RGBColor(0x8D, 0xB4, 0xD2)
    else:
        sh = add_rect(slide, x, y, w, h, fill=SURFACE)
        fg_main, fg_sub = MUTED, FAINT

    tf = sh.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = MSO_ANCHOR.MIDDLE
    tf.margin_left = tf.margin_right = Inches(0.28)
    tf.margin_top = tf.margin_bottom = Inches(0.18)
    for idx, line in enumerate(label.split("\n")):
        p = tf.paragraphs[0] if idx == 0 else tf.add_paragraph()
        p.alignment = PP_ALIGN.CENTER
        p.line_spacing = 1.38
        r = p.add_run()
        r.text = line
        set_run_fonts(r, FONT_SANS)
        r.font.size = Pt(13.0 if idx == 0 else 11.2)
        r.font.bold = (idx == 0)
        r.font.italic = (idx > 0)
        r.font.color.rgb = fg_main if idx == 0 else fg_sub
    return sh


def add_auto_slide_number(slide, x: float, y: float, w: float, h: float, fallback_num: int):
    """Quiet auto-updating page number in the bottom-right corner (no footer bar!)."""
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
    rPr.set("sz", "1050")
    rPr.set("smtClean", "0")

    solidFill = OxmlElement("a:solidFill")
    srgbClr = OxmlElement("a:srgbClr")
    srgbClr.set("val", "8A94A0")
    solidFill.append(srgbClr)
    rPr.append(solidFill)

    latin = OxmlElement("a:latin")
    latin.set("typeface", FONT_SANS)
    rPr.append(latin)

    fld.append(rPr)
    t = OxmlElement("a:t")
    t.text = str(fallback_num)
    fld.append(t)
    p._p.append(fld)
    return tb


def add_chrome(slide, section: str, title: str, slide_num: int, citation: str | None = None):
    """Minimal header + footer-free bottom margin (citation only when present + page number)."""
    set_bg(slide, CANVAS)

    add_text(slide, MX, 0.34, 8.5, 0.24, section, size=11.2, color=FAINT)
    add_text(slide, MX, 0.62, CW, 0.50, title, size=25.5, bold=True, color=INK, line_spacing=1.14)
    add_line(slide, MX, 1.22, W - MX, 1.22, color=RULE, pt=0.65)

    # Zero bottom-left boilerplate text and zero footer divider line!
    if citation:
        add_text(slide, MX, 7.06, 9.8, 0.26, citation,
                 size=10.2, italic=True, color=FAINT)
    add_auto_slide_number(slide, W - MX - 0.65, 7.06, 0.65, 0.26, slide_num)


# =============================================================================
# Deck Builder
# =============================================================================
def build_deck(out_path: Path, demo: bool = False) -> None:
    prs = Presentation()
    prs.slide_width = Inches(W)
    prs.slide_height = Inches(H)
    blank = prs.slide_layouts[6]

    fig_conv = (DEMO_FIGS / "fig_convergence.png") if demo else None
    fig_pareto = (DEMO_FIGS / "fig_pareto_ablation.png") if demo else None
    fig_land = (DEMO_FIGS / "fig_landscape.png") if demo else None

    title_str = (
        "Spectral Preconditioning\nfor Scientific Estimation"
        if demo else
        "Presentation Title\nGoes Here"
    )
    sub_str = (
        "Order-of-magnitude variance reduction across nonlinear\nhigh-dimensional manifolds"
        if demo else
        "Optional subtitle introducing the core theme\nor research contribution"
    )

    # =========================================================================
    # SLIDE 1: COVER (DARK — Restored Iconic Vertical Gold Bar Signature)
    # =========================================================================
    s1 = prs.slides.add_slide(blank)
    set_bg(s1, NAVY)

    # Iconic tall vertical gold bar on the left
    add_rect(s1, 0.72, 1.42, 0.08, 4.62, fill=GOLD_LIGHT)

    add_text(s1, 1.08, 1.45, 7.2, 0.28,
             "INSTITUTION  ·  CONFERENCE / SEMINAR",
             size=11.0, bold=True, color=GOLD_LIGHT, font=FONT_MONO)

    add_text(s1, 1.08, 1.98, 7.2, 1.90, title_str,
             size=42.0, bold=True, color=WHITE, line_spacing=1.09)

    add_text(s1, 1.08, 4.02, 7.0, 0.96, sub_str,
             size=17.8, color=ICE_SUB, line_spacing=1.35)

    add_line(s1, 1.08, 5.26, 7.25, 5.26, color=NAVY_RULE, pt=0.9)

    add_text(s1, 1.08, 5.48, 7.1, 0.72,
             "Author Name  ·  Department / Institution\nHong Kong  ·  December 2026",
             size=13.5, color=ICE_META, line_spacing=1.48)

    if demo and fig_land and fig_land.exists():
        # Clean tightly-fitted rounded card around the cover visual
        add_rect(s1, 8.40, 2.08, 4.30, 3.24, fill=CANVAS, rounded=True)
        add_figure_or_slot(s1, 8.54, 2.20, 4.02, 3.00, demo_image=fig_land)
    else:
        add_figure_or_slot(
            s1, 8.55, 1.18, 4.18, 5.10,
            label="Optional Cover Graphic\nClick once and press Delete to remove",
            dark=True,
        )

    # =========================================================================
    # SLIDE 2: COVER (LIGHT — Vertical Navy/Gold Bar Architectural Twin)
    # =========================================================================
    s2 = prs.slides.add_slide(blank)
    set_bg(s2, CANVAS)

    # Matching vertical bar split: Deep Navy upper + Warm Gold lower accent
    add_rect(s2, 0.72, 1.42, 0.08, 3.55, fill=NAVY)
    add_rect(s2, 0.72, 5.05, 0.08, 0.99, fill=GOLD)

    add_text(s2, 1.08, 1.45, 7.2, 0.28,
             "INSTITUTION  ·  CONFERENCE / SEMINAR",
             size=11.0, bold=True, color=GOLD, font=FONT_MONO)

    add_text(s2, 1.08, 1.98, 7.2, 1.90, title_str,
             size=42.0, bold=True, color=NAVY, line_spacing=1.09)

    add_text(s2, 1.08, 4.02, 7.0, 0.96, sub_str,
             size=17.8, color=MUTED, line_spacing=1.35)

    add_line(s2, 1.08, 5.26, 7.25, 5.26, color=RULE, pt=0.9)

    add_text(s2, 1.08, 5.48, 7.1, 0.72,
             "Author Name  ·  Department / Institution\nLight Cover Variant  ·  Delete whichever cover you don't need",
             size=13.5, color=MUTED, line_spacing=1.48)

    if demo and fig_land and fig_land.exists():
        add_figure_or_slot(s2, 8.52, 1.48, 4.16, 4.50, demo_image=fig_land)
    else:
        add_figure_or_slot(
            s2, 8.55, 1.18, 4.18, 5.10,
            label="Optional Cover Graphic\nClick once and press Delete to remove",
            dark=False,
        )

    # =========================================================================
    # SLIDE 3: OUTLINE
    # =========================================================================
    s3 = prs.slides.add_slide(blank)
    add_chrome(s3, "Overview", "Outline", 3)

    sections = [
        ("01", "Conceptual Framework", "Graphical intuition for spectral preconditioning on curved manifolds", CERULEAN),
        ("02", "Theoretical Foundations", "Annotated variance bound, definitions, and contraction guarantee", NAVY),
        ("03", "Empirical Scaling & Ablations", "Sample complexity, Pareto frontier, and manifold geometry", TERRACOTTA),
        ("04", "Summary & Open Directions", "Key takeaways, practical boundaries, and software release", GOLD),
    ] if demo else [
        ("01", "Conceptual Framework", "Core intuition, mechanism schematic, and problem setting", CERULEAN),
        ("02", "Theoretical Foundations", "Key definitions, governing equations, and formal guarantees", NAVY),
        ("03", "Key Results & Comparisons", "Primary figures, ablations, and quantitative benchmarks", TERRACOTTA),
        ("04", "Discussion & Outlook", "Implications, limitations, and open research questions", GOLD),
    ]

    sy = 1.66
    for idx, (num, stitle, ssub, scol) in enumerate(sections):
        if idx > 0:
            add_line(s3, MX, sy - 0.16, W - MX, sy - 0.16, color=RULE, pt=0.6)
        # Soft tinted numeral badge (clean focal anchor without boxing the whole row!)
        add_rect(s3, MX, sy + 0.04, 0.76, 0.64,
                 fill=TINT_CERULEAN if idx == 0 else (TINT_NAVY if idx == 1 else (TINT_TERRACOTTA if idx == 2 else TINT_GOLD)),
                 rounded=True)
        add_text(s3, MX, sy + 0.04, 0.76, 0.64, num,
                 size=20.0, bold=True, color=scol, align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE)
        add_text(s3, MX + 1.04, sy + 0.02, CW - 1.04, 0.40, stitle,
                 size=19.0, bold=True, color=INK)
        add_text(s3, MX + 1.04, sy + 0.46, CW - 1.04, 0.36, ssub,
                 size=14.8, color=MUTED)
        sy += 1.28

    # =========================================================================
    # SLIDE 4: SECTION BREAK
    # =========================================================================
    s4 = prs.slides.add_slide(blank)
    set_bg(s4, NAVY)

    add_text(s4, 1.02, 2.34, 1.75, 1.10, "01", size=58.0, bold=True, color=GOLD_LIGHT)
    add_line(s4, 2.94, 2.44, 2.94, 4.74, color=NAVY_RULE, pt=0.9)

    add_text(s4, 3.44, 2.44, 8.8, 0.32, "SECTION 01",
             size=11.5, bold=True, color=GOLD_LIGHT, font=FONT_MONO)
    add_text(s4, 3.44, 2.86, 8.8, 0.95,
             "Conceptual Framework & Theory" if demo else "Section Title Goes Here",
             size=38.0, bold=True, color=WHITE)
    add_text(s4, 3.44, 3.98, 8.4, 0.85,
             "From graphical mechanism to formal variance-contraction guarantees."
             if demo else
             "One concise sentence framing the central question of this section.",
             size=17.5, color=ICE_SUB, line_spacing=1.35)

    # =========================================================================
    # SLIDE 5: GRAPHICAL CONCEPT DESCRIPTION (Native Vector Mechanism Schematic)
    # =========================================================================
    s5 = prs.slides.add_slide(blank)
    add_chrome(
        s5,
        "Conceptual Mechanism" if demo else "Layout · Graphical Concept Diagram",
        "Low-rank spectral projection decouples stiff modes from bulk noise"
        if demo else
        "Graphical mechanism diagram + conceptual intuition",
        5,
    )

    # Clean 3-stage vector schematic directly on canvas (no enclosing card box!)
    node_y, node_h, node_w = 1.68, 2.38, 3.42
    gap_n = (CW - 3 * node_w) / 2.0

    nodes = [
        (MX, TINT_CERULEAN, CERULEAN,
         "1 · High-Dim State Space",
         "x ∈ ℝᵈ  (d ≫ 1)",
         "Anisotropic curvature mixes slow signal modes with stiff noise directions."),
        (MX + node_w + gap_n, TINT_NAVY, NAVY,
         "2 · Spectral Operator P⁻¹",
         "P = U_r Λ_r U_rᵀ + λI",
         "Captures the leading r eigenspaces of Hessian H in O(dr²) setup cost."),
        (MX + 2 * (node_w + gap_n), TINT_TERRACOTTA, TERRACOTTA,
         "3 · Preconditioned Manifold",
         "κ(P⁻¹H) = O(1)",
         "Isotropic effective geometry enables fast, low-variance sampling."),
    ] if demo else [
        (MX, TINT_CERULEAN, CERULEAN,
         "1 · Input Representation",
         "Domain X",
         "Describe the initial system state, observable, or raw physical input."),
        (MX + node_w + gap_n, TINT_NAVY, NAVY,
         "2 · Core Transformation",
         "Operator T(·)",
         "Explain the central mechanism, coupling, or algorithmic mapping."),
        (MX + 2 * (node_w + gap_n), TINT_TERRACOTTA, TERRACOTTA,
         "3 · Emergent Property",
         "Output Y",
         "Highlight the resulting invariant, reduced representation, or prediction."),
    ]

    for nx, nfill, nac, nhead, nmath, ndesc in nodes:
        add_rect(s5, nx, node_y, node_w, node_h, fill=nfill, line=nac, line_pt=1.0, rounded=True)
        add_text(s5, nx + 0.24, node_y + 0.20, node_w - 0.48, 0.34, nhead,
                 size=15.0, bold=True, color=nac)
        add_text(s5, nx + 0.24, node_y + 0.64, node_w - 0.48, 0.46, nmath,
                 size=17.5, italic=True, color=INK, font=FONT_SERIF)
        add_line(s5, nx + 0.24, node_y + 1.18, nx + node_w - 0.24, node_y + 1.18, color=RULE, pt=0.6)
        add_text(s5, nx + 0.24, node_y + 1.32, node_w - 0.48, 0.92, ndesc,
                 size=13.8, color=MUTED, line_spacing=1.32)

    # Crisp vector arrows between stages
    ay = node_y + node_h / 2.0
    for i in range(2):
        ax1 = MX + (i + 1) * node_w + i * gap_n + 0.10
        ax2 = ax1 + gap_n - 0.20
        add_line(s5, ax1, ay, ax2, ay, color=NAVY, pt=1.8, arrow_end=True)

    # Below schematic: two contrasting conceptual highlight strips
    bw = (CW - 0.48) / 2.0
    add_highlight_block(
        s5, MX, 4.54, bw, 1.92,
        "Physical / Geometric Intuition" if demo else "Core Intuition",
        "Standard samplers take tiny steps restricted by the stiffest direction. Preconditioning rescales each eigenmode so proposals traverse the slow manifold directly."
        if demo else
        "Use a warm parchment block to anchor the intuitive picture that complements the schematic above.",
        accent=GOLD, tint=TINT_GOLD,
    )
    add_highlight_block(
        s5, MX + bw + 0.48, 4.54, bw, 1.92,
        "Why Rank-r Suffices" if demo else "Key Consequence",
        "Empirical Hessian spectra decay rapidly (λ_k ~ k⁻²); retaining only r ≈ 16 leading modes eliminates >90% of estimator variance without dense matrix inversion."
        if demo else
        "Use a cool slate-blue block for the quantitative or structural consequence of the mechanism.",
        accent=CERULEAN, tint=TINT_CERULEAN,
    )

    # =========================================================================
    # SLIDE 6: ANNOTATED EQUATION ANATOMY (Color-Coded Term Highlights)
    # =========================================================================
    s6 = prs.slides.add_slide(blank)
    add_chrome(
        s6,
        "Equation Anatomy" if demo else "Layout · Annotated Equation",
        "Decomposing the preconditioned variance bound term by term"
        if demo else
        "Highlight each term of a governing equation with visual clarity",
        6,
    )

    # Display equation built with clean color-highlighted term pills directly on canvas!
    eq_y, eq_h = 1.88, 0.92
    add_text(s6, MX, eq_y, 2.05, eq_h, "Var[ θ̂ₙ ]   ≤",
             size=24.0, italic=True, color=INK, font=FONT_SERIF,
             align=PP_ALIGN.RIGHT, valign=MSO_ANCHOR.MIDDLE)

    # Term 1 pill (Cerulean)
    t1_x, t1_w = MX + 2.25, 2.55
    add_rect(s6, t1_x, eq_y, t1_w, eq_h, fill=TINT_CERULEAN, line=CERULEAN, line_pt=1.1, rounded=True)
    add_text(s6, t1_x, eq_y, t1_w, eq_h, "κ( P⁻¹ H )",
             size=24.0, bold=True, italic=True, color=CERULEAN, font=FONT_SERIF,
             align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE)

    add_text(s6, t1_x + t1_w + 0.08, eq_y, 0.42, eq_h, "·",
             size=26.0, bold=True, color=MUTED, font=FONT_SERIF,
             align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE)

    # Term 2 pill (Warm Gold)
    t2_x, t2_w = t1_x + t1_w + 0.58, 2.15
    add_rect(s6, t2_x, eq_y, t2_w, eq_h, fill=TINT_GOLD, line=GOLD, line_pt=1.1, rounded=True)
    add_text(s6, t2_x, eq_y, t2_w, eq_h, "σ₀² / N",
             size=24.0, bold=True, italic=True, color=GOLD, font=FONT_SERIF,
             align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE)

    add_text(s6, t2_x + t2_w + 0.08, eq_y, 0.50, eq_h, "+",
             size=24.0, color=MUTED, font=FONT_SERIF,
             align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE)

    # Term 3 pill (Muted Terracotta)
    t3_x, t3_w = t2_x + t2_w + 0.66, 2.50
    add_rect(s6, t3_x, eq_y, t3_w, eq_h, fill=TINT_TERRACOTTA, line=TERRACOTTA, line_pt=1.1, rounded=True)
    add_text(s6, t3_x, eq_y, t3_w, eq_h, "O( N⁻³/² )",
             size=24.0, bold=True, italic=True, color=TERRACOTTA, font=FONT_SERIF,
             align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE)

    # Three aligned semantic annotation columns with crisp vertical connectors
    aw = 3.68
    agap = (CW - 3 * aw) / 2.0
    ann_y, ann_h = 3.62, 2.66
    term_centers = [t1_x + t1_w / 2.0, t2_x + t2_w / 2.0, t3_x + t3_w / 2.0]
    anns = [
        (CERULEAN, TINT_CERULEAN,
         "Effective Condition Number",
         "Measures residual anisotropy after preconditioning. Drops from O(d²) to O(1) once P captures the top-r modes."),
        (GOLD, TINT_GOLD,
         "Baseline Monte Carlo Rate",
         "Intrinsic noise variance σ₀² divided by sample budget N. Sets the irreducible parametric convergence floor."),
        (TERRACOTTA, TINT_TERRACOTTA,
         "Higher-Order Curvature Bias",
         "Subleading finite-sample remainder from nonlinear manifold curvature; vanishes rapidly for N > 10³."),
    ]
    for i, (acol, atint, atitle, abody) in enumerate(anns):
        ax = MX + i * (aw + agap)
        # Clean vertical pointer from pill down to annotation block
        add_line(s6, term_centers[i], eq_y + eq_h + 0.08, ax + aw / 2.0, ann_y - 0.10,
                 color=acol, pt=1.2, arrow_end=True)
        add_highlight_block(s6, ax, ann_y, aw, ann_h, atitle, abody, accent=acol, tint=atint)

    # =========================================================================
    # SLIDE 7: FORMAL THEORY — DEFINITION + THEOREM + INTUITION
    # =========================================================================
    s7 = prs.slides.add_slide(blank)
    add_chrome(
        s7,
        "Theoretical Guarantee" if demo else "Layout · Formal Theory",
        "Spectral contraction holds under mild Lipschitz and gap conditions"
        if demo else
        "Structured theory slide: Definition, Theorem, and Intuition",
        7,
    )

    hw = (CW - 0.44) / 2.0
    # Left: Definition (Cool Mist-Blue)
    add_highlight_block(
        s7, MX, 1.56, hw, 2.84,
        "Definition 1 · Rank-r Spectral Preconditioner",
        "Given the empirical Hessian H at a pilot state, define\n\n    P_r  =  U_r Λ_r U_rᵀ  +  λ_(r+1) (I − U_r U_rᵀ)\n\nwhere (U_r, Λ_r) are the top-r eigenpairs of H.",
        accent=CERULEAN, tint=TINT_CERULEAN, body_size=14.6,
    )
    # Right: Theorem (Ice-Navy)
    add_highlight_block(
        s7, MX + hw + 0.44, 1.56, hw, 2.84,
        "Theorem 1 · Dimension-Free Variance Contraction",
        "If ∇f is L-Lipschitz and λ_(r+1) / λ_min ≤ c₀, then the preconditioned estimator satisfies\n\n    Var[ θ̂ₙ ]  ≤  (c₀ · σ₀²) / N  +  O(N⁻³/²)\n\nindependently of the ambient dimension d.",
        accent=NAVY, tint=TINT_NAVY, body_size=14.6,
    )
    # Bottom: Warm Parchment Physical Intuition
    add_highlight_block(
        s7, MX, 4.74, CW, 1.84,
        "Takeaway & Practical Scope",
        "You never need to invert a d × d matrix: by the Woodbury identity, applying P_r⁻¹ costs only O(d·r) per step, making the guarantee directly enforceable in high-dimensional scientific workloads.",
        accent=GOLD, tint=TINT_GOLD, body_size=15.0,
    )

    # =========================================================================
    # SLIDE 8: FIGURE + COMMENTARY (40 / 60 Split — Default Talk Slide)
    # =========================================================================
    s8 = prs.slides.add_slide(blank)
    add_chrome(
        s8,
        "Empirical Scaling" if demo else "Layout · Figure & Commentary",
        "Preconditioning cuts sample requirements by 10× at ε = 10⁻³"
        if demo else
        "Assertion title stating the main takeaway of the figure",
        8,
        citation="Ref: Author et al., Nature 2026, 634, 112–119.",
    )

    left_w = 4.48
    add_quiet_list(s8, MX, 1.56, left_w, 3.30, [
        "Standard Monte Carlo decays slowly at O(N⁻⁰·⁴²), stalling well above the target error threshold.",
        "Aligning proposal covariance with leading spectral modes recovers empirical O(N⁻⁰·⁸¹) scaling.",
        "Shaded ±1σ bands over 20 seeds remain uniformly tight across three decades of budget N.",
    ] if demo else [
        "First concise observation guiding the audience on how to read the figure on the right.",
        "Second point explaining the underlying mechanism, trend, or quantitative contrast.",
        "Third point connecting this evidence back to the central claim of your talk.",
    ], size=15.2, marker_color=CERULEAN, space_after=15)

    # Warm Terracotta highlight — genuinely draws the eye to the decisive result!
    add_highlight_block(
        s8, MX, 5.14, left_w, 1.48,
        "Key Takeaway",
        "Reaching ε = 10⁻³ requires 4.3\u00A0×\u00A010³ evaluations instead of >5\u00A0×\u00A010⁴."
        if demo else
        "One crisp sentence summarizing what the audience must remember from this figure.",
        accent=TERRACOTTA, tint=TINT_TERRACOTTA, body_size=14.5,
    )

    add_figure_or_slot(
        s8, MX + left_w + 0.42, 1.48, CW - left_w - 0.42, 5.20,
        label="Primary Figure (~1.5 : 1)\nClick once and press Delete to insert your 300-DPI figure",
        demo_image=fig_conv,
    )

    # =========================================================================
    # SLIDE 9: WIDE HERO PLOT + CONTRASTING SIDE HIGHLIGHTS
    # =========================================================================
    s9 = prs.slides.add_slide(blank)
    add_chrome(
        s9,
        "Pareto & Ablation" if demo else "Layout · Hero Plot & Highlights",
        "Proposed solver dominates the accuracy–latency frontier"
        if demo else
        "Wide multi-panel figure paired with contrasting side highlights",
        9,
        citation="Benchmark: 5-fold cross-validation on A100 GPU (batch = 1)." if demo else None,
    )

    hero_w = 8.15
    add_figure_or_slot(
        s9, MX, 1.50, hero_w, 4.46,
        label="Wide Multi-Panel Plot (~2 : 1)\nClick once and press Delete to replace",
        demo_image=fig_pareto,
    )

    rx = MX + hero_w + 0.36
    rw = W - MX - rx
    # Contrasting cool vs. warm highlights — clear visual hierarchy!
    add_highlight_block(
        s9, rx, 1.52, rw, 2.08,
        "Operating Point" if demo else "Primary Observation",
        "At 46 ms latency, validation accuracy reaches 91.6%—matching prior SOTA at 4.5× lower compute."
        if demo else
        "Headline quantitative reading from the plot with exact numbers or error bars.",
        accent=CERULEAN, tint=TINT_CERULEAN, body_size=14.2,
    )
    add_highlight_block(
        s9, rx, 3.84, rw, 2.10,
        "Ablation Insight" if demo else "Key Insight",
        "Preconditioning adds +7.5 pp; variance control contributes +2.5 pp while stabilizing high-dim tails."
        if demo else
        "The single decisive interpretation or surprise revealed across panels.",
        accent=TERRACOTTA, tint=TINT_TERRACOTTA, body_size=14.2,
    )

    add_line(s9, MX, 6.20, W - MX, 6.20, color=RULE, pt=0.6)
    add_rich_paragraphs(
        s9, MX, 6.32, CW, 0.50,
        [[
            ("Bottom line.  ", {"size": 15.0, "bold": True, "color": NAVY}),
            ("All three terms act synergistically with negligible overhead at inference time."
             if demo else
             "One crisp sentence translating the chart above into its broader significance.",
             {"size": 15.0, "color": INK}),
        ]],
        space_after=0,
    )

    # =========================================================================
    # SLIDE 10: FULL-WIDTH HERO FIGURE
    # =========================================================================
    s10 = prs.slides.add_slide(blank)
    add_chrome(
        s10,
        "Reduced Manifold" if demo else "Layout · Full-Width Figure",
        "Minimum-energy pathway resolves the dominant barrier geometry"
        if demo else
        "Full-width figure, panorama, schematic, or architecture",
        10,
    )

    add_figure_or_slot(
        s10, MX, 1.46, CW, 4.60,
        label="Full-Width Visual Canvas (Spectrum · Schematic · Architecture)\nClick once and press Delete to insert",
        demo_image=fig_land,
    )

    add_line(s10, MX, 6.22, W - MX, 6.22, color=RULE, pt=0.6)
    add_rich_paragraphs(
        s10, MX, 6.34, CW, 0.58,
        [[
            ("Figure 1.  ", {"size": 14.5, "bold": True, "color": NAVY}),
            ("Free-energy surface projected onto (q₁, q₂). The terracotta curve traces the minimum-energy path connecting State A and State B across the unique index-1 saddle x‡."
             if demo else
             "Concise caption telling the audience how to read the visual above and what primary feature to notice.",
             {"size": 14.5, "color": MUTED}),
        ]],
        line_spacing=1.30, space_after=0,
    )

    # =========================================================================
    # SLIDE 11: DUAL SIDE-BY-SIDE COMPARISON (Cerulean 'a' vs. Terracotta 'b')
    # =========================================================================
    s11 = prs.slides.add_slide(blank)
    add_chrome(
        s11,
        "Comparative Analysis" if demo else "Layout · Dual Comparison",
        "Complementary evidence across convergence and barrier topology"
        if demo else
        "Side-by-side comparison of two figures or regimes",
        11,
    )

    col_w = 5.64
    gap = CW - 2 * col_w
    add_line(s11, MX + col_w + gap / 2, 1.50, MX + col_w + gap / 2, 6.72, color=RULE, pt=0.6)

    panels = [
        ("a", CERULEAN, TINT_CERULEAN,
         "Asymptotic sample scaling" if demo else "First regime or baseline",
         fig_conv,
         "Error decays at O(N⁻⁰·⁸¹) with uniformly bounded variance across sample budgets."
         if demo else
         "Concise 1–2 line quantitative reading of Panel a and its primary takeaway."),
        ("b", TERRACOTTA, TINT_TERRACOTTA,
         "Reduced free-energy manifold" if demo else "Second regime or proposed method",
         fig_land,
         "Spectral coordinates isolate the transition saddle cleanly without spurious local traps."
         if demo else
         "Direct visual contrast against Panel a—highlight what changes and why it matters."),
    ]
    for i, (tag, pcol, ptint, ptitle, pimg, pdesc) in enumerate(panels):
        px = MX + i * (col_w + gap)
        add_rect(s11, px, 1.48, 0.38, 0.38, fill=ptint, rounded=True)
        add_text(s11, px, 1.48, 0.38, 0.38, tag, size=15.5, bold=True, color=pcol,
                 align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE)
        add_text(s11, px + 0.50, 1.48, col_w - 0.50, 0.38, ptitle, size=16.5, bold=True, color=INK,
                 valign=MSO_ANCHOR.MIDDLE)
        add_figure_or_slot(
            s11, px, 2.02, col_w, 3.60,
            label=f"Figure {tag.upper()} (~1.55 : 1)\nClick once and press Delete",
            demo_image=pimg,
        )
        add_text(s11, px, 5.82, col_w, 0.90, pdesc,
                 size=14.8, color=MUTED, line_spacing=1.34)

    # =========================================================================
    # SLIDE 12: PUBLICATION THREE-LINE TABLE (Booktabs Style)
    # =========================================================================
    s12 = prs.slides.add_slide(blank)
    add_chrome(
        s12,
        "Quantitative Summary" if demo else "Layout · Publication Table",
        "Benchmark comparison across four standard testbeds"
        if demo else
        "Compact booktabs three-line table (reserve for exact numbers)",
        12,
    )

    headers = ["Method", "Error (10⁻³)", "Latency (ms)", "Accuracy (%)", "Notes"]
    rows = [
        ["Standard Monte Carlo", "12.4 ± 1.8", "18.2", "81.2", "Unpreconditioned baseline"],
        ["Diagonal Scaling", "6.1 ± 0.9", "24.5", "86.4", "Ignores cross-mode coupling"],
        ["Prior SOTA (2025)", "2.3 ± 0.4", "92.0", "88.4", "High memory footprint"],
        ["Proposed Estimator", "0.78 ± 0.08", "46.0", "91.6", "Best accuracy–cost balance"],
    ] if demo else [
        ["Baseline Method", "0.124", "18.2", "81.2", "Reference configuration"],
        ["Ablation Variant A", "0.061", "24.5", "86.4", "Partial component"],
        ["Prior Best (2025)", "0.023", "92.0", "88.4", "Literature benchmark"],
        ["Proposed Approach", "0.008", "46.0", "91.6", "Highlighted primary row"],
    ]
    col_widths = [3.10, 1.95, 1.95, 1.95, 2.94]

    shape = s12.shapes.add_table(
        len(rows) + 1, len(headers),
        Inches(MX), Inches(1.66), Inches(CW), Inches(3.96)
    )
    tbl = shape.table
    for ci, cw_i in enumerate(col_widths):
        tbl.columns[ci].width = Inches(cw_i)
    tbl.rows[0].height = Inches(0.62)
    for ri in range(1, len(rows) + 1):
        tbl.rows[ri].height = Inches(0.83)

    for ci, htext in enumerate(headers):
        cell = tbl.cell(0, ci)
        cell.fill.solid()
        cell.fill.fore_color.rgb = CANVAS
        cell.vertical_anchor = MSO_ANCHOR.MIDDLE
        set_cell_margins(cell, l=0.12, r=0.12)
        set_cell_border(cell, "T", "003366", 1.8)
        set_cell_border(cell, "B", "1A1F26", 0.9)
        set_cell_border(cell, "L", None)
        set_cell_border(cell, "R", None)
        p = cell.text_frame.paragraphs[0]
        p.alignment = PP_ALIGN.RIGHT if ci in (1, 2, 3) else PP_ALIGN.LEFT
        r = p.add_run()
        r.text = htext
        set_run_fonts(r, FONT_SANS)
        r.font.size = Pt(14.0)
        r.font.bold = True
        r.font.color.rgb = NAVY

    for ri, row in enumerate(rows):
        is_last = (ri == len(rows) - 1)
        is_hl = is_last
        bg = TINT_NAVY if is_hl else CANVAS
        for ci, val in enumerate(row):
            cell = tbl.cell(ri + 1, ci)
            cell.fill.solid()
            cell.fill.fore_color.rgb = bg
            cell.vertical_anchor = MSO_ANCHOR.MIDDLE
            set_cell_margins(cell, l=0.12, r=0.12)
            set_cell_border(cell, "T", None)
            set_cell_border(cell, "B", "003366" if is_last else "E6EBF1", 1.8 if is_last else 0.55)
            set_cell_border(cell, "L", None)
            set_cell_border(cell, "R", None)
            p = cell.text_frame.paragraphs[0]
            p.alignment = PP_ALIGN.RIGHT if ci in (1, 2, 3) else PP_ALIGN.LEFT
            r = p.add_run()
            r.text = val
            set_run_fonts(r, FONT_MONO if ci in (1, 2, 3) else FONT_SANS)
            r.font.size = Pt(13.8 if ci in (1, 2, 3) else 14.5)
            r.font.bold = is_hl and ci in (0, 1, 3)
            r.font.color.rgb = (TERRACOTTA if (is_hl and ci == 1) else (NAVY if (is_hl and ci in (0, 3)) else (INK if ci == 0 else MUTED)))

    add_text(s12, MX, 5.94, CW, 0.65,
             "Notes: Mean ± 1σ over 20 independent runs. Prefer plots (Slides 08–11) for trends; reserve tables for exact reference numbers.",
             size=12.5, italic=True, color=MUTED)

    # =========================================================================
    # SLIDE 13: SUMMARY & CLOSING
    # =========================================================================
    s13 = prs.slides.add_slide(blank)
    add_chrome(s13, "Conclusion", "Summary & Takeaways", 13)

    takeaways = [
        ("01", CERULEAN, TINT_CERULEAN, "10× sample efficiency",
         "Low-rank spectral preconditioning collapses estimator variance across three orders of magnitude in budget."),
        ("02", TERRACOTTA, TINT_TERRACOTTA, "Provable contraction",
         "Variance scales with the reduced condition number κ(P⁻¹H) = O(1), independent of ambient dimension."),
        ("03", GOLD, TINT_GOLD, "Ready for real workloads",
         "Matches real-time latency constraints (46 ms) with reproducible Python & Typst templates."),
    ] if demo else [
        ("01", CERULEAN, TINT_CERULEAN, "First key takeaway",
         "One crisp sentence stating the primary result the audience should leave with."),
        ("02", TERRACOTTA, TINT_TERRACOTTA, "Second key takeaway",
         "One crisp sentence stating the methodological or theoretical insight."),
        ("03", GOLD, TINT_GOLD, "Third key takeaway",
         "One crisp sentence pointing to broader impact, code availability, or open questions."),
    ]

    ty = 1.62
    tw = 6.98
    for idx, (num, ncol, ntint, ttitle, tbody) in enumerate(takeaways):
        if idx > 0:
            add_line(s13, MX, ty - 0.18, MX + tw, ty - 0.18, color=RULE, pt=0.6)
        add_rect(s13, MX, ty + 0.04, 0.64, 0.56, fill=ntint, rounded=True)
        add_text(s13, MX, ty + 0.04, 0.64, 0.56, num, size=18.0, bold=True, color=ncol,
                 align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE)
        add_text(s13, MX + 0.86, ty + 0.02, tw - 0.86, 0.38, ttitle, size=18.0, bold=True, color=INK)
        add_text(s13, MX + 0.86, ty + 0.46, tw - 0.86, 0.92, tbody, size=14.6, color=MUTED, line_spacing=1.35)
        ty += 1.68

    # Restored architectural Deep Navy closing panel on right
    px = MX + tw + 0.54
    pw = W - MX - px
    add_rect(s13, px, 1.52, pw, 5.18, fill=NAVY)
    add_rect(s13, px, 1.52, pw, 0.07, fill=GOLD_LIGHT)

    add_text(s13, px + 0.42, 2.02, pw - 0.84, 0.30, "QUESTIONS & DISCUSSION",
             size=10.5, bold=True, color=GOLD_LIGHT, font=FONT_MONO)
    add_text(s13, px + 0.42, 2.46, pw - 0.84, 0.95, "Thank You",
             size=38.0, bold=True, color=WHITE)
    add_line(s13, px + 0.42, 3.60, px + pw - 0.42, 3.60, color=NAVY_RULE, pt=0.8)
    add_text(s13, px + 0.42, 3.88, pw - 0.84, 2.45,
             "Author Name\nDepartment / Institution\nauthor@institution.edu\n\nAcknowledgments\nCollaborators · Funding Agency",
             size=13.8, color=ICE_SUB, line_spacing=1.48)

    out_path.parent.mkdir(parents=True, exist_ok=True)
    prs.save(out_path)
    print(f"Saved {'demo' if demo else 'template'} PPTX -> {out_path}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Build HKUST-inspired academic PPTX template.")
    parser.add_argument("--demo", action="store_true", help="Also generate demo PPTX populated with sample figures.")
    args = parser.parse_args()

    build_deck(OUT_TEMPLATE, demo=False)
    if args.demo:
        build_deck(OUT_DEMO, demo=True)
