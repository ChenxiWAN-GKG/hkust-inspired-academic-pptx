# HKUST-Inspired Theme for `sci-brain-slides` + Touying

A Typst/Touying port of the university house style in `scripts/build_template.py`
(PPTX template), built as a clean, fully parameterized layer on top of
[`@preview/sci-brain-slides:0.2.0`](https://github.com/GiggleLiu/sci-brain-slides)
(Touying `0.7.4`).

The theme configures Touying on an explicit **`960 × 540 pt`** canvas
(`13.333 × 7.5 in` at 72 pt/in — exact 1:1 PowerPoint widescreen 16:9 geometry),
rather than Typst's smaller `presentation-16-9` (`841.89 × 473.56 pt`). Every margin,
header/footer rule, card height, and typographic proportion matches the original PPTX
1:1 while remaining 100% compatible with `sci-brain-slides` and `/write-slides`.

## Why not `setup(theme: "brand")` alone?

`sci-brain-slides:0.2.0` `setup()` only accepts five theme names
(`academic`, `dark`, `minimal`, `vibrant`, `brand`). `theme: "brand"` only accepts a
single `primary` color, derives accents with a lavender mix, keeps a plain white
background, and uses sci-brain's generic chrome.

`setup-hkust` instead calls sci-brain's **lower-level factories** directly:

- reuses `type-scale(...)`, `gadgets(pal, sizes: ...)`, and `layouts(pal, sizes: ...)`;
- maps HKUST color tokens onto the full sci-brain palette vocabulary (`primary`,
  `accent`, `accent_deep`, `paper`, `paper_bg`, `hairline`, `success`, `warning`, …);
- replaces Touying's page geometry (`960 × 540 pt`), header/footer chrome, cover,
  section divider, focus, and closing slides;
- provides zero-miter PPTX layouts (`visual_a`–`visual_e`, `outline_cards`,
  `three_highlights`, `quad_grid`, `process_steps`) plus HKUST-styled `data_table`
  (classic three-line booktabs) and `callout` keeping exact sci-brain signatures.

Everything else from `/write-slides` and `sci-brain-slides` (`#pause`, `config-info`,
`spread`, `twocol`, `stat_row`, `stacked_bar`, `theorem`, `cetz-gadgets`,
`pin-gadgets`, `chat-gadgets`) works out of the box.

## Files

- `palette.typ` — exact RGB tokens from `scripts/build_template.py` (`hkust-colors`),
  editorial pale fills, and `make-palette(overrides: ...)`.
- `theme.typ` — header/footer chrome, body slide (`==`), explicit `hkust-slide`,
  section divider (`=`), cover, focus, and closing slides, plus `cite-footer`.
- `layouts.typ` — `make-hkust-layouts(pal, sizes, mono-font)` implementing the
  13-slide PPTX layout family with zero-miter accent bars, horizontal timeline rail,
  booktabs `data_table`, and HKUST `callout`.
- `lib.typ` — public entry point `setup-hkust(...)` and `hkust-colors`.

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
  footer-left: [Your Name  ·  HKUST(GZ)],
  // palette-overrides: (navy: rgb("#002B5C")), // optional token overrides
)

#let pal = deck.palette
#let (outline_cards, visual_a, visual_b, three_highlights) = deck.layouts
#let (figbox, callout, data_table, hl) = deck.gadgets
#let cite-footer = deck.cite-footer

#show: deck.theme.with(config-info(
  title: [Talk Title],
  subtitle: [Optional subtitle],
  author: [Author Name],
  institution: [Thrust / School, HKUST(GZ)],
  date: [Conference  ·  2026],
))

// Special slides stored in a dict must be called with parentheses in Typst 0.15:
// `visual: none` by default (uncluttered cover); `deck.amat-logo` embeds the
// HKUST(GZ) Advanced Materials Thrust reversed logo at top-left (or pass `logo: none`).
#(deck.title-slide)(
  logo: deck.amat-logo,
  kicker: [INVITED SEMINAR],
)

// Contents without a redundant preceding section divider:
#(deck.slide)(title: [Contents], kicker: [OVERVIEW])[
  #outline_cards(items: (
    ("Background", "Motivation and central question"),
    ("Results", "Empirical findings and comparison"),
  ))
]

