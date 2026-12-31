#import "@preview/sci-brain-slides:0.2.0": *
#import "@preview/cetz:0.5.2": canvas, draw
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
  three_highlights, quad_grid, process_steps, bottom_bar,
  equation_anatomy, concept_flow,
) = deck.layouts
#let (
  figbox, callout, data_table, hl, rail_pull, stat_row, stacked_bar,
  eq_term, theory_box, definition_box, theorem_box, intuition_box, takeaway_box,
) = deck.gadgets
#let cite-footer = deck.cite-footer

#show: deck.theme.with(config-info(
  title: [HKUST-Inspired\ Academic Slides],
  author: [Author Name],
  institution: [Advanced Materials Thrust  ·  Function Hub  ·  HKUST(GZ)],
  date: [Invited Seminar  ·  December 2026],
))

// 01 Dark Cover (default) — deep navy + luminous gold vertical bar + optional AMAT reversed logo.
#(deck.title-slide)(
  variant: "dark",
  logo: deck.amat-logo,
  kicker: [INVITED SEMINAR],
)

// 02 Light Cover (optional twin) — warm alabaster paper + two-tone navy/gold bar + dark AMAT logo.
#(deck.title-slide)(
  variant: "light",
  logo: deck.amat-logo-dark,
  kicker: [LIGHT COVER VARIANT  ·  OPTIONAL],
  subtitle: [Warm alabaster canvas paired with the iconic two-tone navy & gold bar],
)

// 03 Contents — restrained tonal cool progression + warm gold capstone (<= 4 colors).
#(deck.slide)(title: [Contents], kicker: [OVERVIEW])[
  #outline_cards(items: (
    ("Visual & Data Layouts", "Figure-first compositions pairing clean vector plots with takeaways"),
    ("Theory & Conceptual Diagrams", "CeTZ mechanisms, equation anatomy, and semantic theorem blocks"),
    ("Structure & Reference Tables", "Three-column highlights, 2×2 grids, timelines, and booktabs tables"),
    ("Summary & Closing", "Takeaway cards, dark closing panel, and focus statement slides"),
  ))
]

// 04 Section Break 01
= Visual Layouts
Five figure-first layouts pairing clean 300-DPI vector plots with structured takeaways.

// 05 Visual Layout A — with minimal bottom-left citation footer.
== Layout A connects three observations to one takeaway
#cite-footer[Ref: Author et al., Nature 2025, 630, 123–129.]
#visual_a(
  bullets: (
    ("Key point 1:", "Each curve is averaged over 20 independent seeds."),
    ("Key point 2:", "Error drops steadily across the full forecast horizon."),
    ("Key point 3:", "Gains hold with zero additional compute budget."),
  ),
  takeaway: [The proposed estimator halves long-horizon error without retraining.],
  fig: image("figures/hero_result.svg", width: 100%, height: 100%, fit: "contain"),
)

// 06 Visual Layout B.
== Layout B pairs a hero plot with two side callouts
#cite-footer[Source: Benchmark suite v3 (n = 1,280).]
#visual_b(
  fig: image("figures/hero_result.svg", width: 100%, height: 100%, fit: "contain"),
  observation: [Error falls by *38%* at horizon 10 across all 20 seeds.\ \ Median IQR stays within ±0.03 across every test fold.],
  insight: [Improvement grows steadily with horizon length rather than saturating early.],
  bottom: [*Bottom-line impact:* Better long-range stability at zero inference overhead.],
)

// 07 Visual Layout C.
== Layout C interprets a synthesis diagram through three themes
#visual_c(
  fig: image("figures/mechanism.svg", width: 100%, height: 100%, fit: "contain"),
  themes: (
    ("1. Data regime", "Coverage of rare regimes sets the floor on achievable error."),
    ("2. Model assumptions", "Inductive bias controls how far the model extrapolates."),
    ("3. Compute budget", "The central overlap is reachable under fixed latency."),
  ),
)

