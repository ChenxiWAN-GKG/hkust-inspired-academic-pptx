---
name: hkust-slides
description: User trigger. Use when building or converting a Typst + Touying scientific slide deck in the HKUST / HKUST(GZ) house style (deep navy, gold, warm alabaster paper, figure-first academic layouts adapted from the HKUST PPTX template). Composes with the write-slides skill, replacing sci-brain-slides' default setup() with setup-hkust(). Trigger on /hkust-slides, "HKUST slides", "HKUST(GZ) slides", "HKUST Touying slides", or requests to use setup-hkust.
---

# HKUST Academic Slides (`/hkust-slides`)

Build publication-grade Typst + Touying slide decks in the HKUST / HKUST(GZ) house
style (`960 × 540 pt`, exact 1:1 16:9 PPTX geometry) on top of
`@preview/sci-brain-slides` (Typst `0.14.0+`, verified on `0.15.1`).

## 1. Workflow: compose with `write-slides`

Read and follow the `write-slides` skill (`skills/write-slides/SKILL.md` in your
installed skills catalog) for the end-to-end presentation workflow:

1. **Load source context** (manuscript, brainstorm log, KB figures/references, or a
   source PPTX/deck to convert).
2. **Propose and agree on an outline** — topic, audience, talk duration, main claim,
   and a slide-by-slide plan with one claim-stating title and a layout/figure choice
   per slide. Wait for outline approval unless the user already provided one.
3. **Initialize, compose, compile, and visually review** every rendered PDF page
   (including `#pause` subslides), applying the HKUST theme setup and layout rules
   below wherever `write-slides` uses `setup(theme: ...)` or `theme: "brand"`.

If `write-slides` is not installed in the current environment, still follow the same
outline → compose → compile → visual-review loop directly.

## 2. Locate the HKUST theme (`HKUST_ROOT`) and initialize the talk

Keep the working directory at the user's active project so project figures and
`$KB/references.bib` resolve naturally.

Locate the theme source directory (`hkust-typst/lib.typ`):
1. If `hkust-typst/lib.typ` exists in the current working directory or an ancestor,
   that directory is `HKUST_ROOT`.
2. Otherwise use `/Users/guo/Documents/hkustgz/templates/hkust-inspired-academic-pptx`.
3. Verify `hkust-typst/lib.typ` exists before composing; if missing, ask the user for
   the path to their `hkust-inspired-academic-pptx` clone.

Never overwrite `slides/hkust-showcase/`. Initialize a fresh talk directory using the
latest published `@preview/sci-brain-slides`:

```sh
mkdir -p slides
typst init @preview/sci-brain-slides slides/<talk-name>
```

Keep line 1 of `slides/<talk-name>/main.typ` exactly as `typst init` wrote it (e.g.
`#import "@preview/sci-brain-slides:0.2.0": *`).

**Importing `hkust-typst/lib.typ`:**
- **Inside `HKUST_ROOT`**: import directly via
  `#import "../../hkust-typst/lib.typ": setup-hkust`.
- **Inside another research project**: copy `$HKUST_ROOT/hkust-typst/` (the 4 `.typ`
  files plus `assets/` if using `deck.amat-logo`) into `slides/hkust-typst/` (so the
  project remains self-contained and portable for coauthors with `--root .`) and import
  `#import "../hkust-typst/lib.typ": setup-hkust`. If using the bundled brand fonts
  (`Mulish` / `Noto Sans SC`), pass `--font-path "$HKUST_ROOT/fonts"`.

## 3. Deck boilerplate (`setup-hkust`)

Replace `setup(theme: ...)` in `slides/<talk-name>/main.typ` with `setup-hkust(...)`:

```typst
#import "@preview/sci-brain-slides:0.2.0": * // keep exact line 1 from typst init
#import "../../hkust-typst/lib.typ": setup-hkust // or "../hkust-typst/lib.typ" in external repos

#let deck = setup-hkust(
  font: sys.inputs.at("font", default: "Helvetica Neue"),
  mono-font: sys.inputs.at("mono-font", default: "Menlo"),
  cjk-font: sys.inputs.at("cjk-font", default: none),
  lang: sys.inputs.at("lang", default: "en"),
  text-size: float(sys.inputs.at("text-size", default: "20")) * 1pt,
  footer-left: [Author Name  ·  HKUST(GZ)],
)

#let sizes = deck.sizes
#let pal = deck.palette
#let (
  outline_cards, visual_a, visual_b, visual_c, visual_d, visual_e,
  three_highlights, quad_grid, process_steps, bottom_bar,
  spread, twocol, threecol, hero, cards,
) = deck.layouts
#let (figbox, callout, data_table, hl, rail_pull, stat_row, stacked_bar) = deck.gadgets
#let cite-footer = deck.cite-footer

#show: deck.theme.with(config-info(
  title: [Talk Title],
  author: [Author Name],
  institution: [Advanced Materials Thrust  ·  Function Hub  ·  HKUST(GZ)],
  date: [Venue  ·  Year],
))

// Uncluttered cover slide (`visual: none` by default; `deck.amat-logo` embeds the
// HKUST(GZ) Advanced Materials Thrust reversed logo at top-left; pass `logo: none` to omit).
#(deck.title-slide)(
  logo: deck.amat-logo,
  kicker: [INVITED SEMINAR],
)

// Contents slide without a redundant preceding section break:
#(deck.slide)(title: [Contents], kicker: [OVERVIEW])[
  #outline_cards(items: (
    ("Background & Motivation", "Context, central question, and objectives"),
    ("Method", "Core architecture and theoretical insight"),
    ("Results", "Main empirical findings and ablations"),
    ("Conclusion", "Takeaways, limitations, and next steps"),
  ))
]
```