= Background
Optional concise transition line shown on the navy section divider.

== Short claim-stating title that fits on one line
#cite-footer[Author et al., Nature 2025, 630, 123–129.]
#visual_a(
  bullets: (("Point 1:", "Short evidence statement."),),
  takeaway: [The one-sentence takeaway.],
  fig: image("figures/result.svg", width: 100%, height: 100%, fit: "contain"),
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
| `lang` | `"en"` | Document language (`"zh"` for Chinese-led decks so punctuation and line-breaking match) |
| `text-size` | `20pt` | Base scale passed to sci-brain `type-scale` (scales all headings, body, captions, and chrome proportionally) |
| `sizes` | `(:)` | Per-level overrides forwarded to `type-scale`, e.g. `(caption: 15pt)` |
| `palette-overrides` | `(:)` | Override any HKUST color (`navy`, `gold`, `paper`, `teal`, …) or sci-brain semantic key (`primary`, `accent`, …) |
| `footer-left` | `none` | Left footer text (defaults to `config-info` title) |
| `extra-config` | `(:)` | Extra Touying `config-*` dicts merged into `touying-slides.with(...)` |

Page geometry lives in `lib.typ` (`width: 960pt, height: 540pt`,
`margin: (top: 102pt, bottom: 50pt, x: 45pt)`, `header-ascent: 19pt`,
`footer-descent: 18pt`), yielding an exact `870 × 388 pt` body canvas.

## Slide-level & layout API

`setup-hkust` returns: `theme`, `palette`, `sizes`, `font`, `mono-font`, `gadgets`,
`layouts` (sci-brain + HKUST merged), `title-slide`, `section-slide`, `focus-slide`,
`closing-slide`, `slide`, `body-slide`, and `cite-footer`.

### PPTX layout mapping

| PPTX slide | Function | Key arguments |
|---|---|---|
| 1 Cover | `(deck.title-slide)` | `visual: none` (default uncluttered, or `image(...)` / `auto`), `logo:`, `logo-align: top + left`, `logo-box: false`, `kicker:`, `extra:` |
| 2 Contents | `outline_cards` | `items: auto` or `(title, sub[, color])` tuples, `accent-cycle:`, `size:`, `row-height: auto` |
| 3 Section break | `= Section` | Automatic `01`, `02`, … numbering; optional body line becomes subtitle |
| 4 Layout A | `visual_a` | `bullets:`, `takeaway:`, `fig:`, `caption:`, `ratio:`, `accent:`, `fig-height: 384pt`, `takeaway-height: 86pt` |
| 5 Layout B | `visual_b` | `fig:`, `observation:`, `insight:`, `bottom:`, `ratio:`, `fig-height: 308pt`, `card-height: auto`, `bottom-height: 60pt` |
| 6 Layout C | `visual_c` | `fig:`, `themes: ((title, body[, color]), ...)`, `label:`, `ratio:`, `fig-height: 384pt`, `card-height: auto` |
| 7 Layout D | `visual_d` | `fig:`, `caption:`, `summary:`, `fig-height: auto`, `bottom-height: 56pt`, `accent:` |
| 8 Layout E | `visual_e` | `a-title/a-fig/a-notes/a-color`, `b-...`, `fig-height: 166pt`, `panel-height: 384pt`, `gap:` |
| 9 Three columns | `three_highlights` | positional `(title, overview, ((lead, detail), ...))` items, `card-height: 384pt`, `accent-cycle:` |
| 10 Four-part grid | `quad_grid` | positional `(title, body[, color])` items, `card-height: 181pt`, `accent-cycle:` |
| 11 Process / timeline | `process_steps` | positional `(title, body)` steps (with horizontal connector rail), `note:`, `card-height: 214pt` |
| 12 Compact table | `data_table` (in `deck.gadgets`) | Classic HKUST three-line booktabs table; exact sci-brain signature (`highlight:`, `highlight-col:`, `columns:`, `align:`) |
| 13 Summary & closing | `(deck.closing-slide)` | `takeaways: ((title, body[, color]), ...)`, `contact:`, `kicker:`, `title:`, `thanks-kicker:`, `thanks-title:`, `panel-height: 382pt` |
| Bonus focus slide | `(deck.focus-slide)` | Optional `kicker:` + bold white statement on deep navy with gold left bar |

