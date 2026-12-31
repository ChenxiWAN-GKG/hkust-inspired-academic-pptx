# HKUST-Inspired Theme for `sci-brain-slides` + Touying

A Typst/Touying companion to the university house style in `scripts/build_template.py`
(PPTX template) and `scripts/matplotlib_theme.py` (Matplotlib figures), built as a clean,
fully parameterized layer on top of
[`@preview/sci-brain-slides:0.2.0`](https://github.com/GiggleLiu/sci-brain-slides)
(Touying `0.7.4`).

The theme configures Touying on an explicit **`960 × 540 pt`** canvas
(`13.333 × 7.5 in` at 72 pt/in — exact 1:1 PowerPoint widescreen 16:9 geometry),
rather than Typst's smaller `presentation-16-9` (`841.89 × 473.56 pt`). Every margin,
header rule, card height, color token, and typographic proportion matches the PPTX
1:1 while remaining 100% compatible with `sci-brain-slides` and `/write-slides`.

## Design Standards (Unified Structure, Distinct Semantics)

- **Strict ≤ 4 colors per slide — no uneven "3 blues + 1 random color" mixes:**
  - **Equal-rank structural layouts** (`outline_cards`, `three_highlights`, `quad_grid`,
    `process_steps`, `closing-slide`) default to unified **Deep Navy** (`#003366`) bars with
    **Warm Gold** (`#B5852A`) numerals (pass `accent-cycle:` to override).
  - **Semantic differentiation** (`visual_c`, theory blocks, multi-series plots) uses clearly
    separated muted academic accents: **Forest Sage** (`#2F6F56`, Definitions), **Deep Navy**
    (`#003366`, Theorems), **Warm Gold** (`#B5852A`, Intuition), **Slate Cerulean** (`#2B6287`,
    Observations / Panel A), **Dusty Plum** (`#5D4B7A`, Theme 2 / secondary category), and
    **Muted Terracotta** (`#A84A32`, Key Insights / Panel B).
- **Clutter-free minimal footer by default (`footer-style: "minimal"`):** Body slides omit the
  redundant bottom-left running title and hairline, leaving only a quiet page number bottom-right
  plus an optional per-slide citation (`#cite-footer[...]`) bottom-left. Pass
  `footer-style: "classic"` to restore the hairline + gold tick running footer.
- **Dark & Light cover variants:** `(deck.title-slide)(variant: "dark")` (deep navy + gold vertical
  bar, pairs with `deck.amat-logo`) and `(deck.title-slide)(variant: "light")` (warm paper +
  two-tone navy/gold vertical bar, pairs with `deck.amat-logo-dark`).
- **Built-in Theory, Formula & Conceptual Diagram helpers:** `equation_anatomy`, `eq_term`,
  `definition_box`, `theorem_box`, `intuition_box`, `takeaway_box`, `concept_flow`, plus seamless
  CeTZ vector illustrations.

## Files

- `palette.typ` — Editorial Academic Triad RGB tokens (`hkust-colors`, 1:1 with PPTX & Matplotlib),
  8% semantic tints, legacy aliases (`teal`, `coral`, `sage`, `indigo`), and `make-palette(overrides: ...)`.
- `theme.typ` — header/footer chrome (`minimal` & `classic`), body slide (`==`), explicit `hkust-slide`,
  section divider (`=`), Dark & Light cover, focus, and closing slides, plus `cite-footer`.
- `layouts.typ` — `make-hkust-layouts(pal, sizes, mono-font, lang: ...)` implementing the PPTX layout
  family (`outline_cards`, `visual_a`–`visual_e`, `three_highlights`, `quad_grid`, `process_steps`),
  theory/formula/concept layouts (`equation_anatomy`, `concept_flow`, `eq_term`, `definition_box`,
  `theorem_box`, `intuition_box`, `takeaway_box`), booktabs `data_table`, and HKUST `callout`.
- `lib.typ` — public entry point `setup-hkust(...)`, `hkust-colors`, and optional AMAT logos.

## Usage in a new talk

```typst
#import "@preview/sci-brain-slides:0.2.0": *
#import "../../hkust-typst/lib.typ": setup-hkust

#let deck = setup-hkust(
  font: sys.inputs.at("font", default: "Helvetica Neue"),
  mono-font: sys.inputs.at("mono-font", default: "Menlo"),
  cjk-font: sys.inputs.at("cjk-font", default: none),
  lang: sys.inputs.at("lang", default: "en"),
  text-size: float(sys.inputs.at("text-size", default: "20")) * 1pt,
  // footer-style: "minimal", // default (pass "classic" + footer-left: [...] for running footer)
  // palette-overrides: (navy: rgb("#002B5C")), // optional token overrides
)

#let pal = deck.palette
#let (
  outline_cards, visual_a, visual_b, three_highlights,
  equation_anatomy, concept_flow,
) = deck.layouts
#let (
  figbox, callout, data_table, hl, eq_term,
  definition_box, theorem_box, intuition_box, takeaway_box,
) = deck.gadgets
#let cite-footer = deck.cite-footer

#show: deck.theme.with(config-info(
  title: [Talk Title],
  subtitle: [Optional subtitle],
  author: [Author Name],
  institution: [Thrust / School, HKUST(GZ)],
  date: [Conference  ·  2026],
))

// Dark cover (default) with optional HKUST(GZ) AMAT reversed logo (or `logo: none`):
#(deck.title-slide)(
  variant: "dark",
  logo: deck.amat-logo,
  kicker: [INVITED SEMINAR],
)

// Or Light cover variant with dark-on-light AMAT logo:
// #(deck.title-slide)(variant: "light", logo: deck.amat-logo-dark, kicker: [INVITED SEMINAR])

// Contents without a redundant preceding section divider:
#(deck.slide)(title: [Contents], kicker: [OVERVIEW])[
  #outline_cards(items: (
    ("Background", "Motivation and central question"),
    ("Theory & Method", "Mathematical formulation and conceptual mechanism"),
    ("Results", "Empirical findings and comparison"),
    ("Conclusion", "Takeaways and open directions"),
  ))
]

= Theory & Method
Optional concise transition line shown on the navy section divider.

== Formula typography and structured theory highlight blocks
#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 18pt,
  definition_box(number: "1", title: [Title])[
    Introduce a core definition concisely here.
    $ "Formula" $
  ],
  theorem_box(number: "1", title: [Title])[
    State a main theorem or relation here.
    $ "Formula" $
  ],
  intuition_box(title: [Intuition / Scope])[
    Summarize what the formal statement means in plain language.
  ],
)
```

> **Typst 0.15 note:** Calling a function stored in a dictionary as `deck.title-slide(...)`
> fails in Typst 0.15. Always write `#(deck.title-slide)(...)` or bind it first
> (`#let title-slide = deck.title-slide`). Use content brackets `[...]` (not strings
> `"..."`) whenever text includes `*bold*`, `_italic_`, or `` `code` `` markup.

## `setup-hkust` parameters

| Parameter | Default | What it controls |
|---|---|---|
| `font` | `"Helvetica Neue"` | Body/title Latin font (`Arial` or bundled `Mulish` are great alternatives). Accepts a string or font array. |
| `mono-font` | `"Menlo"` | Kickers, labels, numbers, section indices (`DejaVu Sans Mono` on Windows/Linux) |
| `cjk-font` | `none` | Optional CJK fallback font (e.g. `"PingFang SC"`, `"Noto Sans SC"`). Builds `(font, cjk-font)` and `(mono-font, cjk-font)` stacks automatically. |
| `lang` | `"en"` | Document language (`"zh"` for Chinese-led decks so punctuation, leading, and labels match) |
| `text-size` | `20pt` | Base scale passed to sci-brain `type-scale` (scales headings, body, captions, and chrome proportionally) |
| `sizes` | `(:)` | Per-level overrides forwarded to `type-scale`, e.g. `(caption: 15pt)` |
| `palette-overrides` | `(:)` | Override any HKUST color (`navy`, `cerulean`, `gold`, `terracotta`, `paper`, …) or sci-brain semantic key (`primary`, `accent`, …) |
| `footer-style` | `"minimal"` | `"minimal"` (default: no running title or hairline; only optional citation + quiet slide number) or `"classic"` (hairline + gold tick + `footer-left`) |
| `footer-left` | `none` | Running footer text when `footer-style: "classic"` (defaults to `config-info` title) |
| `extra-config` | `(:)` | Extra Touying `config-*` dicts merged into `touying-slides.with(...)` |

Page geometry lives in `lib.typ` (`width: 960pt, height: 540pt`,
`margin: (top: 102pt, bottom: 50pt, x: 45pt)`, `header-ascent: 19pt`,
`footer-descent: 18pt`), yielding an exact `870 × 388 pt` body canvas.

## Slide-level & layout API

| Purpose | Function | Key arguments |
|---|---|---|
| Cover (Dark / Light) | `(deck.title-slide)` | `variant: "dark" \| "light"`, `visual: none \| image(...) \| auto`, `logo:` (`deck.amat-logo` / `deck.amat-logo-dark`), `logo-align:`, `kicker:` |
| Contents | `outline_cards` | `items: auto` or `(title, sub[, color])` tuples, `accent-cycle:`, `row-height:` |
| Section break | `= Section` | Automatic `01`, `02`, … numbering; optional body line becomes subtitle |
| Layout A (Text + Fig) | `visual_a` | `bullets:`, `takeaway:`, `fig:`, `caption:`, `ratio:`, `accent:`, `takeaway-accent:` |
| Layout B (Hero + 2 Callouts) | `visual_b` | `fig:`, `observation:`, `insight:`, `bottom:`, `ratio:`, `fig-height: 308pt` |
| Layout C (Synthesis + 3 Themes) | `visual_c` | `fig:`, `themes: ((title, body[, color]), ...)`, `label:`, `fig-height: 384pt` |
| Layout D (Full-width Hero) | `visual_d` | `fig:`, `caption:`, `summary:`, `fig-height: auto` |
| Layout E (Dual A/B) | `visual_e` | `a-title/a-fig/a-notes`, `b-...`, `a-color: pal.cerulean`, `b-color: pal.terracotta` |
| Equation Anatomy | `equation_anatomy` + `eq_term` | `equation` containing `#eq_term(kind: "cerulean" \| "gold" \| "terracotta" \| "navy")[...]`, `terms: ((title, body, kind), ...)` |
| Theory & Intuition Blocks | `definition_box`, `theorem_box`, `intuition_box`, `takeaway_box`, `theory_box` | Semantic 8%-tinted zero-miter boxes (auto-localized for `lang: "zh"`) |
| Conceptual Flow Strip | `concept_flow` | Array of `(title: ..., visual: ..., math: ..., body: ..., kind: ...)` dicts joined by crisp navy arrows |
| Three columns | `three_highlights` | positional `(title, overview, ((lead, detail), ...))` items |
| Four-part grid | `quad_grid` | positional `(title, body[, color])` items |
| Process / timeline | `process_steps` | positional `(title, body)` steps with horizontal rail, `note:` |
| Compact table | `data_table` | Classic HKUST three-line booktabs table (`highlight:`, `highlight-col:`) |
| Summary & closing | `(deck.closing-slide)` | `takeaways: ((title, body[, color]), ...)`, `contact:`, `thanks-title:` |
| Focus statement | `(deck.focus-slide)` | Optional `kicker:` + bold white statement on deep navy with gold left bar |

## Build commands (run from repository root)

```sh
# English showcase PDF (Helvetica Neue + Menlo)
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20

# Chinese showcase PDF (macOS PingFang SC)
typst compile slides/hkust-showcase-zh/main.typ slides/hkust-showcase-zh/main.pdf \
  --root . --input text-size=20 --input cjk-font="PingFang SC" --input lang=zh

# Brand-exact bundled fonts (Mulish + Noto Sans SC, cross-platform)
typst compile slides/hkust-showcase-zh/main.typ slides/hkust-showcase-zh/main.pdf \
  --root . --font-path fonts --input text-size=20 \
  --input font=Mulish --input cjk-font="Noto Sans SC" --input lang=zh
```

## Chinese (CJK) and brand fonts

Checked against the HKUST Brand Guidelines: English body copy specifies **Muli / Mulish**
(fallback Arial) and Chinese specifies **黑体** (Simplified: **思源黑体 / Noto Sans SC** or
Apple **PingFang SC**; Hong Kong Traditional: **PingFang HK**).

Setting `lang: "zh"` automatically optimizes CJK line leading (`0.80em`), removes extra ASCII
spaces after full-width punctuation (`：`), disables faux-italic on Chinese citations/pull-quotes,
and localizes default labels (`核心要点`, `定义`, `定理`, `物理直觉`, `核心结论`, `总结与核心结论`, `感谢聆听`).

Both OFL-licensed brand fonts are bundled in `fonts/`:
- `fonts/mulish/Mulish[wght].ttf` & `Mulish-Italic[wght].ttf` → `font: "Mulish"`
- `fonts/noto-sans-sc/NotoSansSC[wght].ttf` → `cjk-font: "Noto Sans SC"`

## Using with `/hkust-slides` and `/write-slides`

The canonical agent skill lives at [`skills/hkust-slides/SKILL.md`](../skills/hkust-slides/SKILL.md)
(packaged in [`skills/hkust-slides.skill`](../skills/hkust-slides.skill)). It follows the
file-based checkbox-locked `slides/<talk-name>/outline.md` workflow and enforces strict ≤ 4-color
discipline and mandatory page-by-page visual verification.
