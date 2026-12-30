// HKUST body layouts (Slides 2, 4–12 of the PPTX template) built as pure-Typst
// code-mode compositions bound to the active palette, type scale, mono font, and language.
// Canvas body area is 870pt x 388pt (matching PPTX 12.09in x 5.39in 1:1).

#let make-hkust-layouts(pal, sizes, mono-font, lang: "en") = {
  let is-zh = lang == "zh"
  let body-leading = if is-zh { 0.80em } else { 0.68em }
  let mono(size, fill, body, weight: "bold", style: "normal", tracking: 0pt) = {
    text(font: mono-font, size: size, fill: fill, weight: weight, style: style, tracking: tracking)[#body]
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
  let hkust-bullets(items, size: sizes.caption * 0.96, accent: pal.teal, gap: 11pt) = {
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
  // Default `left-bar: auto` uses a crisp left bar on white cards and a clean
  // 4-sided colored border (no thick left bar) on pale cards, matching the PPTX.
  let label-card(
    label,
    body,
    accent: pal.teal,
    pale: false,
    size: sizes.caption * 0.92,
    height: auto,
    left-bar: auto,
  ) = {
    let use-bar = if left-bar == auto { not pale } else { left-bar }
    let bg = if pale {
      if accent == pal.coral { pal.coral_pale }
      else if accent == pal.sage { pal.at("sage_pale", default: pal.teal_pale) }
      else if accent == pal.indigo { pal.at("indigo_pale", default: pal.teal_pale) }
      else if accent == pal.navy { pal.at("navy_pale", default: pal.teal_pale) }
      else { pal.teal_pale }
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

  let bottom-bar(body, accent: pal.teal, fill: pal.paper_bg, height: 58pt, size: sizes.caption * 0.95) = {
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

  // Slide 12 — Classic academic three-line booktabs table (matches PPTX slide 12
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
        top: if y == 0 { 1.5pt + pal.ink } else { none },
        bottom: if y == 0 { 0.9pt + pal.ink }
          else if y == nrows { 1.4pt + pal.ink }
          else { 0.65pt + pal.hairline },
        left: none,
        right: none,
      ),
      fill: (x, y) => {
        if y == 0 { pal.paper }
        else if (y - 1) in highlight { pal.teal_pale }
        else if highlight-col != none and x == highlight-col { pal.teal_pale }
        else if calc.rem(y - 1, 2) == 0 { pal.paper_bg }
        else { pal.paper }
      },
      table.header(..head.map(h => mono(sizes.chrome * (if is-zh { 0.86 } else { 0.82 }), pal.muted, upper(h), tracking: 0.05em))),
      ..body.enumerate().map(((i, r)) => {
        let emph = i in highlight
        r.enumerate().map(((j, c)) => {
          let col-emph = highlight-col != none and j == highlight-col
          let is-strong = j == 0 or emph or col-emph
          text(
            size: size,
            weight: if is-strong { "bold" } else { "regular" },
            fill: if is-strong { pal.teal } else { pal.muted },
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
    size: sizes.caption * 1.04,
    height: auto,
  ) = {
    let kind-map = (
      info: (pal.teal, pal.teal_pale),
      primary: (pal.navy, pal.at("navy_pale", default: pal.teal_pale)),
      secondary: (pal.indigo, pal.at("indigo_pale", default: pal.teal_pale)),
      success: (pal.sage, pal.at("sage_pale", default: pal.teal_pale)),
      warning: (pal.coral, pal.coral_pale),
      danger: (pal.coral.darken(15%), pal.coral_pale),
      accent: (pal.teal_deep, pal.teal_pale),
    )
    let pair = kind-map.at(kind, default: (pal.teal, pal.teal_pale))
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
    stroke: (left: 3.5pt + pal.accent),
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

  return (
    // Slide 2: Contents (explicit items or auto from level-1 headings).
    "outline_cards": (items: auto, accent-cycle: none, size: sizes.normal * 0.88, row-height: auto) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.teal, pal.indigo, pal.coral, pal.sage) }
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
          panel(
            align(left + horizon, grid(
              columns: (56pt, 1fr),
              column-gutter: 12pt,
              align: horizon,
              mono(sizes.large * 1.0, c, numbering("01", i + 1)),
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
            h.body, none, cycle.at(calc.rem(i, cycle.len()))
          ))
          render-list(entries)
        }
      } else {
        let entries = items.enumerate().map(((i, item)) => (
          item.at(0),
          item.at(1, default: none),
          if item.len() >= 3 { item.at(2) } else { cycle.at(calc.rem(i, cycle.len())) },
        ))
        render-list(entries)
      }
    },

    // Slide 4 — Visual Layout A: left text card + takeaway callout, right figure.
    // Left column aligns bottom-to-bottom with right figure frame (`fig-height`).
    "visual_a": (
      points-title: auto,
      bullets: (),
      takeaway: none,
      takeaway-label: auto,
      fig: none,
      caption: none,
      ratio: (41.5fr, 58.5fr),
      accent: pal.teal,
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
              accent: accent,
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
      accent: pal.teal,
      insight-color: pal.coral,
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
          (bottom-bar(bottom, accent: accent, height: bottom-height, size: sizes.caption * 0.94),)
        } else { () },
      )
    },

    // Slide 6 — Visual Layout C: synthesis visual left + 3 theme cards right.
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
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.coral, pal.indigo, pal.teal) }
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
            mono(sizes.chrome * (if is-zh { 0.86 } else { 0.82 }), pal.coral, lbl, tracking: 0.05em))),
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
      accent: pal.teal,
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
    // Real figures sit directly on clean white (no gray box behind white SVG);
    // placeholders use the subtle matte slot.
    "visual_e": (
      a-label: [PANEL A], a-title: [First Plot or Case], a-fig: none, a-notes: (),
      b-label: [PANEL B], b-title: [Second Plot or Case], b-fig: none, b-notes: (),
      a-color: pal.teal, b-color: pal.coral,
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

    // Slide 9 — Three-column highlights (full-height cards matching PPTX).
    "three_highlights": (items, accent-cycle: none, size: sizes.caption * 0.92, card-height: 384pt) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.teal, pal.coral, pal.sage) }
      grid(
        columns: (1fr, 1fr, 1fr),
        column-gutter: 19pt,
        align: top,
        ..items.enumerate().map(((i, item)) => {
          let c = cycle.at(calc.rem(i, cycle.len()))
          panel(
            stack(
              dir: ttb,
              spacing: 0pt,
              mono(sizes.xlarge * 0.89, c, numbering("01", i + 1)),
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

    // Slide 10 — Four-part 2x2 grid (figures can also sit inside any body).
    "quad_grid": (items, accent-cycle: none, size: sizes.caption * 0.94, card-height: 181pt) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.coral, pal.teal, pal.indigo, pal.sage) }
      grid(
        columns: (1fr, 1fr),
        column-gutter: 23pt,
        row-gutter: 22pt,
        align: top,
        ..items.enumerate().map(((i, item)) => {
          let c = if item.len() >= 3 { item.at(2) } else { cycle.at(calc.rem(i, cycle.len())) }
          panel(
            stack(
              dir: ttb,
              spacing: 0pt,
              grid(
                columns: (auto, 1fr),
                column-gutter: 14pt,
                align: horizon,
                mono(sizes.large * 1.0, c, numbering("01", i + 1)),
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

    // Slide 11 — Process & timeline with horizontal connector rail behind step badges.
    "process_steps": (steps, note: none, accent-cycle: none, size: sizes.caption * 0.94, card-height: 214pt) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.teal, pal.indigo, pal.coral, pal.sage) }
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
            left-bar: (5pt, pal.teal),
            height: note-h,
            inset: (x: 18pt, y: 10pt),
          ),)
        } else { () },
      )
    },

    // Expose helpers and HKUST-styled gadgets for custom compositions.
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
