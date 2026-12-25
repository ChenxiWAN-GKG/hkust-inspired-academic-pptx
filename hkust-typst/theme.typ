// HKUST page chrome and special slides (cover, section break, focus, closing).
// Canvas is 960pt x 540pt (13.333in x 7.5in), matching scripts/build_template.py 1:1.

#import "@preview/touying:0.7.4": *

// Per-slide footer citation. Typst evaluates state in the page footer at the
// end of the page, so updates inside the slide body appear on that slide.
#let citation-state = state("hkust-footer-citation", none)
#let cite-footer(body) = citation-state.update(body)

#let _mono(mono-font, size, fill, body, weight: "bold", style: "normal", tracking: 0pt) = {
  text(font: mono-font, size: size, fill: fill, weight: weight, style: style, tracking: tracking)[#body]
}

// Crisp zero-miter card with optional left accent bar (matches PPTX overlaid rects).
#let _left-bar-card(body, fill: white, line-color: rgb("#DDE1E6"), bar-width: 5pt, bar-color: rgb("#2C6E7F"), height: auto, inset: 14pt) = {
  block(
    width: 100%,
    height: height,
    fill: fill,
    stroke: (left: none, top: 0.85pt + line-color, right: 0.85pt + line-color, bottom: 0.85pt + line-color),
    inset: 0pt,
    clip: true,
    grid(
      columns: (bar-width, 1fr),
      rows: if height == auto { (auto,) } else { (1fr,) },
      align: (top, top),
      grid.cell(fill: bar-color)[],
      block(width: 100%, height: if height == auto { auto } else { 100% }, inset: inset, body),
    ),
  )
}

// Header builder returning a `self => content` function so Touying evaluates
// it against the slide's merged configuration. Designed for a one-line claim title.
#let make-header(title: auto, kicker: auto) = (s => {
  let pal = s.store.palette
  let sizes = s.store.sizes
  let mf = s.store.mono-font
  let kicker-body = if kicker != auto {
    kicker
  } else {
    utils.display-current-heading(
      level: 1,
      style: (setting: b => b, numbered: false, current-heading) => upper(current-heading.body),
    )
  }
  let title-body = if title != auto { title } else { utils.display-current-heading(depth: s.slide-level) }
  block(
    width: 100%,
    inset: (bottom: 11pt),
    stroke: (bottom: 0.9pt + pal.hairline),
    stack(
      dir: ttb,
      spacing: 9pt,
      grid(
        columns: (auto, auto, 1fr),
        column-gutter: 9pt,
        align: horizon,
        rect(width: 24.5pt, height: 3pt, fill: pal.navy, stroke: none),
        _mono(mf, sizes.chrome * 0.80, pal.gold, kicker-body, tracking: 0.05em),
        [],
      ),
      text(size: sizes.large * 0.98, weight: "bold", fill: pal.ink)[#title-body],
    ),
  )
})

// Footer builder: quiet hairline + flush gold tick + faint footer text
// + optional italic citation + automatic navy mono slide number.
#let make-footer() = (s => {
  let pal = s.store.palette
  let sizes = s.store.sizes
  let mf = s.store.mono-font
  let footer-left = s.store.at("footer-left", default: none)
  let footer-color = pal.at("faint", default: pal.text_soft)
  block(width: 100%, stroke: (top: 0.65pt + pal.hairline), inset: (top: 6.5pt))[
    #place(top + left, dy: -7.5pt, rect(width: 34.5pt, height: 2.2pt, fill: pal.gold, stroke: none))
    #grid(
      columns: (auto, 1fr, auto),
      column-gutter: 18pt,
      align: horizon,
      text(size: sizes.chrome * 0.80, fill: footer-color)[
        #if footer-left != none { footer-left } else { s.info.title }
      ],
      context {
        let c = citation-state.get()
        if c != none {
          align(right, text(size: sizes.chrome * 0.74, style: "italic", fill: footer-color)[#c])
        }
      },
      align(right, _mono(mf, sizes.chrome * 0.80, pal.navy, context utils.slide-counter.display())),
    )
  ]
})

// Default body slide used for `== Claim title`.
#let hkust-body-slide(title: auto, kicker: auto, config: (:), body) = touying-slide-wrapper(self => {
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-page(
        header: make-header(title: title, kicker: kicker),
        footer: make-footer(),
      ),
      config,
    ),
    {
      citation-state.update(none)
      body
    },
  )
})

