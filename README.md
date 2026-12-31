# HKUST-Inspired Academic Presentation Template (PPTX + Typst + Matplotlib)

A clean, **figure-first & theory-ready** widescreen (16:9) academic presentation system for **PowerPoint / Keynote** and **Typst + Touying** — designed for **conference talks, invited seminars, thesis defenses, and research briefings**.

Both tracks share an exact **`960 × 540 pt` (`13.333 × 7.5 in`)** 1:1 canvas, **Dark & Light covers**, **minimal clutter-free footers**, **single-click neutral visual placeholders**, **built-in CJK (Chinese) typesetting**, and a cohesive **≤ 4-color academic palette** synced across PPTX, Typst, and 300-DPI Matplotlib plots.

> **Disclaimer**: This is an independent academic presentation template. The downloadable `.pptx` ships logo-free by default; `hkust-typst/assets/` includes optional HKUST(GZ) Advanced Materials Thrust logos (`deck.amat-logo` for dark covers, `deck.amat-logo-dark` for light covers) intended for thrust/internal talks (pass `logo: none` to omit).

---

## Preview

### Typst + Touying (`hkust-typst/` — built on `sci-brain-slides:0.2.0`)

| Dark Cover (`variant: "dark"`) | Light Cover (`variant: "light"`) | Contents (Unified Navy + Gold) |
| :---: | :---: | :---: |
| ![Typst Dark Cover](previews/typst/en-cover-dark.png) | ![Typst Light Cover](previews/typst/en-cover-light.png) | ![Typst Contents](previews/typst/en-contents.png) |

| Visual Synthesis (Layout C) | Conceptual Mechanism & Intuition | Governing Equation & Formal Theory |
| :---: | :---: | :---: |
| ![Typst Layout C](previews/typst/en-layout-c.png) | ![Typst Concept](previews/typst/en-concept.png) | ![Typst Theory Equation](previews/typst/en-theory-equation.png) |

| Summary & Closing | Chinese Dark Cover (`lang: "zh"`) | Chinese Equation & Theory |
| :---: | :---: | :---: |
| ![Typst Closing](previews/typst/en-closing.png) | ![Typst ZH Cover](previews/typst/zh-cover.png) | ![Typst ZH Theory Equation](previews/typst/zh-theory-equation.png) |

### PowerPoint / Keynote (`template/HKUST_Inspired_Academic_Template.pptx`)

| Dark Cover | Light Cover | Contents (Unified Navy + Gold) |
| :---: | :---: | :---: |
| ![PPTX Dark Cover](previews/pptx/pptx-cover-dark.png) | ![PPTX Light Cover](previews/pptx/pptx-cover-light.png) | ![PPTX Contents](previews/pptx/pptx-contents.png) |

| Conceptual Mechanism & Intuition | Governing Equation & Formal Theory | Summary & Closing |
| :---: | :---: | :---: |
| ![PPTX Concept](previews/pptx/pptx-concept.png) | ![PPTX Theory Equation](previews/pptx/pptx-theory-equation.png) | ![PPTX Closing](previews/pptx/pptx-closing.png) |

---

## Color Standard (Unified Structure, Distinct Semantics — ≤ 4 Colors / Slide)

Rather than mixing multiple nearly identical shades of blue on one slide, the palette follows one simple rule:

- **Equal-rank structural slides** (*Contents*, *Three Columns*, *2×2 Grid*, *Process & Timeline*, *Conceptual Stages*, *Summary & Takeaways*): **Unified Deep Navy (`#003366`)** bars with **Warm Ochre Gold (`#B5852A`)** numerals — calm, architectural, and free of rainbow clutter.
- **Semantic differentiation** (*Visual Layouts A/B/C/E*, *Governing Equation & Formal Theory*, *Multi-series plots*): **Clearly separated muted academic accents** (strictly ≤ 4 colors per slide):

