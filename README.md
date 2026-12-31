# HKUST-Inspired Academic Presentation Template (PPTX + Typst + Matplotlib)

A unified, **figure-first & theory-ready** widescreen (16:9) academic presentation system for **PowerPoint / Keynote** and **Typst + Touying** — designed for **conference talks, invited seminars, thesis defenses, and research briefings**.

Both tracks share an exact **`960 × 540 pt` (`13.333 × 7.5 in`)** 1:1 canvas, **Dark & Light covers**, **minimal clutter-free footers**, **built-in CJK (Chinese) typesetting**, and a strict **≤ 4-color Editorial Academic Triad** synced across PPTX, Typst, and 300-DPI Matplotlib plots.

> **Disclaimer**: This is an independent academic presentation template. The downloadable `.pptx` ships logo-free by default; `hkust-typst/assets/` includes optional HKUST(GZ) Advanced Materials Thrust logos (`deck.amat-logo` for dark covers, `deck.amat-logo-dark` for light covers) intended for thrust/internal talks (pass `logo: none` to omit).

---

## Visual Previews

### Typst + Touying (`hkust-typst/` — built on `sci-brain-slides:0.2.0`)

| Dark Cover (`variant: "dark"`) | Light Cover (`variant: "light"`) | Visual Layout A (Minimal Footer) |
| :---: | :---: | :---: |
| ![Typst Dark Cover](previews/typst/01-cover-dark.png) | ![Typst Light Cover](previews/typst/02-cover-light.png) | ![Typst Layout A](previews/typst/03-visual-layout-a.png) |

| CeTZ Conceptual Diagram | Equation Anatomy (`eq_term`) | Summary & Closing |
| :---: | :---: | :---: |
| ![Typst CeTZ Concept](previews/typst/04-cetz-concept.png) | ![Typst Equation Anatomy](previews/typst/05-equation-anatomy.png) | ![Typst Closing](previews/typst/06-summary-closing.png) |

| Chinese Dark Cover (`lang: "zh"`) | Chinese Equation Anatomy |
| :---: | :---: |
| ![Typst ZH Cover](previews/typst/07-zh-cover.png) | ![Typst ZH Equation Anatomy](previews/typst/08-zh-equation-anatomy.png) |

### PowerPoint / Keynote (`template/HKUST_Inspired_Academic_Template.pptx`)

| Dark Cover | Light Cover | Conceptual Diagram |
| :---: | :---: | :---: |
| ![PPTX Dark Cover](previews/pptx/01-cover-dark.png) | ![PPTX Light Cover](previews/pptx/02-cover-light.png) | ![PPTX Concept Diagram](previews/pptx/03-concept-diagram.png) |

| Equation Anatomy | Text & Figure Split | Summary & Closing |
| :---: | :---: | :---: |
| ![PPTX Equation Anatomy](previews/pptx/04-equation-anatomy.png) | ![PPTX Figure Split](previews/pptx/05-fig-split.png) | ![PPTX Closing](previews/pptx/06-summary-closing.png) |

---

## Strict Per-Slide Color Standard (Editorial Academic Triad)

Every slide obeys a **≤ 4-color discipline**: a calm **cool structural backbone** paired with restrained **warm earth focal accents** on warm alabaster paper (`#FCFCFA`). Multi-item cards progress tonally within the blue family instead of cycling unrelated rainbow colors.

### Role Assignment Standard

| Visual Role | Light Slide (`#FCFCFA`) | Dark Slide (`#003366`) | Notes |
| :--- | :--- | :--- | :--- |
| **Major Title** | Charcoal Ink `#1A1F26` (bold) | White `#FFFFFF` (bold) | High projection contrast, 1 line |
| **Section Kicker / Eyebrow** | Warm Ochre Gold `#B5852A` | Luminous Gold `#E0B44C` | Single institutional accent |
| **Body Text** | Ink `#1A1F26` (lead) / Slate `#55606E` | Ice Sub `#C7DBEE` | Calm neutral hierarchy |
| **Multi-Item Cards & Steps** | Navy `#003366` → Cerulean `#2B6287` → Mid Navy `#2B5B8A` + Terracotta `#A84A32` / Gold `#B5852A` | — | Tonal cool steps + 1 warm focal highlight |
| **Semantic Theory & Equation Highlights** | Cerulean (`#2B6287` / `#EAF3F8`) Definition · Navy (`#003366` / `#EDF2F7`) Theorem · Gold (`#B5852A` / `#FAF4E6`) Intuition · Terracotta (`#A84A32` / `#F9EEEC`) Takeaway | — | Soft 8% tint + crisp zero-miter accent bar |
| **Footer Chrome (Default)** | Minimal: optional italic citation bottom-left + quiet slide number `#8A94A0` bottom-right | None | No redundant running title or hairline (use `footer-style: "classic"` in Typst to opt in) |