// Explicit body slide with per-slide kicker, title, and/or citation overrides.
// Usage: #(deck.slide)(title: [...], kicker: [...], citation: [...])[ ... ]
#let hkust-slide(title: auto, kicker: auto, citation: none, config: (:), body) = {
  hkust-body-slide(title: title, kicker: kicker, config: config, {
    if citation != none { cite-footer(citation) }
    body
  })
}

// Section divider (`= Section Title`), navy background + gold section number.
#let hkust-section-slide(body, ..args) = touying-slide-wrapper(self => {
  let pal = self.store.palette
  let sizes = self.store.sizes
  let num-block = context {
    let here-page = here().page()
    let n = query(heading.where(level: 1)).filter(h => h.location().page() <= here-page).len()
    _mono(self.store.mono-font, sizes.xlarge * 1.88, pal.gold_light, numbering("01", calc.max(n, 1)))
  }
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: true),
      config-page(
        header: none,
        footer: none,
        fill: pal.navy,
        margin: (left: 69pt, right: 64pt, top: 48pt, bottom: 48pt),
      ),
      ..args,
    ),
    {
      set align(left + horizon)
      grid(
        columns: (auto, auto, 1fr),
        column-gutter: 32pt,
        align: (left + horizon, center + horizon, left + horizon),
        num-block,
        rect(width: 3.6pt, height: 176pt, fill: pal.navy_mid, stroke: none),
        align(left, stack(
          dir: ttb,
          spacing: 14pt,
          _mono(self.store.mono-font, sizes.chrome * 0.88, pal.gold_light, "SECTION", tracking: 0.08em),
          {
            set par(leading: 0.48em)
            text(size: sizes.xlarge * 1.17, weight: "bold", fill: pal.white)[
              #utils.display-current-heading(level: 1)
            ]
          },
          ..if body != none {
            ({
              set par(leading: 0.72em)
              text(size: sizes.large * 0.73, fill: pal.cover_sub)[#body]
            },)
          } else { () },
        )),
      )
    },
  )
})

