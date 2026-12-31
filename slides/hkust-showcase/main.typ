#import "@preview/sci-brain-slides:0.2.0": *
#import "../../hkust-typst/lib.typ": setup-hkust

// HKUST-inspired academic slide template (Editorial Academic Triad, minimal footer by default).
// Adjust font, mono-font, text-size, footer-style, or palette tokens here
// (or via `--input font=...` and `--input text-size=...` on the command line).
#let deck = setup-hkust(
  font: sys.inputs.at("font", default: "Helvetica Neue"),
  mono-font: sys.inputs.at("mono-font", default: "Menlo"),
  cjk-font: sys.inputs.at("cjk-font", default: none),
  lang: sys.inputs.at("lang", default: "en"),
  text-size: float(sys.inputs.at("text-size", default: "20")) * 1pt,
  // Minimal footer is default; pass `footer-style: "classic", footer-left: [...]` to restore classic chrome.
)

#let sizes = deck.sizes
#let pal = deck.palette
#let (spread, twocol, hero, cards) = deck.layouts
#let (
  outline_cards, visual_a, visual_b, visual_c, visual_d, visual_e,
  three_highlights, quad_grid, process_steps, bottom_bar, visual_slot,
  figure_frame, concept_flow,
) = deck.layouts
#let (
  figbox, callout, data_table, hl, rail_pull, stat_row, stacked_bar,
  theory_box, definition_box, theorem_box, intuition_box, takeaway_box,
) = deck.gadgets
#let cite-footer = deck.cite-footer

#show: deck.theme.with(config-info(
  title: [Presentation Title],
  subtitle: [Optional subtitle introducing the core theme or research contribution],
  author: [Author Name],
  institution: [Department / Institution],
  date: [Location  ·  Month Year],
))

// 01 Dark Cover — deep navy + vertical gold bar + optional AMAT reversed logo (or `logo: none`).
#(deck.title-slide)(
  variant: "dark",
  logo: deck.amat-logo,
  kicker: [INSTITUTION  ·  CONFERENCE / SEMINAR],
)

// 02 Light Cover — warm alabaster + two-tone navy/gold vertical bar + optional dark AMAT logo.
#(deck.title-slide)(
  variant: "light",
  logo: deck.amat-logo-dark,
  kicker: [INSTITUTION  ·  CONFERENCE / SEMINAR],
)

// 03 Contents
#(deck.slide)(title: [Contents], kicker: [OVERVIEW])[
  #outline_cards(items: (
    ("Background & Motivation", "Context, central question, and objectives"),
    ("Approach & Framework", "Methodology, design, or theoretical foundation"),
    ("Key Results", "Main findings, comparisons, and analysis"),
    ("Discussion & Conclusion", "Implications, limitations, and future outlook"),
  ))
]

// 04 Section Break
= Visual Layouts
Concise one-line transition framing the topic of this section.

// 05 Visual Layout A — Text & Figure Split (pure placeholder slot, matching PPTX 1:1)
== Text & Figure Split (Standard Narrative Slide)
#cite-footer[Ref: Author et al., Journal, Year, Vol, Pages.]
#visual_a(
  bullets: (
    ("Key point 1:", "Concise observation explaining the visual on the right."),
    ("Key point 2:", "Supporting evidence, mechanism, or quantitative metric."),
    ("Key point 3:", "Broader context or comparison with prior work."),
  ),
  takeaway: [One clear sentence summarizing what the audience should remember.],
  fig: visual_slot("Figure / Chart / Image\n(Replace with image(...) or CeTZ diagram)"),
)

// 06 Visual Layout B — Hero Data Plot + Two Side Callouts + Bottom Takeaway
== Hero Data Plot + Two Side Callouts + Bottom Takeaway
#cite-footer[Source: Dataset / Method citation (optional)]
#visual_b(
  fig: visual_slot("Hero Data Chart / Multi-Panel Plot\n(~2 : 1 ratio, 300 DPI SVG or PNG)"),
  observation: [Headline quantitative result shown in the plot.\ \ Cite exact range, error bar, or sample size.],
  insight: [Highlight the single most unexpected or decisive conclusion drawn from this figure.],
  bottom: [*Bottom-line impact:* One crisp sentence translating the chart above into clear broader significance.],
)

