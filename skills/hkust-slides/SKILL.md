---
name: hkust-slides
description: User trigger. Use when building or converting a Typst + Touying scientific slide deck in the HKUST / HKUST(GZ) house style (deep navy, gold, warm alabaster paper, figure-first academic layouts adapted from the HKUST PPTX template). Composes with the write-slides skill, replacing sci-brain-slides' default setup() with setup-hkust(). Trigger on /hkust-slides, "HKUST slides", "HKUST(GZ) slides", "HKUST Touying slides", or requests to use setup-hkust.
---

# HKUST Academic Slides (`/hkust-slides`)

Build publication-grade Typst + Touying slide decks in the HKUST / HKUST(GZ) house
style (`960 × 540 pt`, exact 1:1 16:9 PPTX geometry) on top of
`@preview/sci-brain-slides` (Typst `0.14.0+`, verified on `0.15.1`).

## 1. Workflow: iterate on a checkboxed `outline.md` with the user

Follow the `write-slides` skill (load via the `Skill` tool with `skill: "write-slides"`,
or read `write-slides/SKILL.md` from the installed skills catalog) for context loading,
source fidelity, and visual review — **with the file-based outline & slide-locking
workflow below replacing chat-only outline discussion**.

All slide plans live at **`slides/<talk-name>/outline.md`** inside the active project
(both inside `HKUST_ROOT` and in external research repos, so multiple talks never
collide) so the user can edit bullets and lock finished slides directly in an editor.

### Checkbox locking rule (strict — applies across `1a`–`1d`)

Every slide in `outline.md` starts with a Markdown task checkbox:
- `- [ ]` — **unlocked**: open for the agent to draft, revise, or re-compose.
- `- [x]` — **locked / finalized**: the agent **MUST NOT edit** this slide in
  `outline.md` **or** its corresponding slide block in `main.typ` unless the user
  unchecks it back to `- [ ]` or explicitly instructs you to change that locked slide.
- **Only the user checks or unchecks boxes.** Always write new slides as `- [ ]` and
  never toggle any existing `[ ]`/`[x]` state on the user's behalf.

### 1a. Draft `outline.md` and STOP (hard approval gate)

1. Load the source context (manuscript, plotting scripts, brainstorm log, KB
   figures/references, or a source PPTX to convert) and clarify topic, audience,
   duration, and main claim.
2. Create the talk directory (`mkdir -p slides/<talk-name>`) and write a draft
   `outline.md` with `- [ ]` checkboxes using the template below. Do **not** write
   `main.typ` yet.
3. Reply briefly in chat with a short summary (deck length, section arc, any open
   questions) and the path to `slides/<talk-name>/outline.md`, reminding the user they
   can edit bullets directly, check `[x]` on any slide they want locked, and say
   **"build it"** when ready.
4. **End your turn and wait.** NEVER write or edit `main.typ` (or build slides) in the
   same turn you propose an outline — even in auto-permission mode — unless the user
   explicitly asked to skip outline review ("just build directly, no outline review").

`outline.md` template (clean checkboxed bullets; adapt headings to the talk):

```markdown
# Outline — <Talk Title>

- Audience / venue / duration: ...
- Main claim: ...
- Language / fonts: e.g. English (default) or Simplified Chinese (PingFang SC / Noto Sans SC)

## Slides

- [ ] Cover (`title-slide`)
  - Title: ... / Author: ... / Venue: ... / Date: ...
  - Logo: deck.amat-logo (or custom image / none)
- [ ] Contents (`outline_cards`, no section break before it)
  - Items: Section 1, Section 2, Section 3, Section 4
- [ ] Section: Background (`= Section`)
- [ ] <One-line claim title> (`visual_a`)
  - Bullets: Key point — short explanation; ...
  - Takeaway: ...
  - Figure: adapt `path/to/plot_fig1.py` -> `figures/fig1.svg` (or `cetz:` schematic / `TBD` placeholder)
  - Footer citation (optional): ...
- [ ] <One-line claim title> (`visual_e` with `#pause`)
  - Panel A: ... / Panel B: ...
  - Figure: `TBD` placeholder (until data is finalized)
- [ ] Summary & Thank You (`closing-slide`)
  - Takeaways: ... / Contact: ...
