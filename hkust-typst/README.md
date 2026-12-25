# HKUST-Inspired Theme for `sci-brain-slides` + Touying

A Typst/Touying port of the university house style in `scripts/build_template.py`
(PPTX template), built as a thin, fully parameterized layer on top of
[`@preview/sci-brain-slides:0.2.0`](https://github.com/GiggleLiu/sci-brain-slides)
(Touying `0.7.4`).

Because Touying's `presentation-16-9` page is `960 × 540 pt` and PowerPoint's
`13.333 × 7.5 in` slide is also `960 × 540 pt` at 72 pt/in, the PPTX coordinates
and sizes map **1:1**.

## Why not `setup(theme: "brand")` alone?

`sci-brain-slides:0.2.0` `setup()` only accepts five theme names
(`academic`, `dark`, `minimal`, `vibrant`, `brand`). `theme: "brand"` only accepts a
single `primary` color, derives the rest of the palette with a lavender mix,
keeps a white background, and uses sci-brain's generic title/section/header
components. That cannot reproduce the HKUST navy/gold chrome, warm paper
(`#FAFAF8`), mono gold kicker, footer gold tick + citation, or the navy
cover/section/closing slides.

`setup-hkust` instead calls sci-brain's **lower-level factories** directly:

- reuses `type-scale(...)`, `gadgets(pal, sizes: ...)`, and `layouts(pal, sizes: ...)`;
- supplies a palette whose semantic keys (`primary`, `accent`, `accent_deep`,
  `paper_bg`, `hairline`, `success`, `warning`, …) are mapped to HKUST tokens, so
  native sci-brain layouts (`spread`, `twocol`, `hero`, `cards`, …) and gadgets
  (`callout`, `figbox`, `data_table`, `hl`, `rail_pull`, …) render in the HKUST style;
- replaces only the Touying page chrome (`slide-fn`, `new-section-slide-fn`,
  header/footer, background color) and adds the PPTX layout family to
  `deck.layouts`.

Everything else from `write-slides` and sci-brain (`#pause`, `config-info(...)`,
`deck.layouts`, `deck.gadgets`, `deck.palette`, `deck.sizes`) works unchanged.

## Files

- `palette.typ` — exact RGB tokens from `scripts/build_template.py` (`hkust-colors`)
  and `make-palette(overrides: ...)`.
- `theme.typ` — header/footer, body slide (`==`), section divider (`=`), title,
  focus, and closing slides, plus `cite-footer`.
- `layouts.typ` — `make-hkust-layouts(pal, sizes, mono-font)` returning the 13-layout
  PPTX components and card/figure helpers.
- `lib.typ` — public entry point `setup-hkust(...)` and `hkust-colors`.

## Usage in a new talk

Initialize a starter somewhere and copy line 1 verbatim, or just write line 1 with
the resolved package version:

```typst
#import "@preview/sci-brain-slides:0.2.0": *
#import "<relative-path-to>/hkust-typst/lib.typ": setup-hkust

#let deck = setup-hkust(
  font: sys.inputs.at("font", default: "Helvetica Neue"),
  mono-font: sys.inputs.at("mono-font", default: "Menlo"),
  text-size: float(sys.inputs.at("text-size", default: "20")) * 1pt,
  footer-left: [Your Name · HKUST(GZ)],
  // palette-overrides: (navy: rgb("#002B5C")), // optional token overrides
)

#let pal = deck.palette
#let (visual_a, visual_b, three_highlights) = deck.layouts
#let (figbox, callout, hl) = deck.gadgets

#show: deck.theme.with(config-info(
  title: [Talk title],
  subtitle: [Optional subtitle],
  author: [Author Name],
  institution: [Thrust / School, HKUST(GZ)],
  date: [Conference · 2026],
))

// Special slides stored in a dict must be called with parentheses in Typst 0.15:
#(deck.title-slide)(visual: image("figures/cover.svg", width: 100%))

= Background

== Short claim-stating title that fits on one line
#cite-footer[Author et al., Nature 2025, 630, 123–129.]
#visual_a(
  bullets: (("Point 1:", "Short evidence statement."),),
  takeaway: [The one-sentence takeaway.],
  fig: image("figures/result.svg", width: 100%, height: 282pt, fit: "contain"),
)

// Per-slide kicker override:
#(deck.slide)(title: [Custom title], kicker: [CUSTOM KICKER], citation: [Source 2026])[
  Arbitrary body content, including sci-brain layouts and `#pause`.
]
```

Note: calling a function stored inside a dictionary as `deck.title-slide(...)` fails
in Typst 0.15 (`cannot call ...` on dict field access with method syntax). Always
use `#(deck.title-slide)(...)` or bind it first: `#let title-slide = deck.title-slide`.