// 07 Visual Layout C — Visual Synthesis + Three-Part Breakdown
== Visual Synthesis (Venn / Mechanism / Map) + Three-Part Breakdown
#visual_c(
  fig: visual_slot("Synthesis Visual · Venn Diagram · Mechanism Schematic\n(~1.65 : 1 ratio, 300 DPI SVG or CeTZ)"),
  themes: (
    ("1. First Theme", "Concise 2–3 line interpretation of the first highlighted region or mechanism."),
    ("2. Second Theme", "Concise 2–3 line interpretation of the second group, gap, or interaction."),
    ("3. Third Theme", "Concise 2–3 line interpretation of the third practical or scientific dimension."),
  ),
)

// 08 Visual Layout D — Full-Width Figure, Panorama, or Equation
== Full-Width Figure, Panorama, or Equation
#visual_d(
  fig: visual_slot("Wide Visual Canvas · Spectrum · Architecture · Derivation\n(Replace with full-width figure or display derivation)"),
  summary: [*Summary caption:* One concise sentence stating the main conclusion from the figure above.],
)

// 09–10 Visual Layout E — Side-by-Side Comparison + `#pause` stepwise reveal
== Side-by-Side Visual Comparison (Figure A vs. Figure B)
#visual_e(
  a-title: [First Plot or Case],
  a-fig: visual_slot("Figure / Plot A (~2.3 : 1)"),
  a-notes: (
    ("Key trend:", "Primary quantitative observation from Panel A."),
    ("Implication:", "Direct takeaway or baseline comparison."),
  ),
  b-title: [Second Plot or Case],
  b-fig: visual_slot("Figure / Plot B (~2.3 : 1)"),
  b-notes: (
    ("Key trend:", "Direct visual contrast against Panel A."),
    ("Implication:", "What changes and why it matters."),
  ),
  panel-height: 336pt,
  fig-height: 152pt,
)
#pause
#v(10pt)
#align(center, text(size: sizes.caption * 0.95, fill: pal.terracotta, weight: "bold")[
  Stepwise reveal: `#pause` reveals this concluding line on the next click.
])

// 11 Section Break 02
= Theory & Structure
Conceptual mechanism slots, governing equation frame, structured summaries, and booktabs tables.

// 12 Conceptual Mechanism & Intuition (unified Navy stages + distinct Gold & Sage callouts)
== Conceptual Mechanism & Intuition
#concept_flow(
  (
    (
      title: [01 · Stage One],
      visual: visual_slot("Schematic / Visual Slot\n(CeTZ or figure)", height: 74pt),
      body: [Brief description of the opening state, input, or setting.],
    ),
    (
      title: [02 · Stage Two],
      visual: visual_slot("Schematic / Visual Slot\n(CeTZ or figure)", height: 74pt),
      body: [Brief description of the core mechanism or transformation.],
    ),
    (
      title: [03 · Stage Three],
      visual: visual_slot("Schematic / Visual Slot\n(CeTZ or figure)", height: 74pt),
      body: [Brief description of the resulting property or outcome.],
    ),
  ),
  stage-height: 196pt,
)
#v(18pt)
#grid(
  columns: (1fr, 1fr),
  column-gutter: 22pt,
  intuition_box(title: [Physical / Conceptual Intuition], height: 148pt)[
    One concise sentence capturing the underlying physical or conceptual picture behind the diagram above.
  ],
  theory_box([Key Consequence], [
    One concise sentence summarizing the quantitative or structural consequence that follows from the mechanism.
  ], kind: "sage", height: 148pt),
)

// 13 Governing Equation & Formal Theory
== Governing Equation & Formal Theory
#figure_frame(
  visual_slot("Governing Equation  ·  Key Expression  ·  Derivation\n(Math font: New Computer Modern Math — replace with $ ... $)"),
  height: 126pt,
  inset: 14pt,
)
#v(16pt)
#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 18pt,
  definition_box(number: "01", title: [Core Definition], height: 212pt)[
    Concise statement introducing the primary object, symbol convention, or problem setting.
  ],
  theorem_box(number: "01", title: [Main Result], height: 212pt)[
    Concise statement of the key theoretical claim, identity, scaling law, or validity bound.
  ],
  intuition_box(title: [Physical Meaning & Scope], height: 212pt)[
    One clear sentence explaining why the result holds intuitively and where its assumptions apply.
  ],
)

