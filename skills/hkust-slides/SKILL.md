---
name: hkust-slides
description: User trigger. Use when building or converting a Typst + Touying scientific slide deck in the HKUST / HKUST(GZ) house style (navy/gold/warm-paper academic theme adapted from the Python PPTX template). Thin wrapper around the write-slides skill that overrides sci-brain theme setup with the local setup-hkust theme and PPTX layouts. Trigger on /hkust-slides, "HKUST slides", "HKUST Touying slides", or requests to use setup-hkust or hkust-typst.
---

# HKUST House Slides (`write-slides` wrapper)

Build Touying decks with HKUST's exact visual identity on top of `@preview/sci-brain-slides`.

## 1. Compose with `write-slides`

Call the `Skill` tool with `skill: "write-slides"` and follow its workflow: load source
context, propose an outline (one claim + figure idea per slide), get outline approval
before composing unless the user already approved an outline, then compose, compile,
and visually review rendered pages. Apply the overrides below wherever `write-slides`
specifies `setup(theme: ...)` or `theme: "brand"`.

## 2. Locate the theme project (`HKUST_ROOT`)

Use the directory containing `hkust-typst/lib.typ`:
1. If `hkust-typst/lib.typ` exists in the current working directory (or an ancestor of a
   file the user gave you), that directory is `HKUST_ROOT`.
2. Otherwise use `/Users/guo/Documents/hkustgz/templates/hkust-inspired-academic-pptx`.
3. Verify `hkust-typst/lib.typ` exists before writing code. If missing, ask the user for
   the path to their `hkust-inspired-academic-pptx` folder.

All builds run from `HKUST_ROOT` with `--root .` so figure paths resolve.

## 3. Initialize a new talk (never overwrite the showcase)

Never edit or overwrite `HKUST_ROOT/slides/hkust-showcase/`. Create a fresh deck folder:

```sh
cd "$HKUST_ROOT"
typst init @preview/sci-brain-slides slides/<talk-name>
```

Keep line 1 of `slides/<talk-name>/main.typ` exactly as `typst init` wrote it
(`#import "@preview/sci-brain-slides:0.2.0": *` as of this writing). Keep the relative
import `../../hkust-typst/lib.typ` from `slides/<talk-name>/main.typ`.

## 4. Replace `setup(...)` with `setup-hkust(...)`

Use this boilerplate in `slides/<talk-name>/main.typ` (adapt `footer-left` and
`config-info` to the talk; omit `cjk-font` or set `cjk-font: none` for pure English decks):

```typst
#import "@preview/sci-brain-slides:0.2.0": * // keep exact line 1 from typst init
#import "../../hkust-typst/lib.typ": setup-hkust

#let deck = setup-hkust(
  font: sys.inputs.at("font", default: "Helvetica Neue"),
  mono-font: sys.inputs.at("mono-font", default: "Menlo"),
  cjk-font: sys.inputs.at("cjk-font", default: none),
  lang: sys.inputs.at("lang", default: "en"),
  text-size: float(sys.inputs.at("text-size", default: "20")) * 1pt,
  footer-left: [Author Name · HKUST(GZ)],
)

#let sizes = deck.sizes
#let pal = deck.palette
#let (outline_cards, visual_a, visual_b, visual_c, visual_d, visual_e,
      three_highlights, quad_grid, process_steps, bottom_bar,
      spread, twocol, threecol, hero) = deck.layouts
#let (figbox, callout, data_table, hl, rail_pull) = deck.gadgets
#let cite-footer = deck.cite-footer

#show: deck.theme.with(config-info(
  title: [Talk title], subtitle: [Optional subtitle],
  author: [Author Name], institution: [Hub / Thrust, HKUST(GZ)], date: [Venue · Year],
))

#(deck.title-slide)(kicker: [HKUST(GZ) · SEMINAR]) // visual: image(...) optional
```

Why not `setup(theme: "brand")`: `sci-brain-slides` `setup()` only accepts five fixed
theme names and derives brand accents with a lavender mix. `setup-hkust` instead wraps
sci-brain's `type-scale`, `gadgets`, and `layouts` factories in the exact HKUST palette
and replaces Touying's header/footer/title/section/closing chrome.

**Typst 0.15 syntax rules (critical):**
- Functions stored in dicts must be called with parentheses around the field access:
  `#(deck.title-slide)(...)`, `#(deck.closing-slide)(takeaways: ..., contact: ...)`,
  `#(deck.focus-slide)[One-sentence takeaway]`. Never write `deck.title-slide(...)`.
  Destructure layouts/gadgets as above, or write `#let title-slide = deck.title-slide`.
- Bold/italic markup needs content blocks `[...]`, not strings (`"*bold*"` prints asterisks).
- Escape `@` in email addresses as `\@`.

## 5. Slide structure and layout selection

`= Section` creates a navy section divider with automatic gold numbering. `== Claim`
creates a content slide with a gold mono kicker (from the current `= Section` name),
one-line claim title, footer gold tick, and page number. Keep `==` titles under ~60 Latin
characters (or ~20 Chinese characters) so they stay on one line.

