// HKUST body layouts, theory/equation gadgets, and conceptual diagrams.
// Built as pure-Typst code-mode compositions bound to the active Editorial Triad palette,
// type scale, mono font, and language (`en` / `zh`).
// Canvas body area is 870pt x 388pt (matching PPTX 12.09in x 5.39in 1:1).

#let make-hkust-layouts(pal, sizes, mono-font, lang: "en") = {
  let is-zh = lang == "zh"
  let body-leading = if is-zh { 0.80em } else { 0.68em }
  let mono(size, fill, body, weight: "bold", style: "normal", tracking: 0pt) = {
    text(font: mono-font, size: size, fill: fill, weight: weight, style: style, tracking: tracking)[#body]
  }

  // Distinct semantic color pairs (never two similar blues side-by-side).
  let semantic-pair(kind) = {
    if kind == "cerulean" or kind == "teal" or kind == "info" {
      (pal.cerulean, pal.cerulean_pale)
    } else if kind == "sage" or kind == "success" or kind == "definition" {
      (pal.sage, pal.sage_pale)
    } else if kind == "plum" or kind == "indigo" or kind == "secondary" {
      (pal.plum, pal.plum_pale)
    } else if kind == "gold" or kind == "intuition" {
      (pal.gold, pal.gold_pale)
    } else if kind == "terracotta" or kind == "coral" or kind == "takeaway" or kind == "warning" {
      (pal.terracotta, pal.terracotta_pale)
    } else {
      (pal.navy, pal.navy_pale)
    }
  }

  // Zero-miter square-cornered card with optional flush top or left accent strip.
  // Avoids Typst's trapezoidal stroke miter when thick accent edges meet hairlines.
  let panel(
    body,
    fill: pal.paper_bg,
    line-color: pal.hairline,
    top-bar: none,
    left-bar: none,
    height: auto,
    inset: 16pt,
  ) = {
    if top-bar != none {
      let bar-h = top-bar.at(0)
      let bar-c = top-bar.at(1)
      block(
        width: 100%,
        height: height,
        fill: fill,
        stroke: (top: none, left: 0.85pt + line-color, right: 0.85pt + line-color, bottom: 0.85pt + line-color),
        inset: 0pt,
        clip: true,
        grid(
          columns: (1fr,),
          rows: if height == auto { (bar-h, auto) } else { (bar-h, 1fr) },
          grid.cell(fill: bar-c)[],
          block(width: 100%, height: if height == auto { auto } else { 100% }, inset: inset, body),
        ),
      )
    } else if left-bar != none {
      let bar-w = left-bar.at(0)
      let bar-c = left-bar.at(1)
      block(
        width: 100%,
        height: height,
        fill: fill,
        stroke: (left: none, top: 0.85pt + line-color, right: 0.85pt + line-color, bottom: 0.85pt + line-color),
        inset: 0pt,
        clip: true,
        grid(
          columns: (bar-w, 1fr),
          rows: if height == auto { (auto,) } else { (1fr,) },
          align: (top, top),
          grid.cell(fill: bar-c)[],
          block(width: 100%, height: if height == auto { auto } else { 100% }, inset: inset, body),
        ),
      )
    } else {
      block(
        width: 100%,
        height: height,
        fill: fill,
        stroke: 0.85pt + line-color,
        inset: inset,
        body,
      )
    }
  }

  // Figure placeholder (pass `image(...)` content for real figures).
  let visual-slot(label, height: 100%, dark: false, label-size: sizes.chrome * 0.95) = {
    block(
      width: 100%,
      height: height,
      fill: if dark { pal.cover_slot } else { pal.matte },
      stroke: if dark { (paint: pal.cover_slot_border, thickness: 0.9pt, dash: "dashed") } else { none },
      inset: 14pt,
      align(center + horizon, mono(
        label-size,
        if dark { pal.cover_slot_text } else { pal.faint },
        label,
        weight: "regular",
        style: if is-zh { "normal" } else { "italic" },
      )),
    )
  }

  // Figure frame whose outer height equals `height` exactly; caption row auto-sizes.
  let figure-frame(fig, caption: none, height: 384pt, inset: 14pt) = {
    block(
      width: 100%,
      height: height,
      fill: pal.paper_bg,
      stroke: 0.85pt + pal.hairline,
      inset: inset,
      if caption == none {
        align(center + horizon, fig)
      } else {
        grid(
          columns: (1fr,),
          rows: (1fr, auto),
          row-gutter: 8pt,
          align(center + horizon, fig),
          text(size: sizes.chrome * 0.92, fill: pal.text_soft)[#caption],
        )
      },
    )
  }

  // Bullet list matching PPTX: crisp square marker + bold ink lead + muted body.
  // Automatically avoids adding an extra ASCII space after full-width CJK punctuation (：、。).
  let hkust-bullets(items, size: sizes.caption * 0.96, accent: pal.cerulean, gap: 11pt) = {
    if type(items) == array {
      let n = items.len()
      let rows = items.enumerate().map(((i, it)) => {
        let body-content = if type(it) == array {
          let lead = it.at(0)
          let has-cjk-punct = type(lead) == str and (
            lead.ends-with("：") or lead.ends-with("。") or lead.ends-with("、") or lead.ends-with("，")
          )
          let sep = if has-cjk-punct { [] } else { [ ] }
          [#text(weight: "bold", fill: pal.ink)[#lead]#sep#text(fill: pal.text_soft)[#it.at(1)]]
        } else {
          text(fill: pal.text)[#it]
        }
        block(width: 100%, inset: (bottom: if i < n - 1 { gap } else { 0pt }))[
          #grid(
            columns: (auto, 1fr),
            column-gutter: 8pt,
            align: top,
            block(inset: (top: size * (if is-zh { 0.34 } else { 0.30 })),
              rect(width: size * 0.30, height: size * 0.30, fill: accent)),
            block(width: 100%, {
              set par(leading: body-leading)
              text(size: size, body-content)
            }),
          )
        ]
      })
      stack(dir: ttb, ..rows)
    } else {
      block({
        set par(leading: body-leading)
        text(size: size, fill: pal.text)[#items]
      })
    }
  }

  // Label + body callout card used across Layouts A, B, and C.
  let label-card(
    label,
    body,
    accent: pal.cerulean,
    pale: false,
    size: sizes.caption * 0.92,
    height: auto,
    left-bar: auto,
  ) = {
    let use-bar = if left-bar == auto { not pale } else { left-bar }
    let bg = if pale {
      if accent == pal.terracotta or accent == pal.coral { pal.terracotta_pale }
      else if accent == pal.gold { pal.gold_pale }
      else if accent == pal.sage { pal.sage_pale }
      else if accent == pal.indigo { pal.indigo_pale }
      else if accent == pal.navy { pal.navy_pale }
      else { pal.cerulean_pale }
    } else {
      pal.paper_bg
    }
    let inner = stack(
      dir: ttb,
      spacing: 9pt,
      mono(sizes.chrome * (if is-zh { 0.84 } else { 0.80 }), accent, label, tracking: 0.05em),
      {
        set par(leading: if is-zh { 0.82em } else { 0.72em })
        text(size: size, fill: if pale { pal.ink } else { pal.text_soft })[#body]
      },
    )
    if use-bar {
      panel(
        inner,
        fill: bg,
        line-color: if pale { accent } else { pal.hairline },
        left-bar: (5pt, accent),
        height: height,
        inset: (x: 16pt, y: 14pt),
      )
    } else {
      block(
        width: 100%,
        height: height,
        fill: bg,
        stroke: 0.9pt + (if pale { accent } else { pal.hairline }),
        inset: (x: 16pt, y: 13pt),
        inner,
      )
    }
  }

  let bottom-bar(body, accent: pal.cerulean, fill: pal.paper_bg, height: 58pt, size: sizes.caption * 0.95) = {
    block(
      width: 100%,
      height: height,
      fill: fill,
      stroke: 0.95pt + accent,
      inset: (x: 18pt, y: 8pt),
      align(left + horizon, {
        set par(leading: body-leading)
        text(size: size, fill: pal.ink)[#body]
      }),
    )
  }

  // Classic academic three-line booktabs table (matches PPTX slide 12
  // and keeps 100% API compatibility with sci-brain-slides `data_table`).
  let hkust-data-table(
    ..rows,
    highlight: (),
    highlight-col: none,
    columns: auto,
    align: auto,
    size: sizes.caption * 0.96,
  ) = {
    let all = rows.pos()
    assert(all.len() > 0 and all.first().len() > 0, message: "data_table requires a nonempty header row")
    let head = all.first()
    let body = all.slice(1)
    let ncols = head.len()
    assert(all.all(r => r.len() == ncols), message: "data_table rows must have the same number of cells")
    assert(
      highlight-col == none or (type(highlight-col) == int and highlight-col >= 0 and highlight-col < ncols),
      message: "data_table highlight-col must be a valid zero-based column index",
    )
    let col-spec = if columns != auto {
      columns
    } else if ncols == 1 {
      (1fr,)
    } else {
      (1.25fr,) + (1fr,) * (ncols - 1)
    }
    let align-spec = if align != auto {
      align
    } else if ncols == 1 {
      (left + horizon,)
    } else {
      (left + horizon,) + (center + horizon,) * (ncols - 2) + (left + horizon,)
    }
    let nrows = body.len()
    table(
      columns: col-spec,
      align: align-spec,
      inset: (x: 12pt, y: 12pt),
      stroke: (x, y) => (
        top: if y == 0 { 1.6pt + pal.navy } else { none },
        bottom: if y == 0 { 0.9pt + pal.ink }
          else if y == nrows { 1.5pt + pal.navy }
          else { 0.6pt + pal.hairline },
        left: none,
        right: none,
      ),
      fill: (x, y) => {
        if y == 0 { pal.paper }
        else if (y - 1) in highlight { pal.navy_pale }
        else if highlight-col != none and x == highlight-col { pal.cerulean_pale }
        else if calc.rem(y - 1, 2) == 0 { pal.paper_bg }
        else { pal.paper }
      },
      table.header(..head.map(h => mono(sizes.chrome * (if is-zh { 0.86 } else { 0.82 }), pal.navy, upper(h), tracking: 0.05em))),
      ..body.enumerate().map(((i, r)) => {
        let emph = i in highlight
        r.enumerate().map(((j, c)) => {
          let col-emph = highlight-col != none and j == highlight-col
          let is-strong = j == 0 or emph or col-emph
          text(
            size: size,
            weight: if is-strong { "bold" } else { "regular" },
            fill: if emph or col-emph { pal.navy } else if j == 0 { pal.ink } else { pal.muted },
            number-width: "tabular",
          )[#c]
        })
      }).flatten(),
    )
  }

  // HKUST-harmonized callout keeping 100% sci-brain `callout(...)` API compatibility.
  let hkust-callout(
    label,
    body,
    kind: "info",
    color: none,
    compact: false,
    size: sizes.caption * 1.02,
    height: auto,
  ) = {
    let kind-map = (
      info: (pal.cerulean, pal.cerulean_pale),
      primary: (pal.navy, pal.navy_pale),
      intuition: (pal.gold, pal.gold_pale),
      takeaway: (pal.terracotta, pal.terracotta_pale),
      secondary: (pal.plum, pal.plum_pale),
      success: (pal.sage, pal.sage_pale),
      warning: (pal.terracotta, pal.terracotta_pale),
      danger: (pal.terracotta.darken(15%), pal.terracotta_pale),
      accent: (pal.cerulean_deep, pal.cerulean_pale),
    )
    let pair = kind-map.at(kind, default: (pal.cerulean, pal.cerulean_pale))
    let c = if color != none { color } else { pair.at(0) }
    let bg = if color != none { pal.paper_bg } else { pair.at(1) }
    panel(
      stack(
        dir: ttb,
        spacing: if compact { 5pt } else { 7pt },
        mono(sizes.chrome * (if is-zh { 0.86 } else { 0.82 }), c, upper(label), tracking: 0.05em),
        {
          set par(leading: if compact { 0.62em } else { body-leading })
          text(size: size, fill: pal.ink)[#body]
        },
      ),
      fill: bg,
      line-color: pal.hairline,
      left-bar: (4.5pt, c),
      height: height,
      inset: if compact { (x: 14pt, y: 10pt) } else { (x: 16pt, y: 13pt) },
    )
  }

  // HKUST-harmonized rail_pull: avoids awkward faux-italic on Chinese text.
  let hkust-rail-pull(body) = block(
    width: 100%,
    inset: (left: 14pt, y: 6pt),
    stroke: (left: 3.5pt + pal.navy),
    {
      set par(leading: if is-zh { 0.72em } else { 0.58em })
      text(
        size: sizes.large * (if is-zh { 0.90 } else { 0.96 }),
        style: if is-zh { "normal" } else { "italic" },
        weight: if is-zh { "medium" } else { "regular" },
        fill: pal.ink,
      )[#body]
    },
  )

  // =========================================================================
  // High-Clarity Theory, Formula & Conceptual Diagram Components
  // =========================================================================

  // Inline semantic highlight chip for Equation Anatomy slides.
  // Usage inside display math: `$ Var[theta] <= #eq_term(kind: "cerulean")[$kappa(P^(-1) H)$] $`
  // For tall fractions, pass e.g. `pad-y: 0.50em, baseline: 34%` for optical alignment.
  let eq-term(body, kind: "cerulean", pad-x: 0.42em, pad-y: 0.42em, baseline: 22%) = {
    let (ac, tint) = semantic-pair(kind)
    box(
      fill: tint,
      stroke: 0.95pt + ac,
      radius: 4pt,
      inset: (x: pad-x, y: pad-y),
      baseline: baseline,
      text(fill: ac, weight: "bold", body),
    )
  }

  // Selective academic highlight block (soft 8% semantic tint + crisp left accent bar).
  // `kind`: "navy" (Theorem), "cerulean" (Definition/Operator), "gold" (Intuition), "terracotta" (Takeaway).
  let theory-box(
    title,
    body,
    kind: "navy",
    height: auto,
    compact: false,
    size: sizes.caption * 0.98,
  ) = {
    let (ac, tint) = semantic-pair(kind)
    panel(
      stack(
        dir: ttb,
        spacing: if compact { 6pt } else { 9pt },
        text(size: sizes.caption * (if is-zh { 1.0 } else { 0.98 }), weight: "bold", fill: ac)[#title],
        {
          set par(leading: if compact { 0.66em } else { body-leading })
          text(size: size, fill: pal.ink)[#body]
        },
      ),
      fill: tint,
      line-color: pal.hairline,
      left-bar: (4.5pt, ac),
      height: height,
      inset: if compact { (x: 15pt, y: 11pt) } else { (x: 18pt, y: 15pt) },
    )
  }

  let definition-box(body, number: "1", title: none, height: auto, compact: false) = {
    let prefix = if is-zh { [定义 #number] } else { [Definition #number] }
    let full-title = if title != none { [#prefix · #title] } else { prefix }
    theory-box(full-title, body, kind: "sage", height: height, compact: compact)
  }

  let theorem-box(body, label: auto, number: "1", title: none, height: auto, compact: false) = {
    let lbl = if label != auto { label } else if is-zh { [定理] } else { [Theorem] }
    let prefix = [#lbl #number]
    let full-title = if title != none { [#prefix · #title] } else { prefix }
    theory-box(full-title, body, kind: "navy", height: height, compact: compact)
  }

  let intuition-box(body, title: auto, height: auto, compact: false) = {
    let lbl = if title != auto { title } else if is-zh { [物理直觉] } else { [Physical Intuition] }
    theory-box(lbl, body, kind: "gold", height: height, compact: compact)
  }

  let takeaway-box(body, title: auto, height: auto, compact: false) = {
    let lbl = if title != auto { title } else if is-zh { [核心结论] } else { [Key Takeaway] }
    theory-box(lbl, body, kind: "terracotta", height: height, compact: compact)
  }

  // Equation Anatomy layout: centered color-tagged formula + aligned arrows + semantic term cards.
  // `terms`: array of `(title, body)` or `(title, body, kind)` tuples.
  let equation-anatomy(
    equation,
    terms,
    eq-size: sizes.large * 1.12,
    card-height: 196pt,
    size: sizes.caption * 0.93,
    note: none,
  ) = {
    let default-kinds = ("cerulean", "gold", "terracotta", "navy")
    let n = calc.max(terms.len(), 1)
    let resolved = terms.enumerate().map(((i, t)) => {
      let k = if t.len() >= 3 { t.at(2) } else { default-kinds.at(calc.rem(i, default-kinds.len())) }
      (t.at(0), t.at(1), k)
    })
    let eq-box = block(
      width: 100%,
      fill: pal.paper_bg,
      stroke: 0.85pt + pal.hairline,
      inset: (x: 20pt, y: 18pt),
      align(center + horizon, text(size: eq-size, fill: pal.ink, equation)),
    )
    let arrows = grid(
      columns: (1fr,) * n,
      column-gutter: 18pt,
      align: center + horizon,
      ..resolved.map(((_, _, k)) => {
        let (ac, _) = semantic-pair(k)
        text(size: sizes.large * 0.95, weight: "bold", fill: ac)[↓]
      }),
    )
    let cards = grid(
      columns: (1fr,) * n,
      column-gutter: 18pt,
      align: top,
      ..resolved.map(((title, body, k)) => {
        let (ac, tint) = semantic-pair(k)
        panel(
          stack(
            dir: ttb,
            spacing: 10pt,
            text(size: sizes.caption * 0.98, weight: "bold", fill: ac)[#title],
            {
              set par(leading: body-leading)
              text(size: size, fill: pal.ink)[#body]
            },
          ),
          fill: tint,
          line-color: pal.hairline,
          top-bar: (4.5pt, ac),
          height: card-height,
          inset: (x: 16pt, y: 15pt),
        )
      }),
    )
    stack(
      dir: ttb,
      spacing: 10pt,
      eq-box,
      arrows,
      cards,
      ..if note != none { (v(4pt), bottom-bar(note, accent: pal.navy, height: 48pt, size: size)) } else { () },
    )
  }

  // Clean multi-stage conceptual flow strip (unified Navy structural frames by default
  // so inserted user diagrams never clash; pass per-stage `kind:` when semantic coding is needed).
  let concept-flow(
    stages,
    stage-height: 196pt,
    size: sizes.caption * 0.90,
    arrow-width: 28pt,
  ) = {
    let cols = ()
    let cells = ()
    for (i, st) in stages.enumerate() {
      let k = st.at("kind", default: "navy")
      let (ac, tint) = semantic-pair(k)
      let bg = if "kind" in st { tint } else { pal.paper_bg }
      if i > 0 {
        cols.push(arrow-width)
        cells.push(align(center + horizon, text(size: sizes.large * 1.05, weight: "bold", fill: pal.navy)[→]))
      }
      cols.push(1fr)
      let vis = st.at("visual", default: none)
      let eq = st.at("math", default: none)
      cells.push(panel(
        align(left + top, stack(
          dir: ttb,
          spacing: 8pt,
          text(size: sizes.caption * 0.98, weight: "bold", fill: ac)[#st.title],
          ..if vis != none { (align(center, vis),) } else { () },
          ..if eq != none { (align(center, text(size: sizes.caption * 1.02, fill: pal.ink, eq)),) } else { () },
          line(length: 100%, stroke: 0.6pt + pal.hairline),
          {
            set par(leading: body-leading)
            text(size: size, fill: pal.text_soft)[#st.body]
          },
        )),
        fill: bg,
        line-color: pal.hairline,
        top-bar: (4pt, ac),
        height: stage-height,
        inset: (x: 15pt, y: 13pt),
      ))
    }
    grid(columns: cols, align: horizon, ..cells)
  }

  return (
    // Contents: unified Deep Navy left bar + Warm Gold numerals (clean architectural rhythm;
    // pass `accent-cycle: (...)` to override per-item colors).
    "outline_cards": (items: auto, accent-cycle: none, num-color: auto, size: sizes.normal * 0.88, row-height: auto) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.navy,) }
      let render-list(entries) = {
        let n = calc.max(entries.len(), 1)
        let gap = if n <= 4 { 17pt } else { 11pt }
        let rh = if row-height != auto {
          row-height
        } else {
          calc.min(78pt, (364pt - (n - 1) * gap) / n)
        }
        v(8pt)
        stack(dir: ttb, spacing: gap, ..entries.enumerate().map(((i, e)) => {
          let c = e.at(2)
          let nc = if num-color != auto { num-color } else if accent-cycle != none or e.at(3) { c } else { pal.gold }
          panel(
            align(left + horizon, grid(
              columns: (56pt, 1fr),
              column-gutter: 12pt,
              align: horizon,
              mono(sizes.large * 1.0, nc, numbering("01", i + 1)),
              stack(
                dir: ttb,
                spacing: if is-zh { 6pt } else { 5pt },
                text(size: size, weight: "bold", fill: pal.ink)[#e.at(0)],
                ..if e.at(1) != none and e.at(1) != "" {
                  (text(size: sizes.caption * 0.93, fill: pal.text_soft)[#e.at(1)],)
                } else { () },
              ),
            )),
            left-bar: (5pt, c),
            height: rh,
            inset: (x: 20pt, y: 10pt),
          )
        }))
      }
      if items == auto {
        context {
          let secs = query(heading.where(level: 1)).filter(h => h.outlined)
          let entries = secs.enumerate().map(((i, h)) => (
            h.body, none, cycle.at(calc.rem(i, cycle.len())), false
          ))
          render-list(entries)
        }
      } else {
        let entries = items.enumerate().map(((i, item)) => (
          item.at(0),
          item.at(1, default: none),
          if item.len() >= 3 { item.at(2) } else { cycle.at(calc.rem(i, cycle.len())) },
          item.len() >= 3,
        ))
        render-list(entries)
      }
    },

    // Slide 4 — Visual Layout A: left text card + takeaway callout, right figure.
    "visual_a": (
      points-title: auto,
      bullets: (),
      takeaway: none,
      takeaway-label: auto,
      fig: none,
      caption: none,
      ratio: (41.5fr, 58.5fr),
      accent: pal.cerulean,
      takeaway-accent: pal.terracotta,
      size: sizes.caption * 0.96,
      fig-height: 384pt,
      takeaway-height: 86pt,
    ) => {
      let pt-title = if points-title != auto { points-title } else if is-zh { [核心要点] } else { [Main Points] }
      let tk-label = if takeaway-label != auto { takeaway-label } else if is-zh { [核心结论] } else { [KEY TAKEAWAY] }
      let gap = 16pt
      let main-h = if takeaway != none { fig-height - takeaway-height - gap } else { fig-height }
      grid(
        columns: ratio,
        column-gutter: 20pt,
        align: top,
        stack(
          dir: ttb,
          spacing: gap,
          panel(
            stack(
              dir: ttb,
              spacing: 14pt,
              text(size: sizes.normal * 0.83, weight: "bold", fill: pal.ink)[#pt-title],
              hkust-bullets(bullets, size: size, accent: accent, gap: 13pt),
            ),
            top-bar: (4.5pt, accent),
            height: main-h,
            inset: (x: 18pt, y: 16pt),
          ),
          ..if takeaway != none {
            (label-card(
              tk-label,
              takeaway,
              accent: takeaway-accent,
              pale: true,
              left-bar: false,
              size: size * 0.94,
              height: takeaway-height,
            ),)
          } else { () },
        ),
        figure-frame(
          if fig != none { fig } else { visual-slot("Figure / Chart / Image") },
          caption: caption,
          height: fig-height,
          inset: 14pt,
        ),
      )
    },

    // Slide 5 — Visual Layout B: hero data plot + two side callouts + bottom bar.
    "visual_b": (
      fig: none,
      obs-label: auto,
      observation: [],
      insight-label: auto,
      insight: [],
      bottom: none,
      ratio: (2.43fr, 1fr),
      accent: pal.cerulean,
      insight-color: pal.terracotta,
      size: sizes.caption * 0.91,
      fig-height: 308pt,
      card-height: auto,
      bottom-height: 60pt,
    ) => {
      let o-label = if obs-label != auto { obs-label } else if is-zh { [主要观测] } else { [PRIMARY OBSERVATION] }
      let i-label = if insight-label != auto { insight-label } else if is-zh { [关键洞见] } else { [KEY INSIGHT] }
      let card-gap = 18pt
      let ch = if card-height != auto { card-height } else { (fig-height - card-gap) / 2 }
      stack(
        dir: ttb,
        spacing: 16pt,
        grid(
          columns: ratio,
          column-gutter: 19pt,
          align: top,
          figure-frame(
            if fig != none { fig } else { visual-slot("Hero Data Chart / Multi-Panel Plot") },
            height: fig-height,
            inset: 14pt,
          ),
          stack(
            dir: ttb,
            spacing: card-gap,
            label-card(o-label, observation, accent: accent, pale: false, left-bar: true, size: size, height: ch),
            label-card(i-label, insight, accent: insight-color, pale: true, left-bar: false, size: size, height: ch),
          ),
        ),
        ..if bottom != none {
          (bottom-bar(bottom, accent: pal.navy, height: bottom-height, size: sizes.caption * 0.94),)
        } else { () },
      )
    },

    // Visual Layout C: synthesis visual left + 3 clearly differentiated theme cards right
    // (Cerulean / Dusty Plum / Muted Terracotta — distinct hues, <=4 colors/slide).
    "visual_c": (
      fig: none,
      label: auto,
      themes: (),
      ratio: (2.71fr, 1fr),
      accent-cycle: none,
      size: sizes.caption * (if is-zh { 0.86 } else { 0.84 }),
      fig-height: 384pt,
      card-height: auto,
    ) => {
      let lbl = if label != auto { label } else if is-zh { [三大核心维度] } else { [THREE KEY THEMES] }
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.cerulean, pal.plum, pal.terracotta) }
      let n = calc.max(themes.len(), 1)
      let gap = 13pt
      let header-reserve = 25pt
      let ch = if card-height != auto {
        card-height
      } else {
        (fig-height - header-reserve - (n - 1) * gap) / n
      }
      grid(
        columns: ratio,
        column-gutter: 18pt,
        align: top,
        figure-frame(
          if fig != none { fig } else { visual-slot("Synthesis Visual · Mechanism Schematic") },
          height: fig-height,
          inset: 14pt,
        ),
        stack(
          dir: ttb,
          spacing: 0pt,
          block(height: header-reserve, align(left + top,
            mono(sizes.chrome * (if is-zh { 0.86 } else { 0.82 }), pal.gold, lbl, tracking: 0.05em))),
          stack(dir: ttb, spacing: gap, ..themes.enumerate().map(((i, item)) => {
            let c = if item.len() >= 3 { item.at(2) } else { cycle.at(calc.rem(i, cycle.len())) }
            panel(
              stack(
                dir: ttb,
                spacing: 6pt,
                text(size: sizes.caption * 0.92, weight: "bold", fill: c)[#item.at(0)],
                {
                  set par(leading: if is-zh { 0.76em } else { 0.66em })
                  text(size: size, fill: pal.text_soft)[#item.at(1)]
                },
              ),
              left-bar: (4.5pt, c),
              height: ch,
              inset: (x: 14pt, y: 11pt),
            )
          })),
        ),
      )
    },

    // Slide 7 — Visual Layout D: full-width hero figure + summary caption bar.
    "visual_d": (
      fig: none,
      caption: none,
      summary: none,
      accent: pal.navy,
      size: sizes.caption * 0.95,
      fig-height: auto,
      bottom-height: 56pt,
    ) => {
      let fh = if fig-height != auto {
        fig-height
      } else if summary != none {
        384pt - bottom-height - 16pt
      } else {
        384pt
      }
      stack(
        dir: ttb,
        spacing: 16pt,
        figure-frame(
          if fig != none { fig } else { visual-slot("Wide Visual Canvas · Architecture · Derivation") },
          caption: caption,
          height: fh,
          inset: 14pt,
        ),
        ..if summary != none { (bottom-bar(summary, accent: accent, height: bottom-height, size: size),) } else { () },
      )
    },

    // Slide 8 — Visual Layout E: side-by-side dual visual comparison panels.
    "visual_e": (
      a-label: [PANEL A], a-title: [First Plot or Case], a-fig: none, a-notes: (),
      b-label: [PANEL B], b-title: [Second Plot or Case], b-fig: none, b-notes: (),
      a-color: pal.cerulean, b-color: pal.terracotta,
      size: sizes.caption * 0.92,
      fig-height: 166pt,
      panel-height: 384pt,
      gap: 22pt,
    ) => {
      let panel-col(label, title, fig, notes, c) = panel(
        stack(
          dir: ttb,
          spacing: 0pt,
          mono(sizes.chrome * (if is-zh { 0.84 } else { 0.80 }), c, label, tracking: 0.05em),
          v(5pt),
          text(size: sizes.normal * 0.90, weight: "bold", fill: pal.ink)[#title],
          v(12pt),
          block(
            width: 100%,
            height: fig-height,
            fill: if fig != none { none } else { pal.matte },
            inset: if fig != none { 2pt } else { 0pt },
            align(center + horizon, if fig != none { fig } else { visual-slot("Figure / Plot") }),
          ),
          ..if notes != () {
            (v(14pt), hkust-bullets(notes, size: size, accent: c, gap: 9pt))
          } else { () },
        ),
        top-bar: (4.5pt, c),
        height: panel-height,
        inset: (x: 20pt, y: 16pt),
      )
      grid(
        columns: (1fr, 1fr),
        column-gutter: gap,
        align: top,
        panel-col(a-label, a-title, a-fig, a-notes, a-color),
        panel-col(b-label, b-title, b-fig, b-notes, b-color),
      )
    },

    // Three-column highlights: unified Navy top bar + Gold numerals (override via `accent-cycle:`).
    "three_highlights": (items, accent-cycle: none, num-color: auto, size: sizes.caption * 0.92, card-height: 384pt) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.navy,) }
      grid(
        columns: (1fr, 1fr, 1fr),
        column-gutter: 19pt,
        align: top,
        ..items.enumerate().map(((i, item)) => {
          let c = cycle.at(calc.rem(i, cycle.len()))
          let nc = if num-color != auto { num-color } else if accent-cycle != none { c } else { pal.gold }
          panel(
            stack(
              dir: ttb,
              spacing: 0pt,
              mono(sizes.xlarge * 0.89, nc, numbering("01", i + 1)),
              v(10pt),
              text(size: sizes.normal * 0.83, weight: "bold", fill: pal.ink)[#item.at(0)],
              v(10pt),
              line(length: 100%, stroke: 0.7pt + pal.hairline),
              v(12pt),
              {
                set par(leading: body-leading)
                text(size: size, fill: pal.text_soft)[#item.at(1)]
              },
              ..if item.len() >= 3 {
                (v(16pt), hkust-bullets(item.at(2), size: size * 0.96, accent: c, gap: 11pt))
              } else { () },
            ),
            top-bar: (4.5pt, c),
            height: card-height,
            inset: (x: 18pt, y: 18pt),
          )
        }),
      )
    },

    // Four-part 2x2 grid: unified Navy left bar + Gold numerals (override via `accent-cycle:`).
    "quad_grid": (items, accent-cycle: none, num-color: auto, size: sizes.caption * 0.94, card-height: 181pt) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.navy,) }
      grid(
        columns: (1fr, 1fr),
        column-gutter: 23pt,
        row-gutter: 22pt,
        align: top,
        ..items.enumerate().map(((i, item)) => {
          let c = if item.len() >= 3 { item.at(2) } else { cycle.at(calc.rem(i, cycle.len())) }
          let nc = if num-color != auto { num-color } else if accent-cycle != none or item.len() >= 3 { c } else { pal.gold }
          panel(
            stack(
              dir: ttb,
              spacing: 0pt,
              grid(
                columns: (auto, 1fr),
                column-gutter: 14pt,
                align: horizon,
                mono(sizes.large * 1.0, nc, numbering("01", i + 1)),
                text(size: sizes.normal * 0.83, weight: "bold", fill: pal.ink)[#item.at(0)],
              ),
              v(10pt),
              line(length: 100%, stroke: 0.65pt + pal.hairline),
              v(12pt),
              {
                set par(leading: body-leading)
                text(size: size, fill: pal.text_soft)[#item.at(1)]
              },
            ),
            left-bar: (5pt, c),
            height: card-height,
            inset: (x: 18pt, y: 16pt),
          )
        }),
      )
    },

    // Process & timeline: unified Navy badges & top bars + Warm Gold summary note accent.
    "process_steps": (steps, note: none, accent-cycle: none, size: sizes.caption * 0.94, card-height: 214pt) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.navy,) }
      let n = steps.len()
      let badge-h = 37pt
      let badge-w = 40pt
      let note-h = 64pt
      stack(
        dir: ttb,
        spacing: 20pt,
        {
          v(16pt)
          box(width: 100%)[
            #place(
              top + left,
              dx: badge-w / 2,
              dy: badge-h / 2 - 1pt,
              rect(width: 100% - badge-w, height: 2pt, fill: pal.hairline, stroke: none),
            )
            #grid(
              columns: (1fr,) * n,
              column-gutter: 19pt,
              align: top,
              ..steps.enumerate().map(((i, item)) => {
                let c = cycle.at(calc.rem(i, cycle.len()))
                stack(
                  dir: ttb,
                  spacing: 16pt,
                  block(width: badge-w, height: badge-h, fill: c, inset: 0pt,
                    align(center + horizon, mono(sizes.caption * 1.0, pal.white, numbering("01", i + 1))),
                  ),
                  panel(
                    stack(
                      dir: ttb,
                      spacing: 10pt,
                      text(size: sizes.normal * 0.80, weight: "bold", fill: pal.ink)[#item.at(0)],
                      {
                        set par(leading: if is-zh { 0.84em } else { 0.74em })
                        text(size: size, fill: pal.text_soft)[#item.at(1)]
                      },
                    ),
                    top-bar: (4pt, c),
                    height: card-height,
                    inset: (x: 16pt, y: 18pt),
                  ),
                )
              }),
            )
          ]
        },
        ..if note != none {
          (panel(
            align(left + horizon, {
              set par(leading: body-leading)
              text(size: size, fill: pal.ink)[#note]
            }),
            fill: pal.paper_bg,
            line-color: pal.hairline,
            left-bar: (5pt, pal.gold),
            height: note-h,
            inset: (x: 18pt, y: 10pt),
          ),)
        } else { () },
      )
    },

    // New Theory, Formula & Conceptual Diagram layouts
    "equation_anatomy": equation-anatomy,
    "concept_flow": concept-flow,
    "eq_term": eq-term,
    "theory_box": theory-box,
    "definition_box": definition-box,
    "theorem_box": theorem-box,
    "intuition_box": intuition-box,
    "takeaway_box": takeaway-box,

    // Low-level helpers & HKUST-styled gadgets for custom compositions
    "panel": panel,
    "visual_slot": visual-slot,
    "figure_frame": figure-frame,
    "hkust_bullets": hkust-bullets,
    "bottom_bar": bottom-bar,
    "label_card": label-card,
    "hkust_table": hkust-data-table,
    "hkust_callout": hkust-callout,
    "hkust_rail_pull": hkust-rail-pull,
  )
}
