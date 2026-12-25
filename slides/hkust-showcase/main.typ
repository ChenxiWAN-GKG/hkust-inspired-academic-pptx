#import "@preview/sci-brain-slides:0.2.0": *
#import "../../hkust-typst/lib.typ": setup-hkust

// HKUST house theme. Adjust font, mono font, text-size, or palette tokens here
// (or via `--input font=...` and `--input text-size=...` on the command line).
#let deck = setup-hkust(
  font: sys.inputs.at("font", default: "Helvetica Neue"),
  mono-font: sys.inputs.at("mono-font", default: "Menlo"),
  cjk-font: sys.inputs.at("cjk-font", default: none),
  lang: sys.inputs.at("lang", default: "en"),
  text-size: float(sys.inputs.at("text-size", default: "20")) * 1pt,
  footer-left: [HKUST-Inspired Academic Template · Typst + Touying],
  // Example brand override: palette-overrides: (navy: rgb("#002B5C")),
)

#let sizes = deck.sizes
#let pal = deck.palette
#let (spread, twocol, hero, cards) = deck.layouts
#let (
  outline_cards, visual_a, visual_b, visual_c, visual_d, visual_e,
  three_highlights, quad_grid, process_steps, bottom_bar,
) = deck.layouts
#let (figbox, callout, data_table, hl, rail_pull) = deck.gadgets
#let cite-footer = deck.cite-footer

#show: deck.theme.with(config-info(
  title: [HKUST-Inspired Academic Slides],
  subtitle: [A figure-first house style running on sci-brain-slides and Touying],
  author: [Author Name · Department of XXX],
  institution: [HKUST(GZ) · Thrust / School],
  date: [Seminar · December 2026],
))

// 01 Cover (PPTX slide 1) — navy, gold bar, right visual (pass `visual: none` for text-only).
#(deck.title-slide)(
  visual: image("figures/cover_art.svg", width: 100%),
  kicker: [HKUST(GZ)  ·  SEMINAR / CONFERENCE],
)

= Overview

// 02 Contents (PPTX slide 2) — `outline_cards(items: auto)` also works from `=` headings.
== Contents
#outline_cards(items: (
  ("Background & Motivation", "Context, central question, and objectives", pal.teal),
  ("Approach & Framework", "Methodology, design, and theoretical foundation", pal.indigo),
  ("Key Results", "Main findings, comparisons, and analysis", pal.coral),
  ("Discussion & Conclusion", "Implications, limitations, and future outlook", pal.sage),
))

// 03 Section Break (PPTX slide 3) — automatic on `= Section Title`.
= Visual Layouts

// 04 Visual Layout A (PPTX slide 4) — with per-slide footer citation.
== Layout A connects three observations to one takeaway
#cite-footer[Ref: Author et al., Nature 2025, 630, 123–129.]
#visual_a(
  bullets: (
    ("Key point 1:", "Each curve is averaged over 20 independent seeds."),
    ("Key point 2:", "Error drops steadily across the full horizon."),
    ("Key point 3:", "Gains hold without extra compute budget."),
  ),
  takeaway: [The proposed estimator halves long-horizon error without retraining.],
  fig: image("figures/hero_result.svg", width: 100%, height: 282pt, fit: "contain"),
  fig-height: 312pt,
)

// 05 Visual Layout B (PPTX slide 5).
== Layout B pairs a hero plot with two side callouts
#cite-footer[Source: Benchmark suite v3 (n = 1,280).]
#visual_b(
  fig: image("figures/hero_result.svg", width: 100%, height: 222pt, fit: "contain"),
  observation: [Error falls by *38%* at horizon 10 across all 20 seeds.],
  insight: [Improvement grows with horizon length rather than saturating.],
  bottom: [*Bottom-line impact:* Better long-range stability at zero inference overhead.],
)

// 06 Visual Layout C (PPTX slide 6).
== Layout C interprets a synthesis diagram through three themes
#visual_c(
  fig: image("figures/mechanism.svg", width: 100%, height: 290pt, fit: "contain"),
  fig-height: 326pt,
  card-height: 96pt,
  themes: (
    ("1. Data regime", "Coverage of rare regimes sets the floor on achievable error."),
    ("2. Model assumptions", "Inductive bias controls how far the model extrapolates."),
    ("3. Compute budget", "The central overlap is reachable under fixed latency."),
  ),
)

// 07 Visual Layout D (PPTX slide 7).
== Layout D gives one wide schematic the full slide width
#visual_d(
  fig: image("figures/wide_pipeline.svg", width: 100%, height: 242pt, fit: "contain"),
  fig-height: 274pt,
  summary: [*Summary caption:* Four deterministic stages separate representation from calibration.],
)