// 08 Visual Layout D.
== Layout D gives one wide schematic the full slide width
#visual_d(
  fig: image("figures/wide_pipeline.svg", width: 100%, height: 100%, fit: "contain"),
  summary: [*Summary caption:* Four deterministic stages separate representation from calibration.],
)

// 09–10 Visual Layout E — demonstrates `#pause` stepwise reveal.
== Layout E compares two panels with stepwise reveals
#visual_e(
  a-title: [Uncorrected rollouts],
  a-fig: image("figures/panel_a.svg", width: 100%, height: 100%, fit: "contain"),
  a-notes: (
    ("Key trend:", "Broad spread across individual rollout trajectories."),
    ("Implication:", "High forecast variance compounds over time."),
  ),
  b-title: [Corrected rollouts],
  b-fig: image("figures/panel_b.svg", width: 100%, height: 100%, fit: "contain"),
  b-notes: (
    ("Key trend:", "Tight concentration around the true mean curve."),
    ("Implication:", "Rollout variance drops fourfold after correction."),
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
= Theory & Conceptual Diagrams
Vector CeTZ schematics, color-coded equation anatomy, and semantic theorem blocks.

// 12 CeTZ Conceptual Diagram + Physical Intuition
== Low-rank spectral projection decouples stiff modes from bulk noise
#align(center, canvas(length: 1.03cm, {
  import draw: *

  // Stage 1: Anisotropic Ellipses (Cerulean)
  rect((0, 0), (8.5, 5.2), radius: 0.16, fill: pal.cerulean_pale, stroke: 0.95pt + pal.cerulean)
  content((4.25, 4.65), text(size: 13pt, weight: "bold", fill: pal.cerulean)[1 · Anisotropic Space $x in RR^d$])
  group({
    translate((4.25, 2.45))
    rotate(22deg)
    circle((0, 0), radius: (2.6, 0.72), stroke: 0.95pt + pal.cerulean.lighten(25%), fill: none)
    circle((0, 0), radius: (1.75, 0.46), stroke: 1.05pt + pal.cerulean, fill: none)
    circle((0, 0), radius: (0.85, 0.22), stroke: 1.15pt + pal.navy, fill: pal.navy_pale)
    line((-2.9, 0), (2.9, 0), stroke: (paint: pal.terracotta, thickness: 1.1pt, dash: "dashed"))
  })
  content((4.25, 0.62), text(size: 11.2pt, fill: pal.muted)[Stiff modes trap naive steps ($kappa ~ d^2$)])

  // Arrow 1 -> 2
  line((8.8, 2.6), (10.35, 2.6), stroke: 1.8pt + pal.navy, mark: (end: "stealth", fill: pal.navy))

  // Stage 2: Spectral Operator Box (Navy)
  rect((10.65, 0), (19.15, 5.2), radius: 0.16, fill: pal.navy_pale, stroke: 1.05pt + pal.navy)
  content((14.9, 4.65), text(size: 13pt, weight: "bold", fill: pal.navy)[2 · Spectral Operator $P_r^(-1)$])
  content((14.9, 3.20), text(size: 14.5pt, fill: pal.ink)[$ P_r = U_r Lambda_r U_r^top + lambda_(r+1) I_perp $])
  let heights = (1.40, 1.02, 0.66, 0.30, 0.23, 0.19, 0.17)
  for (i, bh) in heights.enumerate() {
    let bx = 12.15 + i * 0.82
    let col = if i < 3 { pal.navy } else { pal.faint.lighten(30%) }
    rect((bx, 1.02), (bx + 0.50, 1.02 + bh), fill: col, stroke: none)
  }
  content((14.9, 0.62), text(size: 11.2pt, fill: pal.muted)[Top-$r$ modes exact · bulk regularized])

  // Arrow 2 -> 3
  line((19.45, 2.6), (21.0, 2.6), stroke: 1.8pt + pal.navy, mark: (end: "stealth", fill: pal.navy))

  // Stage 3: Isotropic Reduced Manifold (Terracotta)
  rect((21.3, 0), (29.8, 5.2), radius: 0.16, fill: pal.terracotta_pale, stroke: 0.95pt + pal.terracotta)
  content((25.55, 4.65), text(size: 13pt, weight: "bold", fill: pal.terracotta)[3 · Reduced Manifold $tilde(x) = P_r^(-1\/2) x$])
  group({
    translate((25.55, 2.50))
    circle((0, 0), radius: 1.42, stroke: 0.95pt + pal.terracotta.lighten(25%), fill: none)
    circle((0, 0), radius: 0.94, stroke: 1.05pt + pal.terracotta, fill: none)
    circle((0, 0), radius: 0.45, stroke: 1.15pt + pal.terracotta, fill: pal.white)
    line((-1.15, -0.62), (0.0, 0.0), stroke: 1.6pt + pal.navy, mark: (end: "stealth", fill: pal.navy))
  })
  content((25.55, 0.62), text(size: 11.2pt, fill: pal.muted)[Isotropic geometry ($kappa = cal(O)(1)$)])
}))
#v(18pt)
#grid(
  columns: (1fr, 1fr),
  column-gutter: 22pt,
  intuition_box(title: [Geometric Intuition], height: 142pt)[
    Standard samplers are bottlenecked by the stiffest curvature direction. Rescaling the top-$r$ eigenspaces makes level sets nearly spherical so steps traverse the slow manifold directly.
  ],
  theory_box([Why Rank-$r$ Suffices], [
    Empirical Hessian spectra decay rapidly ($lambda_k ~ k^(-2)$); retaining only $r approx 16$ modes eliminates $> 90%$ of estimator variance at $cal(O)(d r)$ cost per step.
  ], kind: "cerulean", height: 142pt),
)

