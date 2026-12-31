#import "@preview/sci-brain-slides:0.2.0": *
#import "../../hkust-typst/lib.typ": setup-hkust

// HKUST house theme (Editorial Academic Triad, minimal footer by default).
// Adjust font, mono font, text-size, footer-style, or palette tokens here
// (or via `--input font=...` and `--input text-size=...` on the command line).
#let deck = setup-hkust(
  font: sys.inputs.at("font", default: "Helvetica Neue"),
  mono-font: sys.inputs.at("mono-font", default: "Menlo"),
  cjk-font: sys.inputs.at("cjk-font", default: none),
  lang: sys.inputs.at("lang", default: "en"),
  text-size: float(sys.inputs.at("text-size", default: "20")) * 1pt,
  // Minimal footer is default; pass `footer-style: "classic", footer-left: [...]` for classic chrome.
  // Example brand override: palette-overrides: (navy: rgb("#002B5C")),
)

#let sizes = deck.sizes
#let pal = deck.palette
#let (spread, twocol, hero, cards) = deck.layouts
#let (
  outline_cards, visual_a, visual_b, visual_c, visual_d, visual_e,
  three_highlights, quad_grid, process_steps, bottom_bar, visual_slot,
  concept_flow,
) = deck.layouts
#let (
  figbox, callout, data_table, hl, rail_pull, stat_row, stacked_bar,
  theory_box, definition_box, theorem_box, intuition_box, takeaway_box,
) = deck.gadgets
#let cite-footer = deck.cite-footer

#show: deck.theme.with(config-info(
  title: [Presentation Title\ Goes Here],
  author: [Author Name],
  institution: [Department / Thrust  ·  Institution],
  date: [Venue / Event  ·  Date],
))

// 01 Dark Cover (default) — deep navy + luminous gold vertical bar + optional AMAT reversed logo.
#(deck.title-slide)(
  variant: "dark",
  logo: deck.amat-logo,
  kicker: [CONFERENCE / SEMINAR],
)

// 02 Light Cover (optional twin) — warm alabaster paper + two-tone navy/gold bar + dark AMAT logo.
#(deck.title-slide)(
  variant: "light",
  logo: deck.amat-logo-dark,
  kicker: [LIGHT COVER VARIANT  ·  OPTIONAL],
  subtitle: [Optional subtitle introducing the core theme],
)

// 03 Contents — restrained tonal cool progression + warm gold capstone (<= 4 colors).
#(deck.slide)(title: [Contents], kicker: [OVERVIEW])[
  #outline_cards(items: (
    ("Section 01 · Visual Layouts", "Figure-first compositions pairing clean plots with concise points"),
    ("Section 02 · Concepts & Formulas", "Abstract workflow blocks, math font placeholder, and theory callouts"),
    ("Section 03 · Structure & Tables", "Three-column highlights, 2×2 grids, timelines, and booktabs tables"),
    ("Section 04 · Summary & Closing", "Takeaway cards, dark closing panel, and focus statement slide"),
  ))
]

// 04 Section Break 01
= Visual Layouts
Five figure-first layouts pairing clean vector plots with structured takeaways.

// 05 Visual Layout A — with minimal bottom-left citation footer.
== Layout A connects three observations to one takeaway
#cite-footer[Reference: Author et al., Journal (Year).]
#visual_a(
  bullets: (
    ("Key point 1:", "First concise observation guiding the reader through the figure."),
    ("Key point 2:", "Second point explaining the main trend or comparison."),
    ("Key point 3:", "Third point connecting this evidence to your central claim."),
  ),
  takeaway: [One crisp takeaway sentence summarizing what the audience should remember.],
  fig: image("figures/hero_result.svg", width: 100%, height: 100%, fit: "contain"),
)

// 06 Visual Layout B.
== Layout B pairs a hero plot with two side callouts
#cite-footer[Reference: Dataset or experiment note.]
#visual_b(
  fig: image("figures/hero_result.svg", width: 100%, height: 100%, fit: "contain"),
  observation: [Primary quantitative observation from the figure.\ \ Key range or error bar summary.],
  insight: [Single decisive interpretation revealed by the comparison.],
  bottom: [*Bottom-line impact:* One sentence translating the result into broader significance.],
)

// 07 Visual Layout C.
== Layout C interprets a synthesis diagram through three themes
#visual_c(
  fig: image("figures/mechanism.svg", width: 100%, height: 100%, fit: "contain"),
  themes: (
    ("1. Theme A", "Brief description of the first dimension shown on the left."),
    ("2. Theme B", "Brief description of the second dimension or assumption."),
    ("3. Theme C", "Brief description of the third constraint or overlap."),
  ),
)