| Role | Light Slide (`#FCFCFA`) | Dark Slide (`#003366`) | Where Used |
| :--- | :--- | :--- | :--- |
| **Major Title** | Charcoal Ink `#1A1F26` | White `#FFFFFF` | High-contrast 1-line slide headings |
| **Section Kicker & Numerals** | Warm Ochre Gold `#B5852A` | Luminous Gold `#E0B44C` | Eyebrow kickers, structural `01–04` indices, Intuition blocks |
| **Structural Framing & Theorems** | Deep Navy `#003366` (`#EDF2F7` tint) | Deep Navy `#003366` | Card bars, Process badges, Booktabs rules, Theorem blocks |
| **Observations / Panel A / Theme 1** | Slate Cerulean `#2B6287` (`#EAF3F8` tint) | — | Primary data curves, Panel A, Observation callouts |
| **Definitions / Consequence / Pass** | Forest Sage `#2F6F56` (`#EDF5F1` tint) | — | Definition blocks, Key Consequence, `callout(kind: "success")` |
| **Secondary Theme / Category** | Dusty Plum `#5D4B7A` (`#F2EFF6` tint) | — | Distinct middle category in 3-theme / multi-series splits |
| **Key Insight / Takeaway / Panel B** | Muted Terracotta `#A84A32` (`#F9EEEC` tint) | — | Key takeaways, Panel B contrast, focal data curves |
| **Footer Chrome (Default)** | Minimal: optional citation bottom-left + quiet page number `#8A94A0` bottom-right | None | Zero running title or hairline (`footer-style: "classic"` available in Typst) |

---

## Track 1 · Typst + Touying (`hkust-typst/`) & `/hkust-slides` Skill

Built cleanly on [`@preview/sci-brain-slides:0.2.0`](https://github.com/GiggleLiu/sci-brain-slides) (Touying `0.7.4`) with exact `960 × 540 pt` geometry, zero-miter cards, booktabs tables, `#pause` reveals, conceptual/theory layouts, and bundled OFL brand fonts (**Mulish** + **Noto Sans SC**):

- **Theme module**: [`hkust-typst/`](hkust-typst/) ([full API & layout docs](hkust-typst/README.md))
- **English 20-page template showcase**: [`slides/hkust-showcase/main.typ`](slides/hkust-showcase/main.typ) → [`main.pdf`](slides/hkust-showcase/main.pdf)
- **Chinese 20-page template showcase**: [`slides/hkust-showcase-zh/main.typ`](slides/hkust-showcase-zh/main.typ) → [`main.pdf`](slides/hkust-showcase-zh/main.pdf)
- **Agent skill**: [`skills/hkust-slides/SKILL.md`](skills/hkust-slides/SKILL.md) (packaged as [`skills/hkust-slides.skill`](skills/hkust-slides.skill)), supporting checkbox-locked `outline.md` planning, `$KB/references.bib`, CeTZ guidance, and visual verification

```bash
# English template deck (Helvetica Neue + Menlo)
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20

# Simplified Chinese template deck (macOS PingFang SC)
typst compile slides/hkust-showcase-zh/main.typ slides/hkust-showcase-zh/main.pdf \
  --root . --input text-size=20

# Cross-platform HKUST brand-exact bundled fonts (Mulish + Noto Sans SC)
typst compile slides/hkust-showcase-zh/main.typ slides/hkust-showcase-zh/main.pdf \
  --root . --font-path fonts --input text-size=20 \
  --input font=Mulish --input cjk-font="Noto Sans SC" --input lang=zh
```

---

## Track 2 · PowerPoint / Keynote (`.pptx`)

1. Download **[`template/HKUST_Inspired_Academic_Template.pptx`](template/HKUST_Inspired_Academic_Template.pptx)** (16 clean slides, 100% native vector shapes with East-Asian `<a:ea>` CJK fallback on every run).
2. Open in **PowerPoint** or **Keynote** and duplicate whichever layouts fit your talk (Dark & Light covers, Contents, Section Break, Visual Layouts A–E, Conceptual Mechanism, Governing Equation & Formal Theory, Three Columns, 2×2 Grid, Process & Timeline, Compact Booktabs Table, and Summary & Takeaways).
3. Click any matte visual placeholder **once** and press `Delete` to replace it with your own 300-DPI figure or equation.
4. Bottom-right page numbers use native OpenXML automatic slide-number fields — they renumber automatically as you add or reorder slides.

### Regenerating or Customizing via Python

```bash
uv run --with python-pptx python scripts/build_template.py
```

---

## Track 3 · Matching 300-DPI Matplotlib Figures

Import [`scripts/matplotlib_theme.py`](scripts/matplotlib_theme.py) so Python plots inherit the exact same palette (`navy`, `terracotta`, `sage`, `plum`, `cerulean`, `gold`), despined warm-ivory axes, and optional CJK font fallbacks (`cjk=True`):

```python
from scripts.matplotlib_theme import PALETTE, apply_theme

apply_theme()          # 300 DPI, despined warm-ivory canvas (#FCFCFA), matching color cycle
# apply_theme(cjk=True)  # Enable Chinese axis/legend font fallback
```

---

## License

Released under the [MIT License](LICENSE) — free to use, modify, and share for academic and personal presentations. Bundled fonts (`Mulish`, `Noto Sans SC`) remain under their respective SIL Open Font Licenses in [`fonts/`](fonts/).