// 13 Equation Anatomy
== Decomposing the preconditioned variance bound term by term
#v(6pt)
#equation_anatomy(
  $ op("Var")[hat(theta)_N] <= #eq_term(kind: "cerulean")[$kappa(P_r^(-1) H)$] dot #eq_term(kind: "gold", pad-y: 0.50em, baseline: 34%)[$frac(sigma_0^2, N)$] + #eq_term(kind: "terracotta")[$cal(O)(N^(-3\/2))$] $,
  (
    (
      "Effective Condition Number",
      [Measures residual anisotropy after preconditioning. Collapses from $cal(O)(d^2)$ to $cal(O)(1)$ once $P_r$ captures the leading $r$ modes.],
      "cerulean",
    ),
    (
      "Baseline Monte Carlo Rate",
      [Intrinsic observation noise $sigma_0^2$ divided by budget $N$. Sets the irreducible parametric convergence floor of any unbiased estimator.],
      "gold",
    ),
    (
      "Higher-Order Curvature Bias",
      [Subleading finite-sample remainder from nonlinear manifold curvature; vanishes rapidly once $N > 10^3$.],
      "terracotta",
    ),
  ),
  card-height: 186pt,
)

// 14 Formal Theory Blocks (Definition + Theorem + Practical Intuition)
== Spectral contraction holds under mild Lipschitz and gap conditions
#grid(
  columns: (1fr, 1fr),
  column-gutter: 22pt,
  definition_box(number: "1", title: [Rank-$r$ Preconditioner], height: 204pt)[
    Given the empirical Hessian $H$ at a pilot state, define
    $ P_r = U_r Lambda_r U_r^top + lambda_(r+1)(I - U_r U_r^top) $
    where $(U_r, Lambda_r)$ are the top-$r$ eigenpairs of $H$.
  ],
  theorem_box(number: "1", title: [Variance Contraction], height: 204pt)[
    If $nabla f$ is $L$-Lipschitz and $lambda_(r+1) \/ lambda_min <= c_0$, then
    $ op("Var")[hat(theta)_N] <= frac(c_0 sigma_0^2, N) + cal(O)(N^(-3\/2)) $
    independently of the ambient dimension $d$.
  ],
)
#v(14pt)
#intuition_box(title: [Takeaway & Practical Scope], height: 136pt)[
  You never invert a $d times d$ matrix explicitly: by the Woodbury identity, applying $P_r^(-1)$ costs only $cal(O)(d r)$ per iteration — making dimension-free variance contraction practical in real scientific workloads.
]