// 08 Visual Layout D.
== Layout D gives one wide schematic the full slide width
#visual_d(
  fig: image("figures/wide_pipeline.svg", width: 100%, height: 100%, fit: "contain"),
  summary: [*Summary caption:* One line explaining the wide architecture or derivation above.],
)

// 09–10 Visual Layout E — demonstrates `#pause` stepwise reveal.
== Layout E compares two panels with stepwise reveals
#visual_e(
  a-title: [Panel A · Baseline],
  a-fig: image("figures/panel_a.svg", width: 100%, height: 100%, fit: "contain"),
  a-notes: (
    ("Key trend:", "Concise observation for the left panel."),
    ("Implication:", "What this behavior means in practice."),
  ),
  b-title: [Panel B · Comparison],
  b-fig: image("figures/panel_b.svg", width: 100%, height: 100%, fit: "contain"),
  b-notes: (
    ("Key trend:", "Concise observation for the right panel."),
    ("Implication:", "Direct contrast against Panel A."),
  ),
  panel-height: 336pt,
  fig-height: 152pt,
)
#pause
#v(10pt)
#align(center, text(size: sizes.caption * 0.95, fill: pal.terracotta, weight: "bold")[
  Stepwise reveal: `#pause` works unchanged — click once to reveal this takeaway.
])

// 11 Section Break 02
= Concepts & Formulas
Generic conceptual workflow blocks, unified math typography, and semantic theory callouts.

// 12 Generic Conceptual Flow (pure placeholder diagram slots — zero domain graphics)
== Conceptual workflow layout with placeholder graphic slots
#concept_flow(
  (
    (
      title: [1 · Stage A],
      visual: visual_slot("Diagram / Graphic", height: 74pt),
      body: [Initial state, input, or problem setup.],
      kind: "cerulean",
    ),
    (
      title: [2 · Stage B],
      visual: visual_slot("Diagram / Graphic", height: 74pt),
      body: [Core mechanism, method, or transformation.],
      kind: "navy",
    ),
    (
      title: [3 · Stage C],
      visual: visual_slot("Diagram / Graphic", height: 74pt),
      body: [Target output, property, or evaluation.],
      kind: "terracotta",
    ),
  ),
  stage-height: 196pt,
)
#v(18pt)
#grid(
  columns: (1fr, 1fr),
  column-gutter: 22pt,
  intuition_box(title: [Core Intuition], height: 148pt)[
    Use a warm gold highlight block to summarize the conceptual intuition behind the workflow above in one or two concise sentences.
  ],
  theory_box([Key Takeaway], [
    Use a cool cerulean block to highlight the primary consequence or design insight corresponding to the stages above.
  ], kind: "cerulean", height: 148pt),
)

// 13 Unified Formula & Theory Layout (clean "Formula" placeholder + semantic blocks)
== Formula typography and structured theory highlight blocks
#block(
  width: 100%,
  fill: pal.paper_bg,
  stroke: 0.85pt + pal.hairline,
  inset: (x: 24pt, y: 24pt),
  align(center + horizon, stack(
    dir: ttb,
    spacing: 10pt,
    text(size: sizes.xlarge * 1.05, fill: pal.navy)[$ "Formula" $],
    text(size: sizes.chrome * 0.90, fill: pal.faint)[
      Math font configured globally in `setup-hkust` (`New Computer Modern Math` + CJK fallback)
    ],
  )),
)
#v(18pt)
#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 18pt,
  definition_box(number: "1", title: [Title], height: 226pt)[
    Introduce a core definition, notation, or setting concisely here.
    #v(10pt)
    #align(center, text(size: sizes.normal * 0.95, fill: pal.cerulean)[$ "Formula" $])
  ],
  theorem_box(number: "1", title: [Title], height: 226pt)[
    State a main theorem, relation, or theoretical guarantee here.
    #v(10pt)
    #align(center, text(size: sizes.normal * 0.95, fill: pal.navy)[$ "Formula" $])
  ],
  intuition_box(title: [Intuition / Scope], height: 226pt)[
    Translate the formal statement into plain language — explain why it matters and where it applies.
  ],
)

// 14 Section Break 03
= Structure & Closing
Structured summaries, timelines, academic three-line tables, and sci-brain gadgets.

