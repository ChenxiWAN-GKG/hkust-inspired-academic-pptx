# HKUST-Inspired Academic PPTX Template

A clean, **figure-first** widescreen (16:9) scientific presentation template for PowerPoint and Keynote — designed for **conference talks, invited seminars, thesis defenses, and research briefings**.

Classic deep navy (`#003366`) and gold (`#E0B44C`) anchor the Cover, Section Break, Closing Panel, and subtle header/footer chrome, while content slides stay calm, airy, and readable on warm alabaster paper (`#FAFAF8`) with restrained editorial accents.

> **Disclaimer**: This is an independent, unofficial academic presentation template. It contains **no** official university logos, seals, or trademarked imagery.

---

## Preview

| Cover | Text & Figure Split (Layout A) | Hero Data Plot (Layout B) |
| :---: | :---: | :---: |
| ![Cover](previews/slide-01-cover.png) | ![Text and Visual](previews/slide-04-text-visual.png) | ![Hero Plot](previews/slide-05-hero-plot.png) |

| Visual Synthesis (Layout C) | Side-by-Side Visuals (Layout E) | Summary & Closing |
| :---: | :---: | :---: |
| ![Visual Synthesis](previews/slide-06-visual-synthesis.png) | ![Dual Visuals](previews/slide-08-dual-visual.png) | ![Summary and Closing](previews/slide-13-summary-closing.png) |

---

## Quick Start

1. Download **[template/HKUST_Inspired_Academic_Template.pptx](template/HKUST_Inspired_Academic_Template.pptx)** (56 KB, 100% native vector shapes).
2. Open in **PowerPoint** or **Keynote** and duplicate whichever layouts fit your talk.
3. Click any gray visual placeholder **once** and press `Delete` to replace it with your own 300-DPI figure.
4. Footer page numbers use native OpenXML automatic slide-number fields — they renumber automatically as you add or reorder slides.

---

## Included Layouts (13 Slides)

| Slide | Layout | Best Used For |
| :---: | :--- | :--- |
| **01** | **Cover** | Deep navy (`#003366`) + gold accent bar + optional right cover visual |
| **02** | **Contents** | Four-section talk overview |
| **03** | **Section Break** | Full-bleed navy transition slide between major sections |
| **04** | **Visual Layout A** | Left text + takeaway callout, right figure (`42% / 58%`) + footer citation style |
| **05** | **Visual Layout B** | Left hero data plot (`~2:1`) + two stacked side callouts + bottom impact bar |
| **06** | **Visual Layout C** | Left synthesis visual (`~1.65:1`, e.g., Venn / mechanism map) + three grouped theme cards |
| **07** | **Visual Layout D** | Full-width hero figure, spectrum, schematic, or derivation + single caption bar |
| **08** | **Visual Layout E** | Side-by-side dual visual comparison (`Figure A` vs. `Figure B`) |
| **09** | **Three Columns** | Three key contributions, quantitative highlights, or parallel themes |
| **10** | **Four-Part Grid** | `2×2` findings, sub-figures, open challenges, or discussion questions |
| **11** | **Process & Timeline** | Four-step workflow, experimental procedure, or research roadmap |
| **12** | **Compact Data Table** | Classic academic three-line table (*use sparingly when exact numbers are needed*) |
| **13** | **Summary & Thank You** | Three crisp takeaways + dark closing panel with contact & acknowledgments |

---

## Color Palette & Matching Matplotlib Theme

### Brand Chrome (Cover, Section Break, Closing, Header/Footer)
| Role | Hex |
| :--- | :--- |
| Deep Academic Navy | `#003366` |
| Luminous Gold (on dark) | `#E0B44C` |
| Warm Gold (on light) | `#B8860B` |

### Content Canvas & Semantic Accents
| Role | Hex |
| :--- | :--- |
| Warm Paper Canvas | `#FAFAF8` |
| Card Fill / Matte Slot | `#FFFFFF` / `#F3F5F7` |
| Primary Ink / Body Slate | `#1E242B` / `#55606E` |
| Hairline Border | `#DDE1E6` |
| Slate-Teal (Primary Data) | `#2C6E7F` |
| Warm Coral (Highlight / Contrast) | `#C2593F` |
| Sage Green (Verified / Pass) | `#2F7D5B` |
| Slate Indigo (Reference / Secondary) | `#4E5D94` |

### Match Your Python Figures Automatically

Import the included helper [`scripts/matplotlib_theme.py`](scripts/matplotlib_theme.py) so your 300-DPI Matplotlib plots blend seamlessly into the slides:

```python
from scripts.matplotlib_theme import PALETTE, apply_theme

apply_theme()  # Sets 300 DPI, clean despined white axes, Helvetica Neue, and matching color cycle
```

---

## Regenerating or Customizing via Python

The `.pptx` file is generated purely from code ([`scripts/build_template.py`](scripts/build_template.py)), so you can tweak colors, margins, or fonts programmatically and rebuild in under a second:

```bash
uv run --with python-pptx python scripts/build_template.py
# or with pip:
# pip install python-pptx && python scripts/build_template.py
```

## Fonts & Cross-Platform Notes

- **macOS (PowerPoint / Keynote)**: Uses native `Helvetica Neue` + `Menlo` with zero extra installs.
- **Windows / Linux**: Smoothly falls back to `Arial` + `Consolas` (or substitute with open-source `Inter` / `IBM Plex Sans` + `JetBrains Mono`).

## Typst + Touying Theme & `/hkust-slides` Skill

This repository also includes a 1:1 Typst + Touying port built on [`@preview/sci-brain-slides`](https://github.com/GiggleLiu/sci-brain-slides) with exact `960 × 540 pt` geometry, zero-miter cards, booktabs tables, `#pause` reveals, and CJK / bundled brand font (`Mulish` + `Noto Sans SC`) support:

- **Theme source**: [`hkust-typst/`](hkust-typst/) ([documentation](hkust-typst/README.md))
- **English 17-page showcase**: [`slides/hkust-showcase/main.typ`](slides/hkust-showcase/main.typ) → [`main.pdf`](slides/hkust-showcase/main.pdf)
- **Chinese 17-page showcase**: [`slides/hkust-showcase-zh/main.typ`](slides/hkust-showcase-zh/main.typ) → [`main.pdf`](slides/hkust-showcase-zh/main.pdf)
- **Agent skill**: [`skills/hkust-slides/SKILL.md`](skills/hkust-slides/SKILL.md) (packaged as [`skills/hkust-slides.skill`](skills/hkust-slides.skill)), designed to compose cleanly with `/write-slides`

```bash
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20
```

## License

Released under the [MIT License](LICENSE) — free to use, modify, and share for academic and personal presentations.