---

## Track 1 · Typst + Touying (`hkust-typst/`) & `/hkust-slides` Skill

Built cleanly on [`@preview/sci-brain-slides:0.2.0`](https://github.com/GiggleLiu/sci-brain-slides) (Touying `0.7.4`, CeTZ `0.5.2`) with exact `960 × 540 pt` geometry, zero-miter cards, booktabs tables, `#pause` reveals, theory/equation layouts, and bundled OFL brand fonts (**Mulish** + **Noto Sans SC**):

- **Theme module**: [`hkust-typst/`](hkust-typst/) ([full API & layout docs](hkust-typst/README.md))
- **English 22-page showcase**: [`slides/hkust-showcase/main.typ`](slides/hkust-showcase/main.typ) → [`main.pdf`](slides/hkust-showcase/main.pdf)
- **Chinese 22-page showcase**: [`slides/hkust-showcase-zh/main.typ`](slides/hkust-showcase-zh/main.typ) → [`main.pdf`](slides/hkust-showcase-zh/main.pdf)
- **Agent skill**: [`skills/hkust-slides/SKILL.md`](skills/hkust-slides/SKILL.md) (packaged as [`skills/hkust-slides.skill`](skills/hkust-slides.skill)), supporting checkbox-locked `outline.md` planning and visual verification

```bash
# English showcase (Helvetica Neue + Menlo)
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20

# Simplified Chinese showcase (macOS PingFang SC)
typst compile slides/hkust-showcase-zh/main.typ slides/hkust-showcase-zh/main.pdf \
  --root . --input text-size=20

# Cross-platform HKUST brand-exact bundled fonts (Mulish + Noto Sans SC)
typst compile slides/hkust-showcase-zh/main.typ slides/hkust-showcase-zh/main.pdf \
  --root . --font-path fonts --input text-size=20 \
  --input font=Mulish --input cjk-font="Noto Sans SC" --input lang=zh
```

---

## Track 2 · PowerPoint / Keynote (`.pptx`)

1. Download **[`template/HKUST_Inspired_Academic_Template.pptx`](template/HKUST_Inspired_Academic_Template.pptx)** (100% native vector shapes with East-Asian `<a:ea>` CJK fallback on every run).
2. Open in **PowerPoint** or **Keynote** and duplicate whichever layouts fit your talk (Dark & Light covers, Concept Diagram, Equation Anatomy, Formal Theory, Figure Splits, Dual A/B, Booktabs Table, and Summary/Closing).
3. Click any neutral visual placeholder **once** and press `Delete` to insert your own 300-DPI figure.
4. Bottom-right page numbers use native OpenXML automatic slide-number fields — they renumber automatically as you add or reorder slides.

### Regenerating or Customizing via Python

The `.pptx` file is generated purely from code ([`scripts/build_template.py`](scripts/build_template.py)):

```bash
uv run --with python-pptx python scripts/build_template.py
# Or rebuild with embedded demo figures:
uv run --with python-pptx --with pillow python scripts/build_template.py --demo
```

---

## Track 3 · Matching 300-DPI Matplotlib Figures

Import [`scripts/matplotlib_theme.py`](scripts/matplotlib_theme.py) so all Python plots inherit the exact Editorial Academic Triad tokens (`PALETTE`, `CYCLE`), despined warm-ivory axes, and optional CJK font fallbacks (`cjk=True`):

```python
from scripts.matplotlib_theme import PALETTE, apply_theme

apply_theme()          # 300 DPI, despined warm-ivory canvas (#FCFCFA), Editorial Triad cycle
# apply_theme(cjk=True)  # Enable Chinese axis/legend font fallback
```

Sample reproducible figures live in [`scripts/generate_demo_figures.py`](scripts/generate_demo_figures.py) → [`assets/demo-figures/`](assets/demo-figures/).

---

## License

Released under the [MIT License](LICENSE) — free to use, modify, and share for academic and personal presentations. Bundled fonts (`Mulish`, `Noto Sans SC`) remain under their respective SIL Open Font Licenses in [`fonts/`](fonts/).