## Build commands (run from repository root)

```sh
# Showcase PDF (Helvetica Neue + Menlo)
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20

# Live preview while editing
typst watch slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20

# Brand-exact bundled fonts (Mulish + Noto Sans SC)
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --font-path fonts --input text-size=20 \
  --input font=Mulish --input cjk-font="Noto Sans SC" --input lang=zh
```

## Chinese (CJK) and brand fonts

Checked against the HKUST Brand Guidelines (December 2025): English body copy specifies
**Muli / Mulish** (fallback Arial) and Chinese specifies **黑體** (Simplified:
**思源黑体 / Noto Sans SC** or Apple **PingFang SC** / **Heiti SC**; Hong Kong
Traditional: **PingFang HK** / **Heiti TC** / **LiHei Pro**).

Setting `lang: "zh"` automatically optimizes Chinese typesetting: generous CJK line
leading (`0.80em`), automatic removal of extra spaces after full-width punctuation
(`：` in bullet leads), non-italic Chinese footer citations and pull-quotes, and
localized default labels (`核心要点`, `核心结论`, `主要观测`, `关键洞见`, `三大核心维度`,
`总结与核心结论`, `感谢聆听`). See [`slides/hkust-showcase-zh/`](../slides/hkust-showcase-zh/)
for a complete 17-page Chinese showcase deck.

Both OFL-licensed brand fonts are bundled in `fonts/`:
- `fonts/mulish/Mulish[wght].ttf` & `Mulish-Italic[wght].ttf` → `font: "Mulish"`
- `fonts/noto-sans-sc/NotoSansSC[wght].ttf` → `cjk-font: "Noto Sans SC"`

Pass `--font-path fonts` whenever using these bundled fonts.

| Use case | `font` | `cjk-font` | Flags |
|---|---|---|---|
| English on macOS (PPTX match) | `"Helvetica Neue"` | `none` | default |
| Simplified Chinese on macOS | `"Helvetica Neue"` | `"PingFang SC"` | `--input cjk-font="PingFang SC" --input lang=zh` |
| Traditional Chinese (HK) on macOS | `"Helvetica Neue"` | `"PingFang HK"` | `--input cjk-font="PingFang HK" --input lang=zh` |
| Brand-exact cross-platform | `"Mulish"` | `"Noto Sans SC"` | `--font-path fonts --input font=Mulish --input cjk-font="Noto Sans SC" --input lang=zh` |
| Windows / Linux system fonts | `"Arial"` | `"Microsoft YaHei"` / `none` | `--input font=Arial --input mono-font="DejaVu Sans Mono"` |

## Using with `/hkust-slides` and `/write-slides`

The canonical agent skill lives at [`skills/hkust-slides/SKILL.md`](../skills/hkust-slides/SKILL.md)
(packaged for sharing in [`skills/hkust-slides.skill`](../skills/hkust-slides.skill)).

- **With `/hkust-slides` installed** (e.g., symlinked into your agent's skills directory,
  such as `~/.gemini/config/skills/hkust-slides` or unpacked from `skills/hkust-slides.skill`):
  > `/hkust-slides` Build a 20-minute talk on [topic] from [paper.pdf] for an engineering audience.
- **With plain `/write-slides` (no extra skill install needed):**
  > `/write-slides` Build a 20-minute talk on [topic] from [paper.pdf], following `skills/hkust-slides/SKILL.md` for HKUST theme setup, layouts, fonts, and build flags.

Both routes use a **file-based outline workflow with checkbox locking**: the agent
writes its draft slide plan to `slides/<talk-name>/outline.md` as plain Markdown
checkboxes (`- [ ]`, with title, layout, figure/CeTZ/placeholder plan, bullets, and
citations per slide) and stops. Edit that file directly, check `- [x]` on any slide
you want **locked** (the agent will not modify locked slides in `outline.md` or
`main.typ`), or reply with changes; the agent re-reads `outline.md` from disk on every
round and **does not write `main.typ` until you explicitly approve** (e.g. "build it").
Keep `outline.md` in the talk folder so the plan and lock state travel with the deck
in git.