// 15 Three Columns
== Three columns highlight parallel points or contributions
#three_highlights((
  ("Point 01", "Concise summary statement for the first parallel pillar.", (
    ("Detail A:", "Supporting metric or note."),
    ("Detail B:", "Additional brief detail."),
  )),
  ("Point 02", "Concise summary statement for the second parallel pillar.", (
    ("Detail A:", "Supporting metric or note."),
    ("Detail B:", "Additional brief detail."),
  )),
  ("Point 03", "Concise summary statement for the third parallel pillar.", (
    ("Detail A:", "Supporting metric or note."),
    ("Detail B:", "Additional brief detail."),
  )),
))

// 16 Four-Part Grid
== A 2×2 grid frames four parallel findings or questions
#quad_grid((
  ("Category 01", "Concise description of the first quadrant, scope, or finding."),
  ("Category 02", "Concise description of the second quadrant, limitation, or contrast."),
  ("Category 03", "Concise description of the third quadrant or transfer property."),
  ("Category 04", "Concise description of the fourth quadrant or future direction."),
))

// 17 Process & Timeline
== A four-step workflow moves from inputs to validated outputs
#process_steps(
  (
    ("Step 01", "Short description of the initial stage or input preparation."),
    ("Step 02", "Short description of the core modeling or experimental step."),
    ("Step 03", "Short description of validation, testing, or analysis."),
    ("Step 04", "Short description of final output, synthesis, or deployment."),
  ),
  note: [Optional summary bar linking all four stages or noting key handoff criteria.],
)

// 18 Compact Data Table
== Compact tables highlight exact reference numbers
#v(6pt)
#data_table(
  ("Method", "Metric A ↓", "Metric B", "Metric C", "Note"),
  ("Baseline", "0.42", "8.4", "12", "Reference"),
  ("Variant A", "0.36", "41.0", "60", "Comparison"),
  ("Proposed", "0.26", "8.6", "12", "Highlighted row"),
  ("Ablation", "0.33", "8.5", "12", "Ablated"),
  highlight: (2,),
)
#v(18pt)
#bottom_bar(text(size: sizes.caption * 0.90, style: "italic", fill: pal.text_soft)[
  Footnote: Prefer plots (Layouts A–E) whenever visualizing trends; reserve tables for exact reference numbers.
], accent: pal.hairline, fill: pal.matte, height: 52pt)

// 19 Native sci-brain layouts and callouts inherit the HKUST editorial style.
== sci-brain layouts and gadgets inherit the HKUST style
#spread(
  [
    #callout([Definition], [
      A slide theme is a *palette* plus a *type scale* plus *Touying page chrome*.
      Every sci-brain gadget reads tokens from `deck.palette`.
    ], kind: "info")
    #v(16pt)
    #rail_pull[One palette drives figures, cards, formulas, and headers together.]
    #v(18pt)
    #stacked_bar(
      [Slide real estate allocation],
      (label: [Visuals], pct: 58, color: pal.navy),
      (label: [Key points], pct: 28, color: pal.cerulean),
      (label: [Takeaway], pct: 14, color: pal.terracotta),
      height: 22pt,
    )
  ],
  [
    #callout([Strict ≤ 4-color discipline], [
      Change a token in `palette-overrides:` and every callout, rule, and card updates cleanly on rebuild.
    ], kind: "primary")
    #v(16pt)
    #callout([Drop-in compatibility], [
      `spread`, `twocol`, `stat_row`, `data_table`, `concept_flow`, and `#pause` all work seamlessly with `/hkust-slides`.
    ], kind: "intuition")
    #v(18pt)
    #stat_row(
      (value: [≤ 4], label: [Colors / slide]),
      (value: [1:1], label: [PPTX geometry]),
    )
  ],
  ratio: (1.25fr, 1fr),
)

// 20 Summary & Closing
#(deck.closing-slide)(
  takeaways: (
    ("First key takeaway", [One crisp sentence stating the primary conclusion the audience should remember.]),
    ("Second key takeaway", [One crisp sentence summarizing the methodological or theoretical insight.]),
    ("Third key takeaway", [One crisp sentence noting broader impact, limitations, or open directions.]),
  ),
  contact: [
    Author Name \
    Department / Institution \
    email\@institution.edu \
    \
    *Acknowledgments* \
    Collaborators · Funding
  ],
)

// 21 Focus closing statement
#(deck.focus-slide)(kicker: [CLOSING STATEMENT])[
  One memorable closing message or core research question goes here.
]
