// HKUST body layouts (Slides 2, 4–12 of the PPTX template) built as pure-Typst
// code-mode compositions bound to the active palette, type scale, and mono font.
// These compose inside a `== Heading` slide alongside sci-brain layouts.

#let make-hkust-layouts(pal, sizes, mono-font) = {
  let mono(size, fill, body, weight: "bold", style: "normal") = {
    text(font: mono-font, size: size, fill: fill, weight: weight, style: style)[#body]
  }

  // Square-cornered white card with optional colored top or left strip drawn
  // via native stroke so bars always match the card's exact dimensions.
  let panel(body, fill: pal.paper_bg, line-color: pal.hairline, top-bar: none, left-bar: none, inset: 12pt) = {
    let side-stroke = if top-bar != none {
      (top: top-bar.at(0) + top-bar.at(1), rest: 0.8pt + line-color)
    } else if left-bar != none {
      (left: left-bar.at(0) + left-bar.at(1), rest: 0.8pt + line-color)
    } else {
      0.8pt + line-color
    }
    block(width: 100%, fill: fill, stroke: side-stroke, inset: inset, body)
  }

  // Figure placeholder (pass `image(...)` content for real figures).
  let visual-slot(label, height: 160pt, dark: false, label-size: sizes.caption * 0.9) = {
    block(
      width: 100%, height: height,
      fill: if dark { pal.cover_slot } else { pal.matte },
      stroke: if dark { (paint: pal.cover_slot_border, thickness: 0.9pt, dash: "dashed") } else { none },
      inset: 12pt,
      align(center + horizon, mono(label-size, if dark { pal.cover_slot_text } else { pal.faint },
        label, weight: "normal", style: "italic")),
    )
  }

  // Figure frame whose OUTER height equals `height` exactly (including padding).
  let figure-frame(fig, caption: none, height: 280pt, inset: 10pt) = {
    let inner-h = if caption != none { height - 2 * inset - 24pt } else { height - 2 * inset }
    block(width: 100%, height: height, fill: pal.paper_bg, stroke: 0.8pt + pal.hairline, inset: inset)[
      #block(width: 100%, height: inner-h)[#align(center + horizon, fig)]
      #if caption != none [
        #v(4pt)
        #text(size: sizes.caption * 0.85, fill: pal.text_soft)[#caption]
      ]
    ]
  }

  // Bullet list matching PPTX: colored square marker + bold ink lead + muted body.
  // Accepts an array of `(lead, body)` pairs, plain items, or arbitrary content.
  let hkust-bullets(items, size: sizes.caption * 1.05, accent: pal.teal, gap: 8pt) = {
    if type(items) == array {
      let rows = items.map(it => {
        let body-content = if type(it) == array {
          [#text(weight: "bold", fill: pal.ink)[#it.at(0)] #text(fill: pal.text_soft)[#it.at(1)]]
        } else {
          text(fill: pal.text)[#it]
        }
        block(width: 100%, inset: (bottom: gap))[
          #grid(columns: (auto, 1fr), column-gutter: 7pt, align: top,
            block(inset: (top: size * 0.26), rect(width: size * 0.34, height: size * 0.34, fill: accent)),
            block(width: 100%, text(size: size, body-content)))
        ]
      })
      stack(dir: ttb, ..rows)
    } else {
      block(text(size: size, fill: pal.text)[#items])
    }
  }

  // Label + body callout card used across Layouts B and C.
  let label-card(label, body, accent: pal.teal, pale: false, size: sizes.caption * 1.05, height: auto, left-bar: true) = {
    let bg = if pale {
      if accent == pal.coral { pal.coral_pale } else { pal.teal_pale }
    } else { pal.paper_bg }
    block(
      width: 100%, height: height, fill: bg,
      stroke: if left-bar {
        (left: 5pt + accent, rest: (if pale { 0.8pt + accent } else { 0.8pt + pal.hairline }))
      } else {
        0.8pt + (if pale { accent } else { pal.hairline })
      },
      inset: (x: 12pt, y: 9pt),
      stack(dir: ttb, spacing: 7pt,
        mono(sizes.caption * 0.72, accent, label),
        text(size: size, fill: if pale { pal.ink } else { pal.text_soft })[#body],
      ),
    )
  }

  let bottom-bar(body, accent: pal.teal, fill: pal.paper_bg, height: 48pt, size: sizes.caption * 1.08) = {
    block(width: 100%, height: height, fill: fill, stroke: 0.9pt + accent, inset: (x: 14pt, y: 6pt))[
      #align(left + horizon, text(size: size, fill: pal.ink)[#body])
    ]
  }

  return (
    // Slide 2: Contents (explicit items or auto from level-1 headings).
    "outline_cards": (items: auto, accent-cycle: none, size: sizes.normal * 0.92, row-height: 70pt) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.teal, pal.indigo, pal.coral, pal.sage) }
      let render-row(i, title-body, sub, c) = {
        panel(
          grid(
            columns: (auto, 1fr), column-gutter: 16pt, align: horizon,
            mono(sizes.large * 0.85, c, numbering("01", i + 1)),
            stack(dir: ttb, spacing: 3pt,
              text(size: size, weight: "bold", fill: pal.ink)[#title-body],
              ..if sub != none and sub != "" {
                (text(size: sizes.caption * 0.85, fill: pal.text_soft)[#sub],)
              } else { () },
            ),
          ),
          left-bar: (5pt, c), inset: (x: 16pt, y: 8pt),
        )
      }
      if items == auto {
        context {
          let secs = query(heading.where(level: 1)).filter(h => h.outlined)
          stack(dir: ttb, spacing: 11pt, ..secs.enumerate().map(((i, h)) => {
            render-row(i, h.body, none, cycle.at(calc.rem(i, cycle.len())))
          }))
        }
      } else {
        stack(dir: ttb, spacing: 11pt, ..items.enumerate().map(((i, item)) => {
          render-row(i, item.at(0), item.at(1, default: none),
            if item.len() >= 3 { item.at(2) } else { cycle.at(calc.rem(i, cycle.len())) })
        }))
      }
    },

    // Slide 4 — Visual Layout A: left text card + takeaway callout, right figure.
    "visual_a": (
      points-title: [Main Points],
      bullets: (),
      takeaway: none,
      takeaway-label: [KEY TAKEAWAY],
      fig: none,
      caption: none,
      ratio: (42fr, 58fr),
      accent: pal.teal,
      size: sizes.caption * 1.02,
      fig-height: 312pt,
    ) => grid(
      columns: ratio, column-gutter: 22pt, align: top,
      stack(dir: ttb, spacing: 11pt,
        panel(
          stack(dir: ttb, spacing: 8pt,
            text(size: size * 1.12, weight: "bold", fill: pal.ink)[#points-title],
            hkust-bullets(bullets, size: size, accent: accent, gap: 9pt),
          ),
          top-bar: (5pt, accent), inset: 12pt,
        ),
        ..if takeaway != none {
          (block(width: 100%, fill: pal.teal_pale, stroke: 0.8pt + accent, inset: (x: 12pt, y: 9pt),
            stack(dir: ttb, spacing: 6pt,
              mono(sizes.caption * 0.72, accent, takeaway-label),
              text(size: size * 0.96, fill: pal.ink)[#takeaway],
            )),)
        } else { () },
      ),
      figure-frame(if fig != none { fig } else { visual-slot("Figure / Chart / Image") },
        caption: caption, height: fig-height, inset: 11pt),
    ),

    // Slide 5 — Visual Layout B: hero data plot + two side callouts + bottom bar.
    "visual_b": (
      fig: none,
      obs-label: [PRIMARY OBSERVATION],
      observation: [],
      insight-label: [KEY INSIGHT],
      insight: [],
      bottom: none,
      ratio: (2.45fr, 1fr),
      accent: pal.teal,
      insight-color: pal.coral,
      size: sizes.caption * 1.0,
      fig-height: 246pt,
      card-height: 117pt,
    ) => stack(dir: ttb, spacing: 12pt,
      grid(columns: ratio, column-gutter: 20pt, align: top,
        figure-frame(if fig != none { fig } else { visual-slot("Hero Data Chart / Multi-Panel Plot") },
          height: fig-height, inset: 10pt),
        stack(dir: ttb, spacing: 12pt,
          label-card(obs-label, observation, accent: accent, pale: false, size: size, height: card-height),
          label-card(insight-label, insight, accent: insight-color, pale: true, size: size, height: card-height),
        ),
      ),
      ..if bottom != none { (bottom-bar(bottom, accent: accent, height: 50pt, size: size * 1.05),) } else { () },
    ),

    // Slide 6 — Visual Layout C: synthesis visual left + 3 theme cards right.
    "visual_c": (
      fig: none,
      label: [THREE KEY THEMES],
      themes: (),
      ratio: (2.65fr, 1fr),
      accent-cycle: none,
      size: sizes.caption * 0.96,
      fig-height: 336pt,
      card-height: 100pt,
    ) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.coral, pal.indigo, pal.teal) }
      grid(columns: ratio, column-gutter: 22pt, align: top,
        figure-frame(if fig != none { fig } else { visual-slot("Synthesis Visual · Mechanism Schematic") },
          height: fig-height, inset: 10pt),
        stack(dir: ttb, spacing: 10pt,
          mono(sizes.caption * 0.76, pal.coral, label),
          ..themes.enumerate().map(((i, item)) => {
            let c = if item.len() >= 3 { item.at(2) } else { cycle.at(calc.rem(i, cycle.len())) }
            block(width: 100%, height: card-height, fill: pal.paper_bg,
              stroke: (left: 5pt + c, rest: 0.8pt + pal.hairline), inset: (x: 12pt, y: 9pt),
              stack(dir: ttb, spacing: 7pt,
                text(size: size * 1.04, weight: "bold", fill: c)[#item.at(0)],
                text(size: size * 0.92, fill: pal.text_soft)[#item.at(1)],
              ))
          }),
        ),
      )
    },

    // Slide 7 — Visual Layout D: full-width hero figure + caption bar.
    "visual_d": (
      fig: none,
      caption: none,
      summary: none,
      accent: pal.teal,
      size: sizes.caption * 1.06,
      fig-height: 274pt,
    ) => stack(dir: ttb, spacing: 12pt,
      figure-frame(if fig != none { fig } else { visual-slot("Wide Visual Canvas · Architecture · Derivation") },
        caption: caption, height: fig-height, inset: 10pt),
      ..if summary != none { (bottom-bar(summary, accent: accent, height: 44pt, size: size),) } else { () },
    ),

    // Slide 8 — Visual Layout E: side-by-side comparison panels.
    "visual_e": (
      a-label: [PANEL A], a-title: [First Plot or Case], a-fig: none, a-notes: (),
      b-label: [PANEL B], b-title: [Second Plot or Case], b-fig: none, b-notes: (),
      a-color: pal.teal, b-color: pal.coral,
      size: sizes.caption * 0.94,
      fig-height: 132pt,
      gap: 22pt,
    ) => {
      let panel-col(label, title, fig, notes, c) = panel(
        stack(dir: ttb, spacing: 0pt,
          mono(sizes.caption * 0.72, c, label),
          v(4pt),
          text(size: size * 1.24, weight: "bold", fill: pal.ink)[#title],
          v(8pt),
          block(width: 100%, height: fig-height, fill: pal.matte, inset: 6pt)[
            #align(center + horizon, if fig != none { fig } else { visual-slot("Figure") })
          ],
          ..if notes != () {
            (v(9pt), hkust-bullets(notes, size: size, accent: c, gap: 6pt))
          } else { () },
        ),
        top-bar: (5pt, c), inset: 12pt,
      )
      grid(columns: (1fr, 1fr), column-gutter: gap, align: top,
        panel-col(a-label, a-title, a-fig, a-notes, a-color),
        panel-col(b-label, b-title, b-fig, b-notes, b-color),
      )
    },

    // Slide 9 — Three-column highlights.
    "three_highlights": (items, accent-cycle: none, size: sizes.caption * 0.96) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.teal, pal.coral, pal.sage) }
      grid(columns: (1fr, 1fr, 1fr), column-gutter: 18pt, align: top,
        ..items.enumerate().map(((i, item)) => {
          let c = cycle.at(calc.rem(i, cycle.len()))
          panel(
            stack(dir: ttb, spacing: 0pt,
              mono(sizes.xlarge * 0.82, c, numbering("01", i + 1)),
              v(8pt),
              text(size: size * 1.16, weight: "bold", fill: pal.ink)[#item.at(0)],
              v(7pt),
              line(length: 100%, stroke: 0.7pt + pal.hairline),
              v(9pt),
              text(size: size, fill: pal.text_soft)[#item.at(1)],
              ..if item.len() >= 3 {
                (v(10pt), hkust-bullets(item.at(2), size: size * 0.94, accent: c, gap: 8pt))
              } else { () },
            ),
            top-bar: (5pt, c), inset: 14pt,
          )
        }),
      )
    },

    // Slide 10 — Four-part 2x2 grid (figures can also sit inside any body).
    "quad_grid": (items, accent-cycle: none, size: sizes.caption * 1.0, card-height: 158pt) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.coral, pal.teal, pal.indigo, pal.sage) }
      grid(columns: (1fr, 1fr), column-gutter: 20pt, row-gutter: 18pt, align: top,
        ..items.enumerate().map(((i, item)) => {
          let c = if item.len() >= 3 { item.at(2) } else { cycle.at(calc.rem(i, cycle.len())) }
          block(width: 100%, height: card-height, fill: pal.paper_bg,
            stroke: (left: 5pt + c, rest: 0.8pt + pal.hairline), inset: (x: 15pt, y: 12pt),
            stack(dir: ttb, spacing: 0pt,
              grid(columns: (auto, 1fr), column-gutter: 12pt, align: horizon,
                mono(sizes.large * 0.92, c, numbering("01", i + 1)),
                text(size: size * 1.18, weight: "bold", fill: pal.ink)[#item.at(0)]),
              v(7pt),
              line(length: 100%, stroke: 0.7pt + pal.hairline),
              v(9pt),
              text(size: size, fill: pal.text_soft)[#item.at(1)],
            ),
          )
        }),
      )
    },

    // Slide 11 — Process & timeline (4-step or N-step sequence).
    "process_steps": (steps, note: none, accent-cycle: none, size: sizes.caption * 0.98) => {
      let cycle = if accent-cycle != none { accent-cycle } else { (pal.teal, pal.indigo, pal.coral, pal.sage) }
      let n = steps.len()
      stack(dir: ttb, spacing: 14pt,
        grid(columns: (1fr,) * n, column-gutter: 16pt, align: top,
          ..steps.enumerate().map(((i, item)) => {
            let c = cycle.at(calc.rem(i, cycle.len()))
            stack(dir: ttb, spacing: 10pt,
              block(width: 38pt, height: 30pt, fill: c, inset: 0pt)[
                #align(center + horizon, mono(sizes.caption * 0.9, pal.white, numbering("01", i + 1)))
              ],
              panel(
                stack(dir: ttb, spacing: 6pt,
                  text(size: size * 1.14, weight: "bold", fill: pal.ink)[#item.at(0)],
                  text(size: size, fill: pal.text_soft)[#item.at(1)],
                ),
                top-bar: (4pt, c), inset: 12pt,
              ),
            )
          }),
        ),
        ..if note != none {
          (block(width: 100%, height: 50pt, fill: pal.paper_bg,
            stroke: (left: 5pt + pal.teal, rest: 0.8pt + pal.hairline), inset: (x: 14pt, y: 6pt))[
            #align(left + horizon, text(size: size, fill: pal.ink)[#note])
          ],)
        } else { () },
      )
    },

    // Expose helpers for custom compositions.
    "panel": panel,
    "visual_slot": visual-slot,
    "figure_frame": figure-frame,
    "hkust_bullets": hkust-bullets,
    "bottom_bar": bottom-bar,
    "label_card": label-card,
  )
}