**Why `setup-hkust` instead of `setup(theme: "brand")`:** `sci-brain-slides` `setup()`
only exposes five fixed themes and blends brand accents with lavender on a plain white
canvas. `setup-hkust` binds the exact HKUST palette (`#003366` navy, `#E0B44C`/`#B8860B`
gold, `#FAFAF8` warm alabaster paper, teal/coral/sage/indigo accents), exact
`960 × 540 pt` PPTX page geometry, custom cover/section/header/footer/closing chrome,
zero-miter cards, and HKUST-styled `data_table` (three-line booktabs) and `callout`
while keeping every `sci-brain-slides` layout and gadget API intact.

**Critical Typst 0.15 syntax rules:**
- Call functions stored in dicts with parentheses around the field access:
  `#(deck.title-slide)(...)`, `#(deck.slide)(...)`, `#(deck.closing-slide)(...)`,
  `#(deck.focus-slide)[...]`. Never write `#deck.title-slide(...)`.
- Bold/italic/inline-code formatting requires content blocks `[...]`, NOT quoted
  strings (`"*38%*"` and `` "`#pause`" `` print literal characters inside strings).
- Escape `@` in email addresses as `\@`.

## 4. Slide structure and layout selection

- `= Section Title` creates a full-bleed navy section divider with automatic gold
  numbering (`01`, `02`, …). Place an optional one-line transition sentence right
  under `= Section Title` to display a light-blue subtitle on the divider.
- `== Claim title` creates a content slide with the current section name as the gold
  mono kicker. Keep titles **one line** (≤ ~60 Latin chars or ≤ ~20 Chinese chars)
  and state the slide's claim rather than a generic topic label.
- Add `#cite-footer[Author et al., Venue Year.]` at the top of a `==` slide for a
  quiet right-aligned italic footer citation (automatically resets on the next slide).
- Use `#(deck.slide)(title: [...], kicker: [...], citation: [...])[ ... ]` when a slide
  needs a custom kicker (e.g., `OVERVIEW` on Contents before the first `= Section`).

Choose the layout that best fits each slide's visual structure (all support `#pause`):

| Slide purpose | Layout / call | Ideal figure ratio & key arguments |
|---|---|---|
| Cover | `#(deck.title-slide)(...)` | `visual: none` (default uncluttered cover, or `image(...)`), `logo:`, `logo-align: top + left`, `logo-box:`, `kicker:`, `extra:` |
| Contents / Roadmap | `#outline_cards(...)` | `items: ((title, sub[, color]), ...)` or omit for `auto` from `=` headings |
| Points + takeaway + figure | `#visual_a(...)` | Right fig `~1.3:1`; `bullets: ((lead, body), ...)`, `takeaway:`, `fig:`, `caption:` |
| Hero plot + 2 callouts + bar | `#visual_b(...)` | Wide plot `~2:1`; `fig:`, `observation:`, `insight:`, `bottom:` |
| Synthesis diagram + 3 themes | `#visual_c(...)` | Left visual `~1.65:1`; `fig:`, `themes: ((title, body[, color]), ...)`, `label:` |
| Full-width wide figure | `#visual_d(...)` | Panoramic `~2.7:1`; `fig:`, `caption:`, `summary:` |
| Side-by-side A/B comparison | `#visual_e(...)` | Two `~2.3:1` plots; `a-title/a-fig/a-notes`, `b-...`; pass `panel-height: 336pt` if adding `#pause` text below |
| Three parallel contributions | `#three_highlights((...))` | `((title, overview, ((lead, detail), ...)), ...)` (3 items) |
| 2×2 findings / framework | `#quad_grid((...))` | `((title, body[, color]), ...)` (4 items; body can contain compact figures) |
| Multi-step workflow / timeline | `#process_steps((...))` | `((title, body), ...)` (N steps with horizontal connector rail), `note:` |
| Exact reference numbers | `#data_table(...)` | Classic HKUST three-line booktabs table; `highlight: (row_idx,)`, `highlight-col:` |
| Mixed / custom compositions | `spread`, `twocol`, `threecol`, `callout`, `rail_pull`, `stat_row`, `stacked_bar`, `theorem`, `proof_box` | Native `sci-brain-slides` components — all inherit HKUST tokens; `callout` uses HKUST zero-miter styling |
| Summary + Thank You closing | `#(deck.closing-slide)(...)` | `takeaways: ((title, body), ...)`, `contact:`, `thanks-title:` |
| Final statement / quote | `#(deck.focus-slide)(kicker: [...])[...]` | Full-bleed navy statement with gold vertical bar |