// 15 Section Break 03
= Structure & Closing
Structured summaries, timelines, academic three-line tables, and sci-brain gadgets.

// 16 Three Columns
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

// 17 Four-Part Grid
== A 2×2 grid frames four parallel findings or questions
#quad_grid((
  ("Where it works", "Stationary regimes with moderate observation noise and dense supervision across training sites."),
  ("Where it fails", "Abrupt regime shifts violate the smoothing prior assumed inside the latent filter."),
  ("What transfers", "The representation encoder transfers across sensors with only linear probe tuning."),
  ("What is next", "Extend coverage guarantees to online adaptation with delayed feedback signals."),
))

// 18 Process & Timeline
== A four-step workflow moves from inputs to validated outputs
#process_steps(
  (
    ("Collect", "Curate multi-site observations and run automated quality checks."),
    ("Model", "Fit the encoder and latent filter jointly on training folds."),
    ("Evaluate", "Stress-test on held-out sites and shifted operating regimes."),
    ("Deploy", "Freeze weights and monitor calibration drift weekly."),
  ),
  note: [Each stage gates the next; checkpoints, configs, and random seeds are versioned together.],
)

// 19 Compact Data Table
== Compact tables highlight exact reference numbers
#v(6pt)
#data_table(
  ("Method", "RMSE ↓", "Runtime", "Params", "Note"),
  ("Baseline", "0.42", "8.4 ms", "12 M", "Reference"),
  ("Ensemble", "0.36", "41.0 ms", "60 M", "5× compute"),
  ("Proposed", "0.26", "8.6 ms", "12 M", "Best"),
  ("Ablated", "0.33", "8.5 ms", "12 M", "No filter"),
  highlight: (2,),
)
#v(18pt)
#bottom_bar(text(size: sizes.caption * 0.90, style: "italic", fill: pal.text_soft)[
  Footnote: Prefer plots (Layouts A–E) whenever visualizing trends; reserve tables for exact reference numbers.
], accent: pal.hairline, fill: pal.matte, height: 52pt)

// 20 Native sci-brain layouts and callouts inherit the HKUST editorial style.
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
      (label: [Key points], pct: 28, color: pal.cerulean),
      (label: [Takeaway], pct: 14, color: pal.terracotta),
      height: 22pt,
    )
  ],
  [
    #callout([Strict ≤ 4-color discipline], [
      Change a token in `palette-overrides:` and every callout, equation box, rule, and card updates cleanly on rebuild.
    ], kind: "primary")
    #v(16pt)
    #callout([Drop-in compatibility], [
      `spread`, `twocol`, `stat_row`, `data_table`, `equation_anatomy`, and `#pause` all work seamlessly with `/hkust-slides`.
    ], kind: "intuition")
    #v(18pt)
    #stat_row(
      (value: [≤ 4], label: [Colors / slide]),
      (value: [1:1], label: [PPTX geometry]),
    )
  ],
  ratio: (1.25fr, 1fr),
)

// 21 Summary & Closing
#(deck.closing-slide)(
  takeaways: (
    ("Strict editorial discipline", [Navy/cerulean structural backbone, warm gold & terracotta highlights, and clutter-free minimal footers.]),
    ("Theory & visual toolkit", [Dark/Light covers, CeTZ schematics, equation anatomy, semantic theorem blocks, and `#pause` reveals.]),
    ("Unified PPTX + Typst + Matplotlib", [One color vocabulary drives PowerPoint templates, Typst decks, and 300-DPI Python plots.]),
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

// 22 Focus closing statement
#(deck.focus-slide)(kicker: [TAKEAWAY])[
  Figure-first, theory-ready slides in plain text — combining sci-brain's workflow with restrained academic craft.
]