// Cover slide: deep navy + gold vertical bar + optional right-hand visual.
// `visual`: auto -> dashed placeholder slot; none -> no right column;
//           content (e.g. image("...")) -> shown in the right column.
#let hkust-title-slide(
  visual: auto,
  kicker: [INSTITUTION  ·  CONFERENCE / SEMINAR],
  extra: none,
  config: (:),
  ..args,
) = touying-slide-wrapper(self => {
  let pal = self.store.palette
  let sizes = self.store.sizes
  let info = self.info + args.named()
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: true),
      config-page(
        header: none,
        footer: none,
        fill: pal.navy,
        margin: (left: 52pt, right: 44pt, top: 44pt, bottom: 44pt),
      ),
      config,
    ),
    {
      set align(left + horizon)
      let meta-parts = ()
      if info.author != none { meta-parts.push(text(size: sizes.caption * 0.93, fill: pal.cover_muted)[#info.author]) }
      if info.institution != none {
        meta-parts.push(text(size: sizes.caption * 0.93, fill: pal.cover_muted)[#info.institution])
      }
      if info.date != none {
        meta-parts.push(text(size: sizes.caption * 0.93, fill: pal.cover_muted)[#utils.display-info-date(self)])
      }
      let left-block = block(
        stroke: (left: 6pt + pal.gold_light),
        inset: (left: 25pt, y: 6pt),
        width: 100%,
        stack(
          dir: ttb,
          spacing: 0pt,
          _mono(self.store.mono-font, sizes.chrome * 0.88, pal.gold_light, kicker, tracking: 0.06em),
          v(20pt),
          {
            set par(leading: 0.44em)
            text(size: sizes.xlarge * 1.22, weight: "bold", fill: pal.white)[#info.title]
          },
          ..if info.at("subtitle", default: none) != none {
            (v(18pt), {
              set par(leading: 0.76em)
              text(size: sizes.large * 0.76, fill: pal.cover_sub)[#info.subtitle]
            })
          } else { () },
          v(24pt),
          line(length: 100%, stroke: 0.9pt + pal.navy_mid),
          v(16pt),
          stack(dir: ttb, spacing: 7pt, ..meta-parts),
          ..if extra != none { (v(10pt), extra) } else { () },
        ),
      )
      if visual != none {
        grid(
          columns: (1.58fr, 1fr),
          column-gutter: 44pt,
          align: (left + horizon, center + horizon),
          left-block,
          block(width: 100%, height: 374pt, align(center + horizon, if visual == auto {
            block(
              width: 100%,
              height: 100%,
              fill: pal.cover_slot,
              stroke: (paint: pal.cover_slot_border, thickness: 0.9pt, dash: "dashed"),
              inset: 18pt,
              align(center + horizon, _mono(
                self.store.mono-font,
                sizes.chrome * 0.95,
                pal.cover_slot_text,
                "Optional Cover Graphic",
                weight: "normal",
                style: "italic",
              )),
            )
          } else {
            visual
          })),
        )
      } else {
        block(width: 82%)[#left-block]
      }
    },
  )
})

// Navy focus slide with gold accent bar (alternative to sci-brain focus-slide).
#let hkust-focus-slide(kicker: none, body) = touying-slide-wrapper(self => {
  let pal = self.store.palette
  let sizes = self.store.sizes
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: true),
      config-page(
        header: none,
        footer: none,
        fill: pal.navy,
        margin: (left: 84pt, right: 84pt, top: 64pt, bottom: 64pt),
      ),
    ),
    {
      set align(left + horizon)
      block(stroke: (left: 6pt + pal.gold_light), inset: (left: 28pt, y: 8pt))[
        #if kicker != none [
          #_mono(self.store.mono-font, sizes.chrome * 0.88, pal.gold_light, kicker, tracking: 0.08em)
          #v(14pt)
        ]
        #set par(leading: 0.56em)
        #text(size: sizes.xlarge * 1.05, weight: "bold", fill: pal.white)[#body]
      ]
    },
  )
})

// Summary & Thank-You closing slide (PPTX slide 13).
// `takeaways`: array of (title, body) or (title, body, color) records.
#let hkust-closing-slide(
  takeaways: (),
  kicker: [CONCLUSION],
  title: [Summary & Takeaways],
  thanks-kicker: [QUESTIONS & DISCUSSION],
  thanks-title: [Thank You],
  contact: none,
  accent-cycle: none,
  panel-height: 382pt,
  config: (:),
) = touying-slide-wrapper(self => {
  let pal = self.store.palette
  let sizes = self.store.sizes
  let cycle = if accent-cycle != none { accent-cycle } else { (pal.teal, pal.coral, pal.sage, pal.indigo) }
  let n = calc.max(takeaways.len(), 1)
  let card-gap = if n <= 3 { 18pt } else { 12pt }
  let card-h = (panel-height - (n - 1) * card-gap) / n
  let cards = stack(dir: ttb, spacing: card-gap, ..takeaways.enumerate().map(((i, item)) => {
    let c = if item.len() >= 3 { item.at(2) } else { cycle.at(calc.rem(i, cycle.len())) }
    _left-bar-card(
      fill: pal.paper_bg,
      line-color: pal.hairline,
      bar-width: 5pt,
      bar-color: c,
      height: card-h,
      inset: (left: 16pt, right: 18pt, y: 15pt),
      grid(
        columns: (auto, 1fr),
        column-gutter: 16pt,
        align: top,
        _mono(self.store.mono-font, sizes.large * 0.92, c, numbering("01", i + 1)),
        stack(
          dir: ttb,
          spacing: 7pt,
          text(size: sizes.normal * 0.80, weight: "bold", fill: pal.ink)[#item.at(0)],
          {
            set par(leading: 0.68em)
            text(size: sizes.caption * 0.92, fill: pal.text_soft)[#item.at(1)]
          },
        ),
      ),
    )
  }))
  let right-panel = block(width: 100%, height: panel-height, fill: pal.navy, inset: 0pt, clip: true)[
    #rect(width: 100%, height: 6pt, fill: pal.gold_light, stroke: none)
    #block(inset: (x: 28pt, top: 28pt, bottom: 20pt), width: 100%)[
      #_mono(self.store.mono-font, sizes.chrome * 0.86, pal.gold_light, thanks-kicker, tracking: 0.06em)
      #v(12pt)
      #text(size: sizes.xlarge * 1.06, weight: "bold", fill: pal.white)[#thanks-title]
      #v(16pt)
      #line(length: 100%, stroke: 0.9pt + pal.navy_mid)
      #v(16pt)
      #{
        set par(leading: 0.68em)
        text(size: sizes.caption * 0.93, fill: pal.cover_sub)[#contact]
      }
    ]
  ]
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-page(
        header: make-header(title: title, kicker: kicker),
        footer: make-footer(),
      ),
      config,
    ),
    {
      citation-state.update(none)
      grid(columns: (1.58fr, 1fr), column-gutter: 24pt, align: top, cards, right-panel)
    },
  )
})