## `setup-hkust` parameters

| Parameter | Default | What it controls |
|---|---|---|
| `font` | `"Helvetica Neue"` | Body/title Latin font (PPTX uses Helvetica Neue; `Arial` or `Mulish` are brand options). Can also be a font array `("Latin", "CJK")`. |
| `mono-font` | `"Menlo"` | Kickers, labels, numbers, section indices (`DejaVu Sans Mono` on Windows/Linux) |
| `cjk-font` | `none` | Optional CJK fallback font (e.g. `"PingFang SC"`). When set, builds `(font, cjk-font)` and `(mono-font, cjk-font)` stacks so Chinese renders in your chosen font everywhere, including mono labels. |
| `lang` | `"en"` | Document text language (`"zh"` for Chinese-led decks so punctuation/typography rules match) |
| `text-size` | `20pt` | Base size passed to sci-brain `type-scale` (scales normal, large, xlarge, caption, chrome) |
| `sizes` | `(:)` | Per-level overrides forwarded to `type-scale`, e.g. `(caption: 13pt)` |
| `palette-overrides` | `(:)` | Any token in `hkust-colors` (`navy`, `gold`, `paper`, `teal`, …) or sci-brain semantic key (`primary`, `accent`, …). Overriding `navy` automatically updates `primary` unless `primary` is also given explicitly. |
| `footer-left` | `none` | Left footer text (defaults to `config-info` title) |
| `extra-config` | `(:)` | Extra Touying `config-*` dicts merged into `touying-slides.with(...)` |

Page geometry (top/bottom/left-right margins, header-ascent, footer-descent) is in
`lib.typ` (`margin: (top: 100pt, bottom: 38pt, x: 45pt)`), and header/footer spacing
is in `theme.typ` — edit those constants if you want a larger body canvas or two-line
titles.

## Slide-level API returned by `setup-hkust`

`deck` also exposes: `theme`, `palette`, `sizes`, `font`, `mono-font`, `gadgets`,
`layouts` (sci-brain + HKUST merged), `title-slide`, `section-slide`, `focus-slide`,
`closing-slide`, `slide`, `body-slide`, `cite-footer`.

### PPTX layout mapping in `deck.layouts`

| PPTX slide | Layout function | Main arguments |
|---|---|---|
| 1 Cover | `(deck.title-slide)` | `visual: auto` (content or `none` for text-only), `kicker:`, `extra:`; title/author/etc. from `config-info` |
| 2 Contents | `outline_cards` | `items: auto` (from `=` headings) or `(title, sub[, color])` tuples, `accent-cycle:`, `size:`, `row-height:` |
| 3 Section divider | `= Section` (or `(deck.section-slide)`) | automatic gold `01`, `02`, … section numbering |
| 4 Layout A | `visual_a` | `bullets: ((lead, body), ...)`, `takeaway:`, `fig:`, `caption:`, `ratio:`, `accent:`, `size:`, `fig-height:` |
| 5 Layout B | `visual_b` | `fig:`, `observation:`, `insight:`, `bottom:`, `ratio:`, `insight-color:`, `fig-height:`, `card-height:`, `size:` |
| 6 Layout C | `visual_c` | `fig:`, `themes: ((title, body[, color]), ...)`, `label:`, `ratio:`, `fig-height:`, `card-height:`, `size:` |
| 7 Layout D | `visual_d` | `fig:`, `caption:`, `summary:`, `fig-height:`, `accent:`, `size:` |
| 8 Layout E | `visual_e` | `a-title/a-fig/a-notes/a-color`, `b-title/b-fig/b-notes/b-color`, `fig-height:`, `size:`, `gap:` |
| 9 Three columns | `three_highlights` | positional `(title, body, ((lead, detail), ...))` items, `accent-cycle:`, `size:` |
| 10 Four-part grid | `quad_grid` | positional `(title, body[, color])` items, `accent-cycle:`, `card-height:`, `size:` |
| 11 Process / timeline | `process_steps` | positional `(title, body)` steps (any count N), `note:`, `accent-cycle:`, `size:` |
| 12 Compact table | sci-brain `data_table` | native sci-brain signature with `highlight: (row-index,)` — uses HKUST tokens |
| 13 Summary & closing | `(deck.closing-slide)` | `takeaways: ((title, body), ...)`, `contact:`, `kicker:`, `title:`, `thanks-kicker:`, `thanks-title:` |