**Figure sizing best practice:** Inside `visual_a`–`visual_e`, pass
`image("figures/name.svg", width: 100%, height: 100%, fit: "contain")` so figures
automatically scale cleanly inside their exact frame with zero clipping or distortion.

**Matching Matplotlib figures:** When generating new plots in Python, import
`PALETTE` and `apply_theme()` from `$HKUST_ROOT/scripts/matplotlib_theme.py` and save
as **SVG** (`dpi=300`) so lines, math, and labels stay crisp and color-matched.

For full parameter signatures and low-level helpers (`panel`, `figure_frame`,
`label_card`, `hkust_bullets`, `bottom_bar`), consult `$HKUST_ROOT/hkust-typst/README.md`
or `hkust-typst/layouts.typ`.

## 5. Fonts and Chinese (CJK) decks

- **English (macOS default):** `font: "Helvetica Neue"`, `mono-font: "Menlo"` (matches
  the PPTX with zero installs). On Linux/Windows pass
  `--input font=Arial --input mono-font="DejaVu Sans Mono"`.
- **Chinese on macOS (system fonts):** pass `--input cjk-font="PingFang SC" --input lang=zh`
  (Simplified, HKUST(GZ) default) or `--input cjk-font="PingFang HK" --input lang=zh`
  (Hong Kong Traditional). Setting `lang: "zh"` automatically increases CJK line
  leading, strips redundant spaces after full-width colons (`：`), disables faux-italic
  on Chinese citations/pull-quotes, and localizes default card/closing labels. See
  `$HKUST_ROOT/slides/hkust-showcase-zh/` for a complete 17-page Chinese reference deck.
- **HKUST brand-exact bundled fonts (cross-platform):** `$HKUST_ROOT/fonts/` bundles
  OFL-licensed `"Mulish"` (official English body font, formerly Muli) and
  `"Noto Sans SC"` (思源黑体). Pass `--font-path "$HKUST_ROOT/fonts"` on every
  `typst compile` / `typst watch` command, with
  `--input font=Mulish --input cjk-font="Noto Sans SC" --input lang=zh`.
- **Never** list uninstalled font names in fallback arrays (Typst warns on every
  missing family). For Matplotlib plots with Chinese text, add `"PingFang SC"` (or
  register `NotoSansSC[wght].ttf` via `matplotlib.font_manager.addfont`) to
  `plt.rcParams["font.sans-serif"]`.

## 6. Compile and visually verify

Compile from the project root (`--root .`):

```sh
# English deck
typst compile slides/<talk-name>/main.typ slides/<talk-name>/main.pdf \
  --root . --input text-size=20

# Simplified Chinese / bilingual deck (macOS)
typst compile slides/<talk-name>/main.typ slides/<talk-name>/main.pdf \
  --root . --input text-size=20 --input cjk-font="PingFang SC" --input lang=zh

# Brand-exact bundled Mulish + Noto Sans SC
typst compile slides/<talk-name>/main.typ slides/<talk-name>/main.pdf \
  --root . --font-path "$HKUST_ROOT/fonts" --input text-size=20 \
  --input font=Mulish --input cjk-font="Noto Sans SC" --input lang=zh
```

`setup-hkust` enables `breakable: false` and `detect-overflow: true`: slides never
split silently, and any overflow prints a warning. Treat **every** Typst warning as a
bug to fix (tighten prose, reduce `fig-height:`/`panel-height:`, or split the slide).

**Mandatory visual inspection before delivery:**
1. Confirm `typst compile` exits 0 with **zero warnings** and page size `960 × 540 pts`.
2. Inspect **every rendered page** (including all `#pause` subslides) visually via
   PDF/PNG rendering:
   - Every `==` slide title fits cleanly on one line with balanced air above and below.
   - Figures are crisp, legible, unclipped, and aligned with companion cards.
   - No literal markdown/backtick artifacts (`*bold*`, `` `#pause` ``) from string arguments.
   - Closing navy panel contact/acknowledgments have clean bottom margin (no clipping).
3. Run `how-to-review-figure` on figure-heavy slides if available.
4. Report the `.typ` and `.pdf` paths, resolved `@preview/sci-brain-slides:<version>`,
   exact compile command, and any unverified steps.