Map content to layouts in `deck.layouts` (all also inherit `#pause` support):

| Slide purpose | Layout / call | Key arguments |
|---|---|---|
| Cover | `#(deck.title-slide)(...)` | `visual:` (figure or `none`), `kicker:`, `extra:`; text from `config-info` |
| Contents | `#outline_cards(...)` | `items:` `(title, sub[, color])` tuples or omit for `auto` from `=` headings |
| Figure + bullets + takeaway | `#visual_a(...)` | `bullets: ((lead, body), ...)`, `takeaway:`, `fig:`, `caption:`, `fig-height:`, `ratio:` |
| Hero plot + 2 side callouts | `#visual_b(...)` | `fig:`, `observation:`, `insight:`, `bottom:`, `fig-height:`, `card-height:` |
| Synthesis figure + 3 themes | `#visual_c(...)` | `fig:`, `themes: ((title, body[, color]), ...)`, `fig-height:`, `card-height:` |
| Full-width wide schematic | `#visual_d(...)` | `fig:`, `caption:`, `summary:`, `fig-height:` |
| Two-panel A/B comparison | `#visual_e(...)` | `a-title/a-fig/a-notes/a-color`, `b-...`, `fig-height:`, `size:` (combine with `#pause`) |
| Three contributions | `#three_highlights((...))` | Positional `((title, body, ((lead, detail), ...)), ...)` (3 items) |
| 2×2 framework / findings | `#quad_grid((...))` | Positional `((title, body[, color]), ...)` (4 items) |
| Workflow / timeline | `#process_steps((...))` | Positional `((title, body), ...)` steps (any count), `note:` |
| Compact results table | `#data_table(...)` | Native sci-brain signature, e.g. `highlight: (2,)`; put Chinese labels in col 0 |
| Closing takeaways + thanks | `#(deck.closing-slide)(...)` | `takeaways: ((title, body), ...)`, `contact:`, `thanks-title:` |
| Big takeaway quote | `#(deck.focus-slide)[...]` or sci-brain `focus-slide` | Navy full-bleed statement (HKUST version) or sci-brain original |

Native sci-brain layouts and gadgets from `deck.layouts` / `deck.gadgets` (`spread`,
`twocol`, `hero`, `cards`, `callout`, `figbox`, `hl`, `rail_pull`, …) are also available
and render in HKUST colors automatically. For full parameter tables and helper
functions (`panel`, `figure_frame`, `label_card`, `hkust_bullets`), read
`HKUST_ROOT/hkust-typst/README.md` or `HKUST_ROOT/hkust-typst/layouts.typ` when needed.

**Citations and per-slide overrides:**
- Add `#cite-footer[Author et al., Nature 2025.]` at the start of a `==` slide body for a
  per-slide italic footer citation (resets automatically on the next slide).
- For a custom kicker on one slide, call `#(deck.slide)(title: [...], kicker: [...], citation: [...])[ ... ]`.

## 6. Fonts and Chinese (CJK)

- English-only: defaults `font: "Helvetica Neue"`, `mono-font: "Menlo"` match the PPTX.
  Cross-platform non-macOS: `--input font=Arial --input mono-font="DejaVu Sans Mono"`.
- macOS Chinese: pass `cjk-font` in `setup-hkust` (or `--input cjk-font=...` since boilerplate
  reads `sys.inputs`) plus `lang: "zh"`:
  - Simplified: `"PingFang SC"` (best pairing with Helvetica Neue, preinstalled on Mac).
  - Hong Kong Traditional: `"PingFang HK"`; literal brand 黑體 fallback: `"Heiti SC"` / `"Heiti TC"`.
- Brand-exact bundled fonts: `fonts/` in `HKUST_ROOT` contains `"Mulish"` (official English
  content font, formerly Muli) and `"Noto Sans SC"` (思源黑体 family). They are **not**
  installed system-wide, so **every `typst compile` and `typst watch` must add
  `--font-path fonts`** (run from `HKUST_ROOT`). Use `font: "Mulish", cjk-font: "Noto Sans SC"`.
- Figures: export Matplotlib plots as SVG (matching palette in `scripts/matplotlib_theme.py`).
  Never use uninstalled font names in font arrays (Typst warns on every missing family).

## 7. Compile and verify

Run from `HKUST_ROOT` (add `--font-path fonts` only if using the bundled `Mulish`/`Noto Sans SC`):

```sh
typst compile slides/<talk-name>/main.typ slides/<talk-name>/main.pdf \
  --root . --input text-size=20 --input cjk-font="PingFang SC" --input lang=zh
```

(Omit `--input cjk-font` and `--input lang` for pure English decks.)

`setup-hkust` sets `breakable: false` and `detect-overflow: true`: slides do **not** split
silently, so treat any overflow warning as an error to fix (shorten text, pass `size:` or
adjust `fig-height:`/`card-height:`). Render all pages to PNG (including all `#pause`
subslides) and inspect them visually for overlaps, clipped figures, and one-line titles
before delivering `slides/<talk-name>/main.pdf`.