```

### 1b. Outline revision loop

Whenever the user replies with feedback or says they edited `outline.md`:
1. **Re-read `slides/<talk-name>/outline.md` from disk** (never rely on earlier chat memory).
2. Treat `outline.md` as the source of truth: preserve all user edits, bullet shorthand,
   and every `- [x]` locked slide verbatim.
3. Apply requested revisions only to `- [ ]` slides (or add new `- [ ]` slides), briefly
   summarize what changed, and **stop and wait again** until the user explicitly approves
   (e.g. "build it", "go ahead", "outline is ready").

### 1c. Prepare figures and compose after approval

Once approved:
1. **Re-read `slides/<talk-name>/outline.md` fresh from disk** immediately before
   touching figures or `main.typ`.
2. **Prepare figures** into `slides/<talk-name>/figures/` (see §4 for details):
   - **Existing plotting scripts** (e.g., manuscript plots): copy/adapt the script into
     `slides/<talk-name>/figures/` to apply the HKUST color palette and slide styling
     (`$HKUST_ROOT/scripts/matplotlib_theme.py`) and export crisp 300-DPI SVGs, without
     modifying the manuscript's original scripts or figures.
   - **Illustrations / schematics / diagrams**: prefer **CeTZ** (`@preview/cetz:0.5.2` +
     `cetz-gadgets(pal)`) directly in Typst (or in `slides/<talk-name>/figures/*.typ`)
     using `deck.palette` tokens.
   - **Unsettled / TBD plots**: leave clean built-in placeholders (omit `fig:` or use
     `visual_slot("TBD: ...")`) so the deck builds cleanly while figures are still in progress.
3. Follow §2 and §3 below to create `slides/<talk-name>/main.typ` (leaving `outline.md`
   intact) and compose slides matching the approved plan: slide order, claim titles,
   layout functions, bullets, figures, `#pause` steps, and footer citations. Label each
   slide block in `main.typ` with a brief comment matching `outline.md` so locked slides
   can be identified unambiguously later.
4. If compilation/visual review forces you to split, merge, or adjust an **unlocked**
   slide's layout, sync `outline.md` to match (keeping its `- [ ]` unchecked) and note
   the deviation when reporting.

### 1d. Updating an existing deck (post-build iteration)

When asked to revise an existing talk in `slides/<talk-name>/`:
1. **Re-read both `slides/<talk-name>/outline.md` and `slides/<talk-name>/main.typ`**
   from disk.
2. **Respect every `- [x]` lock**: leave locked slides untouched in both `outline.md`
   and `main.typ` (do not reword, re-layout, or reformat locked slide blocks).
3. For structural changes (adding, reordering, or re-scoping unlocked slides), update
   `outline.md` first and pause for approval if the changes are major; for targeted edits
   on `- [ ]` slides, update `main.typ` (and sync `outline.md`), recompile, and visually
   verify every changed page.

## 2. Locate the HKUST theme (`HKUST_ROOT`) and initialize the talk

Keep the working directory at the user's active project so project figures and
`$KB/references.bib` resolve naturally.

Locate the theme source directory (`hkust-typst/lib.typ`):
1. If `hkust-typst/lib.typ` exists in the current working directory or an ancestor,
   that directory is `HKUST_ROOT`.
2. Otherwise use `/Users/guo/Documents/hkustgz/templates/hkust-inspired-academic-pptx`.
3. Verify `hkust-typst/lib.typ` exists before composing; if missing, ask the user for
   the path to their `hkust-inspired-academic-pptx` clone.

Never overwrite `slides/hkust-showcase/` or `slides/hkust-showcase-zh/`. When creating
`slides/<talk-name>/main.typ` after outline approval, write it directly from the §3
boilerplate matching the exact `@preview/sci-brain-slides:<version>` imported in
`hkust-typst/lib.typ` (currently `0.2.0`) so `main.typ` and `hkust-typst/lib.typ` stay
version-aligned and `outline.md` is preserved untouched.

**Importing `hkust-typst/lib.typ`:**
- **Inside `HKUST_ROOT`**: import directly via
  `#import "../../hkust-typst/lib.typ": setup-hkust`.
- **Inside another research project**: copy `$HKUST_ROOT/hkust-typst/` (the 4 `.typ`
  files plus `assets/` if using `deck.amat-logo`) into `slides/hkust-typst/` (so the
  project remains self-contained and portable for coauthors with `--root .`) and import
  `#import "../hkust-typst/lib.typ": setup-hkust`. If using the bundled brand fonts
  (`Mulish` / `Noto Sans SC`), pass `--font-path "$HKUST_ROOT/fonts"`.

## 3. Deck boilerplate (`setup-hkust`)

Use this boilerplate in `slides/<talk-name>/main.typ` (matching the `@preview/sci-brain-slides`
version in `hkust-typst/lib.typ`):

```typst
#import "@preview/sci-brain-slides:0.2.0": *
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
  three_highlights, quad_grid, process_steps, bottom_bar, visual_slot,
  spread, twocol, threecol, hero, cards,
) = deck.layouts
#let (figbox, callout, data_table, hl, rail_pull, stat_row, stacked_bar, fit_height) = deck.gadgets
// Bind HKUST slide helpers locally so `#title-slide(...)` and `#focus-slide[...]`
// shadow sci-brain's defaults cleanly and avoid Typst 0.15 dict-call syntax:
#let (title-slide, focus-slide, closing-slide, hkust-slide, cite-footer) = (
  deck.title-slide, deck.focus-slide, deck.closing-slide, deck.slide, deck.cite-footer,
)

#show: deck.theme.with(config-info(
  title: [Talk Title],
  author: [Author Name],
  institution: [Advanced Materials Thrust  ·  Function Hub  ·  HKUST(GZ)],
  date: [Venue  ·  Year],
))

// Uncluttered cover slide (`visual: none` by default; `deck.amat-logo` embeds the
// HKUST(GZ) Advanced Materials Thrust reversed logo at top-left; pass `logo: none` to omit).
#title-slide(
  logo: deck.amat-logo,
  kicker: [INVITED SEMINAR],
)

// Contents slide without a redundant preceding section break:
#hkust-slide(title: [Contents], kicker: [OVERVIEW])[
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

## 4. Slide structure, layouts, figures, and CeTZ illustrations

- `= Section Title` creates a full-bleed navy section divider with automatic gold
  numbering (`01`, `02`, …). Place an optional one-line transition sentence right
  under `= Section Title` to display a light-blue subtitle on the divider.
- `== Claim title` creates a content slide with the current section name as the gold
  mono kicker. Keep titles **one line** (≤ ~60 Latin chars or ≤ ~20 Chinese chars)
  and state the slide's claim rather than a generic topic label.
- Add `#cite-footer[Author et al., Venue Year.]` at the top of a `==` slide for a
  quiet right-aligned footer citation (automatically resets on the next slide). If a
  talk also includes a full bibliography slide from `$KB/references.bib` (as in
  `write-slides`), wrap `#bibliography(...)` in `text(size: sizes.caption)[...]`.
- Use `#hkust-slide(title: [...], kicker: [...], citation: [...])[ ... ]` (or
  `#(deck.slide)(...)`) when a slide needs a custom kicker (e.g., `OVERVIEW` on
  Contents before the first `= Section`).

Choose the layout that best fits each slide's visual structure (all support `#pause`):

| Slide purpose | Layout / call | Ideal figure ratio & key arguments |
|---|---|---|
| Cover | `#title-slide(...)` | `visual: none` (default uncluttered cover, or `image(...)`), `logo:`, `logo-align: top + left`, `logo-box:`, `kicker:`, `extra:` |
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
| Summary + Thank You closing | `#closing-slide(...)` | `takeaways: ((title, body), ...)`, `contact:`, `thanks-title:` |
| Final statement / quote | `#focus-slide(kicker: [...])[...]` | Full-bleed navy statement with gold vertical bar |

**Figures, plotting scripts, CeTZ diagrams, and placeholders:**
- **Adapting existing manuscript plotting scripts:** Never overwrite the manuscript's
  original scripts or paper figures. Copy the script into `slides/<talk-name>/figures/`
  (or import its data loader), apply `$HKUST_ROOT/scripts/matplotlib_theme.py`
  (`apply_theme()` and `PALETTE`: navy `#003366`, teal `#2C6E7F`, coral `#C2593F`,
  sage `#2F7D5B`, indigo `#4E5D94`, clean despined white axes, slide-legible font sizes),
  match the layout's ideal aspect ratio above, and export as **SVG** (`dpi=300`).
- **SVG sizing inside layouts:** Inside `visual_a`–`visual_e`, pass
  `image("figures/name.svg", width: 100%, height: 100%, fit: "contain")` so figures
  automatically fill their exact frame cleanly with zero clipping or distortion.
- **Illustrations and schematics with CeTZ:** Prefer **CeTZ** for conceptual diagrams,
  architectures, mechanisms, and block schematics rather than static raster drawings:
  ```typst
  #import "@preview/cetz:0.5.2": canvas, draw
  #let (tensor, automaton-state, edge, flowbox) = cetz-gadgets(pal)
  // Wrap fixed-coordinate canvases in `fit_height(280pt, canvas(...))` to fit a frame cleanly.
  ```
  Use `pal.teal`, `pal.coral`, `pal.sage`, `pal.indigo`, `pal.navy`, `pal.ink`, and
  `pal.hairline` inside CeTZ `draw` calls so illustrations match plots and cards.
- **Placeholders for unsettled plots:** When a plot is not settled yet, omit `fig:`
  (uses the built-in matte placeholder) or pass `fig: visual_slot("TBD: <what goes here>")`
  so the deck compiles cleanly while data/figures are still evolving.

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
   - Figures and CeTZ illustrations are crisp, legible, unclipped, and aligned with companion cards.
   - No literal markdown/backtick artifacts (`*bold*`, `` `#pause` ``) from string arguments.
   - Closing navy panel contact/acknowledgments have clean bottom margin (no clipping).
3. Run `how-to-review-figure` on figure-heavy slides if available.
4. Report the `.typ`, `outline.md`, and `.pdf` paths, resolved
   `@preview/sci-brain-slides:<version>`, exact compile command, and any unverified steps
   (or remaining `TBD` placeholders).