Additional closing style: `(deck.focus-slide)[One-sentence takeaway]` renders a navy
full-bleed statement slide. All native sci-brain layouts and gadgets from
`deck.layouts` / `deck.gadgets` are also available.

## Build commands (run from project root)

```sh
# Showcase PDF
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20

# Live preview while editing
typst watch slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20
```

The first compile downloads `@preview/sci-brain-slides:0.2.0` from Typst Universe
(requires network once); subsequent builds use the local package cache.

## Figures and fonts

- `scripts/matplotlib_theme.py` in the PPTX repo already defines `PALETTE` and
  `apply_theme()` with matching colors and font family. Exporting Matplotlib
  figures as **SVG** keeps text sharp and preserves vector quality (`image("...svg")`).
- Verified on macOS with `Helvetica Neue` and `Menlo` installed, Typst `0.15.1`
  (skill minimum is Typst `0.14.0`).
- If you move slides to Windows/Linux, pass `--input font="Arial"` (or `"Inter"`)
  and `--input mono-font="DejaVu Sans Mono"` so font fallback does not change metrics.
- Keep `==` claim titles concise enough for **one line** (roughly ≤ 65 characters at
  default size). `breakable: false` and `detect-overflow: true` are enabled so
  overfull slides warn instead of silently splitting onto an extra page.

---

## Chinese (CJK) and bilingual slides

### What the official HKUST Brand Guidelines say about fonts