// 14 Three-Column Highlights
== Three-Column Highlights
#three_highlights((
  ("First Heading", "Short overview sentence introducing this theme, metric, or contribution.", (
    ("Detail A:", "Concise supporting fact or evidence."),
    ("Detail B:", "Key quantitative or practical takeaway."),
  )),
  ("Second Heading", "Short overview sentence introducing this theme, metric, or contribution.", (
    ("Detail A:", "Concise supporting fact or evidence."),
    ("Detail B:", "Key quantitative or practical takeaway."),
  )),
  ("Third Heading", "Short overview sentence introducing this theme, metric, or contribution.", (
    ("Detail A:", "Concise supporting fact or evidence."),
    ("Detail B:", "Key quantitative or practical takeaway."),
  )),
))

// 15 Four-Part Grid (2x2)
== Four-Part Grid
#quad_grid((
  ("First Topic", "Concise 2–3 line description of a key finding, sub-topic, challenge, or open question."),
  ("Second Topic", "Concise 2–3 line description keeping visual density balanced across all four quadrants."),
  ("Third Topic", "Concise 2–3 line description; any quadrant can also hold a compact figure panel."),
  ("Fourth Topic", "Concise 2–3 line description suitable for results, hypotheses, or discussion points."),
))

// 16 Process & Timeline
== Process & Timeline
#process_steps(
  (
    ("Stage One", "Brief description of the opening stage, input, or milestone."),
    ("Stage Two", "Brief description of the second stage or core step."),
    ("Stage Three", "Brief description of the third stage or evaluation."),
    ("Stage Four", "Brief description of the final stage or outcome."),
  ),
  note: [Optional summary note describing overall progression, dependencies, or timeline.],
)

// 17 Compact Data Table (Use Sparingly)
== Compact Data Table (Use Sparingly)
#v(6pt)
#data_table(
  ("Category", "Column A", "Column B", "Column C", "Notes"),
  ("Entry 1", "Value", "Value", "Value", "Brief annotation"),
  ("Entry 2", "Value", "Value", "Value", "Brief annotation"),
  ("Entry 3 (Highlight)", "Value", "Value", "Value", "Key result"),
  ("Entry 4", "Value", "Value", "Value", "Brief annotation"),
  highlight: (2,),
)
#v(18pt)
#bottom_bar(text(size: sizes.caption * 0.90, style: "italic", fill: pal.text_soft)[
  Footnote: Prefer plots (Layouts A–E) whenever visualizing trends; reserve tables for exact reference numbers.
], accent: pal.hairline, fill: pal.matte, height: 52pt)

// 18 Native sci-brain layouts and gadgets inherit the HKUST house style.
== sci-brain layouts and gadgets inherit the HKUST style
#spread(
  [
    #callout([Definition], [
      A slide theme is a *palette* plus a *type scale* plus *Touying page chrome*.
      Every sci-brain gadget reads tokens from `deck.palette`.
    ], kind: "info")
    #v(16pt)
    #rail_pull[One palette drives figures, cards, equations, and headers together.]
    #v(18pt)
    #stacked_bar(
      [Slide real estate allocation],
      (label: [Visuals], pct: 58, color: pal.navy),
      (label: [Key points], pct: 28, color: pal.sage),
      (label: [Takeaway], pct: 14, color: pal.terracotta),
      height: 22pt,
    )
  ],
  [
    #callout([Unified color discipline], [
      Equal-rank layouts stay unified in Navy & Gold; distinct semantic roles separate clearly via Sage, Plum, Cerulean, and Terracotta.
    ], kind: "primary")
    #v(16pt)
    #callout([Drop-in compatibility], [
      `spread`, `twocol`, `stat_row`, `data_table`, `theorem`, and `#pause` all work seamlessly with `/hkust-slides`.
    ], kind: "success")
    #v(18pt)
    #stat_row(
      (value: [≤ 4], label: [Colors / slide]),
      (value: [1:1], label: [PPTX geometry]),
    )
  ],
  ratio: (1.25fr, 1fr),
)

// 19 Summary & Takeaways
#(deck.closing-slide)(
  takeaways: (
    ("Key Takeaway One", [One concise sentence highlighting the primary result or message.]),
    ("Key Takeaway Two", [One concise sentence highlighting the core insight or contribution.]),
    ("Key Takeaway Three", [One concise sentence pointing to future impact or next steps.]),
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

// 19 Focus Statement
#(deck.focus-slide)(kicker: [CLOSING STATEMENT])[
  One concise closing statement or central question for discussion.
]