// 08 Visual Layout E (PPTX slide 8) — demonstrates `#pause` stepwise reveal.
== Layout E compares two panels with stepwise reveals
#visual_e(
  a-title: [Uncorrected rollouts],
  a-fig: image("figures/panel_a.svg", width: 100%, height: 116pt, fit: "contain"),
  a-notes: (("Key trend:", "Broad spread across trajectories."), ("Implication:", "High rollout variance.")),
  b-title: [Corrected rollouts],
  b-fig: image("figures/panel_b.svg", width: 100%, height: 116pt, fit: "contain"),
  b-notes: (
    ("Key trend:", "Tight concentration around the mean."),
    ("Implication:", "Variance drops fourfold after correction."),
  ),
)
#pause
#v(6pt)
#align(center, text(size: sizes.caption, fill: pal.coral, weight: "bold")[
  Stepwise reveal: `#pause` works unchanged — click once to show this takeaway.
])

= Structure & Closing

// 09 Three Columns (PPTX slide 9).
== Three contributions follow one common principle
#three_highlights((
  ("Calibration", "Uncertainty estimates stay sharp under domain shift.", (
    ("Detail A:", "Calibrated to 3% error."),
    ("Detail B:", "No held-out labels."),
  )),
  ("Robustness", "Performance degrades gracefully on corrupted inputs.", (
    ("Detail A:", "2× noise tolerance."),
    ("Detail B:", "Same model weights."),
  )),
  ("Efficiency", "Runtime cost matches a single forward pass.", (
    ("Detail A:", "1.02× wall-clock time."),
    ("Detail B:", "Single GPU inference."),
  )),
))

// 10 Four-Part Grid (PPTX slide 10).
== A 2×2 grid frames four parallel findings or questions
#quad_grid((
  ("Where it works", "Stationary regimes with moderate observation noise and dense supervision."),
  ("Where it fails", "Abrupt regime shifts violate the smoothing prior in the latent filter."),
  ("What transfers", "The encoder transfers across sensors with only linear probe tuning."),
  ("What is next", "Extend guarantees to online adaptation with delayed feedback."),
))

// 11 Process & Timeline (PPTX slide 11).
== A four-step workflow moves from inputs to validated outputs
#process_steps(
  (
    ("Collect", "Curate multi-site observations and run quality checks."),
    ("Model", "Fit the encoder and latent filter jointly on training folds."),
    ("Evaluate", "Stress-test on held-out sites and shifted regimes."),
    ("Deploy", "Freeze weights and monitor calibration drift weekly."),
  ),
  note: [Each stage gates the next; checkpoints and seeds are versioned together.],
)

// 12 Compact Data Table (PPTX slide 12) — sci-brain `data_table` uses HKUST tokens.
== Compact tables highlight exact reference numbers
#data_table(
  ("Method", "RMSE ↓", "Runtime", "Params", "Note"),
  ("Baseline", "0.42", "8.4 ms", "12 M", "Reference"),
  ("Ensemble", "0.36", "41.0 ms", "60 M", "5× compute"),
  ("Proposed", "0.26", "8.6 ms", "12 M", "Best"),
  ("Ablated", "0.33", "8.5 ms", "12 M", "No filter"),
  highlight: (2,),
)
#v(12pt)
#bottom_bar(text(size: sizes.caption, style: "italic", fill: pal.text_soft)[
  Footnote: Prefer plots over tables for trends; highlight one target row for exact numbers.
], accent: pal.hairline, fill: pal.matte, height: 46pt)

// Native sci-brain layouts and callouts inherit the HKUST palette.
== sci-brain gadgets inherit the HKUST palette
#spread(
  [
    #callout([Definition], [
      A slide theme is a *palette* plus a *type scale* plus *Touying page chrome*.
      Every sci-brain gadget reads colors from `deck.palette`.
    ], kind: "info")
    #v(10pt)
    #rail_pull[One palette drives figures, cards, and headers together.]
  ],
  [
    #callout([Why it stays flexible], [
      Change a token in `palette-overrides:` and every callout, rule, and card updates on rebuild.
    ], kind: "primary")
    #v(10pt)
    #align(center, hl[HKUST navy #pal.navy.to-hex()])
  ],
  ratio: (1.25fr, 1fr),
)

// 13 Summary & Closing (PPTX slide 13).
#(deck.closing-slide)(
  takeaways: (
    ("Exact house style", "Navy/gold chrome, warm paper, teal-coral-sage accents, and footer citations."),
    ("Full sci-brain toolkit", "All layouts, callouts, tables, and `#pause` reveals work out of the box."),
    ("Simple to customize", "Colors, fonts, text size, margins, and layout ratios are parameters."),
  ),
  contact: [
    Author Name \
    Department / HKUST(GZ) \
    email\@hkust-gz.edu.cn \
    \
    *Acknowledgments* \
    Collaborators · Funding
  ],
)

// Bonus closing: navy focus slide (or use sci-brain's own `focus-slide`).
#(deck.focus-slide)[
  Figure-first slides, built in plain text — with sci-brain's layouts and your university's visual identity.
]