Checked against [HKUST Brand Guidelines](https://brand.hkust.edu.hk/sites/default/files/bm_folder/HKUST_Brand_guideline.pdf)
(December 2025 edition; §4.3.3 p. 69 states HKUST(GZ) follows the same rules as HKUST):

| Context | English typeface | Chinese typeface |
|---|---|---|
| **Content text (body copy)** — §5.0 pp. 70–72 (and §4.3.3 p. 69 for HKUST(GZ)) | **Muli** (now distributed as **Mulish** on Google Fonts); fallback **Arial** | **黑體（蘋果儷黑體 / 微軟正黑體）** — Heiti family (Apple's LiHei/Heiti on macOS; Microsoft JhengHei on Windows) |
| **University logotype / logo text** — §3.1.6 p. 38, §4.1 p. 62 | **Futura Medium** | Traditional: **黑體**; Simplified: **思源黑体（简体中文版）** (Source Han Sans SC) |
| **Video subtitles** — §8.4 p. 120 | Avenir Next (Medium) | Traditional: **黑體**; Simplified: **思源黑体–简体中文版** |

The guideline also recommends **embedding fonts** so output never reflows — Typst
embeds fonts into the compiled PDF automatically.

Note on scope: your PPTX house template uses Helvetica Neue + Menlo. The guideline's
Futura Medium / Muli / 黑體 are the university's formal identity and content typefaces;
Helvetica Neue is your lab/template's adaptation. For English text, Helvetica Neue
and Arial are metrically near-identical in feel (Arial is explicitly allowed as the
brand fallback). For Chinese text, every guideline-named font is a **黑體 (sans-serif
gothic)** — no serif (宋體/明體) fonts for body text.

### Translating brand names into Typst font family names

Typst takes exact installed family names (and warns on missing names even if a later
fallback works). On this Mac (`typst fonts` checked):

| Brand name | macOS family name(s) | Windows family name(s) | Cross-platform / open source |
|---|---|---|---|
| 蘋果儷黑體 / 黑體 (Traditional) | `"LiHei Pro"` (儷黑 Pro), `"Heiti TC"`, `"PingFang HK"` | `"Microsoft JhengHei"` (微軟正黑體 — guideline literal name) | `"Noto Sans TC"` / `"Source Han Sans TC"` (思源黑體) |
| 黑體 (Simplified) | `"Heiti SC"`, `"PingFang SC"` (Apple's modern 黑體 family) | `"Microsoft YaHei"` (微软雅黑 — standard SC UI sans; guideline names 微軟正黑體 for TC) | `"Noto Sans SC"` / `"Noto Sans CJK SC"` / `"Source Han Sans SC"` (**思源黑体**, the exact SC logo & subtitle font) |
| Muli (English content) | `"Mulish"` (bundled in `fonts/` via `--font-path fonts`; not installed system-wide) | `"Mulish"` (with `--font-path fonts`) | `"Mulish"` (Google Fonts, OFL — bundled here) |
| Futura Medium (logotype only) | `"Futura"` (preinstalled on macOS) | `"Futura"` (often unavailable on Windows — reserve for logo artwork, not body text) | Use official SVG logo files instead |

**Bundled brand fonts in `fonts/` (already downloaded for you):** Neither `Mulish`
nor `Noto Sans SC` is installed system-wide on this Mac, so they are bundled locally
in the repository's top-level `fonts/` folder (SIL Open Font License — license files
included alongside each font):

- `fonts/mulish/Mulish[wght].ttf` and `Mulish-Italic[wght].ttf` — Typst family `"Mulish"`, variable weights 200–900 (true bold, no faux bold).
- `fonts/noto-sans-sc/NotoSansSC[wght].ttf` — Typst family `"Noto Sans SC"`, variable weights 100–900 (`Noto Sans SC` is Google's distribution of Adobe `Source Han Sans SC` / 思源黑体 — same typeface and brand SC spec).

Because they live in a project folder rather than macOS system font folders, **you must
pass `--font-path fonts`** (run from the repository root) or set `TYPST_FONT_PATHS=fonts`
so Typst finds them. System fonts such as `Helvetica Neue` remain available alongside them:

```sh
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --font-path fonts --input text-size=20 \
  --input font=Mulish --input cjk-font="Noto Sans SC" --input lang=zh
```

Never list uninstalled font names in a fallback array "just in case" — Typst prints a
warning for every missing family on every compile.

### Recommended pairings for this template (visually tested)

The following pairings were compiled with `setup-hkust(..., cjk-font: ...)` and
visually inspected on Layout A and on sci-brain `data_table` + `callout` slides:

| Use case | `font` | `cjk-font` | Notes |
|---|---|---|---|
| **Simplified Chinese on macOS — best overall pairing** | `"Helvetica Neue"` | `"PingFang SC"` | Cleanest match to Helvetica Neue's proportions, generous bold weight for claim titles, even line spacing. Recommended default for HKUST(GZ) decks. |
| Simplified Chinese, literal 黑體 guideline wording on macOS | `"Arial"` | `"Heiti SC"` | Very close to brand 黑體 look; slightly tighter stroke weight than PingFang. |
| **Traditional Chinese for Hong Kong audiences** | `"Helvetica Neue"` | `"PingFang HK"` | Uses Hong Kong standard character forms (e.g. 骨, 直, 為) — best choice for HK Traditional text. |
| Traditional Chinese, literal 黑體 guideline wording | `"Arial"` | `"Heiti TC"` (or `"LiHei Pro"`) | `Heiti TC` is clean and compact; `LiHei Pro` (儷黑 Pro) matches 蘋果儷黑體 literally but has looser line spacing and slightly smaller-looking glyphs next to Latin text. |
| **Brand-exact open fonts — cross-platform (Win / macOS / Linux)** | `"Mulish"` | `"Noto Sans SC"` | Official English content typeface + official SC typeface family (思源黑体) with full true-bold weights. **Already bundled in `fonts/`** — pass `--font-path fonts` on every machine, no system install needed. |
| Simplified Chinese on Windows (system-only) | `"Arial"` | `"Microsoft YaHei"` | Preinstalled on Windows; use `"Microsoft JhengHei"` for Traditional Chinese per guideline wording. |

### How to enable Chinese support

In `main.typ` (or pass via `--input` — already wired in the showcase):

```typst
#let deck = setup-hkust(
  font: "Helvetica Neue",
  cjk-font: "PingFang SC", // add Chinese fallback for both body and mono labels
  lang: "zh",              // Chinese typography / punctuation rules
  footer-left: [郭老師 · 香港科技大學（廣州）],
)
```

Or from the command line with the showcase `main.typ`:

```sh
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20 \
  --input cjk-font="PingFang SC" --input lang=zh
```

Practical CJK tips:
- **Bold Chinese:** write markup content in square brackets — `("校準精度：", [誤差降低 *38%*])` —
  not asterisks inside plain strings (`"*38%*"` prints literal asterisks because strings
  are not parsed as markup). Plain strings are fine for unformatted text.
- **Tables:** sci-brain's `data_table` sets column 0 in the body font and value columns
  in monospace (`DejaVu Sans Mono`). Numeric/Latin values (`0.26`, `8.6 ms`) look best in
  value columns and Chinese labels in column 0; if you put Chinese in value columns it
  still renders cleanly via system fallback, with slightly different spacing.
- **Cover / section titles:** Chinese characters are visually denser than Latin; 16–22
  characters fits comfortably on one cover title line. If a Chinese section title is
  long, keep `= ...` under ~20 characters.
- **Figures with Chinese labels:** Matplotlib SVG text uses whatever font Matplotlib
  resolves — if your plots contain Chinese labels, set `plt.rcParams["font.sans-serif"]`
  to include `"PingFang SC"` (or `"Heiti SC"` / `"Arial Unicode MS"`) alongside
  `Helvetica Neue` in your plot script so SVG exports don't show missing-glyph boxes.
  To use the bundled `Noto Sans SC` in Matplotlib (which does not read Typst's
  `--font-path`), register it explicitly:
  ```python
  from matplotlib import font_manager
  font_manager.fontManager.addfont("fonts/noto-sans-sc/NotoSansSC[wght].ttf")
  plt.rcParams["font.sans-serif"] = ["Helvetica Neue", "Noto Sans SC"]
  ```
- **Portability:** Typst embeds all used font subsets into `main.pdf` by default, so
  sharing the PDF preserves Chinese fonts exactly as rendered.

---

## Working with `/write-slides` — short prompts (skill or markdown reference)

`write-slides` defaults to `setup(theme: "academic")`, so theme setup must be overridden.
All of its other behavior (outline approval, `#pause` reveals, sci-brain gadgets,
`--root .` compilation, visual page review) works unchanged with `setup-hkust`.
All theme instructions live in **one shared file**: `skills/hkust-slides/SKILL.md`.

### Option 1 (recommended): `/hkust-slides` wrapper skill

The wrapper skill is installed in your Kimi Work user skills directory and wraps
`write-slides` automatically (it loads `write-slides`, then applies the HKUST theme
rules). **Start a new chat** after installation so it appears in the skill catalog
and slash menu. Then your prompt is just:

> `/hkust-slides` Build a 20-minute talk on [topic] from [paper.pdf] for a general engineering audience.

Or for a Chinese talk / PPTX conversion:

> `/hkust-slides` Build a Simplified Chinese talk (cjk-font "PingFang SC", lang zh) from [paper.pdf].

> `/hkust-slides` Convert [old-deck.pptx] into Touying slides in `slides/old-deck/`.

To share with colleagues, send them `skills/hkust-slides.skill` (a zip archive they can
unpack into their user skills folder, or install via Kimi Work's skill management).

### Option 2 (no skill install needed): reference the instruction file

Anywhere inside `HKUST_ROOT`, a one-sentence prompt pointing to `skills/hkust-slides/SKILL.md`
is enough for plain `/write-slides`:

> `/write-slides` Build a 20-minute talk on [topic] from [paper.pdf]. Use the HKUST theme rules in `skills/hkust-slides/SKILL.md` instead of `setup(theme: ...)` (follow sections 2–7 for setup, layouts, fonts, and build flags).

For a Chinese talk just add one clause:

> Use Simplified Chinese (`cjk-font: "PingFang SC"`, `lang: "zh"`) in addition to the rules in `skills/hkust-slides/SKILL.md`.

Tips when prompting:
- **Relative paths:** `slides/my-talk/main.typ` needs `../../hkust-typst/lib.typ` to
  reach `hkust-typst/lib.typ`. If you move `hkust-typst/` or put decks elsewhere, adjust
  that one `#import` path (or install `hkust-typst` as a local Typst package `@local/...`
  so every deck uses the same `#import "@local/hkust-slides:0.1.0": *` with no relative path).
- **What to edit when tweaking:** theme colors → `hkust-typst/palette.typ` or per-deck
  `palette-overrides:`; header/footer/section/cover layout → `hkust-typst/theme.typ`;
  card/bullet/figure compositions → `hkust-typst/layouts.typ`; margins → `lib.typ`.
- **If you update theme instructions later:** edit the canonical
  `skills/hkust-slides/SKILL.md`, then copy it to
  `~/Library/Application Support/kimi-desktop/daimon-share/daimon/skills/hkust-slides/SKILL.md`
  (or `HKUST_ROOT` relative paths still work for Option 2).
