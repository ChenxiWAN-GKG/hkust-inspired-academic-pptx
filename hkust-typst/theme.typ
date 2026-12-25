// HKUST page chrome and special slides (cover, section break, focus, closing).
// Coordinates map 1:1 from the 13.333in x 7.5in PPTX (960pt x 540pt).

#import "@preview/touying:0.7.4": *

// Per-slide footer citation. Typst evaluates state in the page footer at the
// end of the page, so updates inside the slide body appear on that slide.
#let citation-state = state("hkust-footer-citation", none)
#let cite-footer(body) = citation-state.update(body)

#let _mono(mono-font, size, fill, body, weight: "bold", style: "normal") = {
  text(font: mono-font, size: size, fill: fill, weight: weight, style: style)[#body]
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
  block(width: 100%, inset: (bottom: 11pt), stroke: (bottom: 0.9pt + pal.hairline),
    stack(dir: ttb, spacing: 8pt,
      grid(
        columns: (auto, auto, 1fr), column-gutter: 9pt, align: horizon,
        rect(width: 24.5pt, height: 3pt, fill: pal.navy, stroke: none),
        _mono(mf, sizes.caption * 0.74, pal.gold, kicker-body),
        [],
      ),
      text(size: sizes.large * 0.92, weight: "bold", fill: pal.ink)[#title-body],
    ))
})

// Footer builder: hairline + gold tick + deck footer text + optional citation
// + automatic slide number.
#let make-footer() = (s => {
  let pal = s.store.palette
  let sizes = s.store.sizes
  let mf = s.store.mono-font
  let footer-left = s.store.at("footer-left", default: none)
  block(width: 100%, stroke: (top: 0.7pt + pal.hairline), inset: (top: 7pt))[
    #grid(
      columns: (auto, 1fr, auto), column-gutter: 16pt, align: bottom,
      box[
        #place(top + left, dy: -8pt, rect(width: 34pt, height: 2.2pt, fill: pal.gold, stroke: none))
        #text(size: sizes.chrome * 0.85, fill: pal.text_soft)[
          #if footer-left != none { footer-left } else { s.info.title }
        ]
      ],
      context {
        let c = citation-state.get()
        if c != none {
          align(right, text(size: sizes.chrome * 0.85, style: "italic", fill: pal.text_soft)[#c])
        }
      },
      align(right, _mono(mf, sizes.caption * 0.8, pal.navy, context utils.slide-counter.display())),
    )
  ]
})

// Default body slide used for `== Claim title`.
#let hkust-body-slide(title: auto, kicker: auto, config: (:), body) = touying-slide-wrapper(self => {
  touying-slide(self: self,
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
// Usage: #hkust-slide(title: [...], kicker: [...], citation: [...])[ ... ]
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
    _mono(self.store.mono-font, sizes.xlarge * 1.85, pal.gold_light, numbering("01", calc.max(n, 1)))
  }
  touying-slide(self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: true),
      config-page(header: none, footer: none, fill: pal.navy,
        margin: (left: 68pt, right: 64pt, top: 40pt, bottom: 40pt)),
      ..args,
    ),
    {
      set align(left + horizon)
      grid(
        columns: (auto, auto, 1fr), column-gutter: 28pt,
        align: (left + horizon, center + horizon, left + horizon),
        num-block,
        rect(width: 3.5pt, height: 155pt, fill: pal.navy_mid, stroke: none),
        align(left, stack(dir: ttb, spacing: 12pt,
          _mono(self.store.mono-font, sizes.caption * 0.85, pal.gold_light, "SECTION"),
          text(size: sizes.xlarge * 1.08, weight: "bold", fill: pal.white)[
            #utils.display-current-heading(level: 1)
          ],
          ..if body != none {
            (text(size: sizes.large * 0.76, fill: pal.cover_sub)[#body],)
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
  touying-slide(self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: true),
      config-page(header: none, footer: none, fill: pal.navy,
        margin: (left: 52pt, right: 46pt, top: 56pt, bottom: 36pt)),
      config,
    ),
    {
      set align(left + horizon)
      let meta-parts = ()
      if info.author != none { meta-parts.push(text(size: sizes.caption, fill: pal.cover_muted)[#info.author]) }
      if info.date != none {
        meta-parts.push(text(size: sizes.caption, fill: pal.cover_muted)[#utils.display-info-date(self)])
      }
      if info.institution != none {
        meta-parts.push(text(size: sizes.caption, fill: pal.cover_muted)[#info.institution])
      }
      let left-block = block(
        stroke: (left: 6pt + pal.gold_light),
        inset: (left: 26pt, y: 4pt),
        width: 100%,
        stack(dir: ttb, spacing: 0pt,
          _mono(self.store.mono-font, sizes.caption * 0.82, pal.gold_light, kicker),
          v(18pt),
          text(size: sizes.xlarge * 1.08, weight: "bold", fill: pal.white)[#info.title],
          ..if info.at("subtitle", default: none) != none {
            (v(14pt), text(size: sizes.large * 0.74, fill: pal.cover_sub)[#info.subtitle])
          } else { () },
          v(18pt),
          line(length: 100%, stroke: 0.9pt + pal.navy_mid),
          v(14pt),
          stack(dir: ttb, spacing: 5pt, ..meta-parts),
          ..if extra != none { (v(8pt), extra) } else { () },
        ),
      )
      if visual != none {
        grid(
          columns: (1.68fr, 1fr), column-gutter: 46pt, align: top,
          left-block,
          align(center + horizon, if visual == auto {
            block(width: 100%, height: 356pt,
              fill: pal.cover_slot,
              stroke: (paint: pal.cover_slot_border, thickness: 1pt, dash: "dashed"),
              inset: 18pt)[
              #align(center + horizon, _mono(self.store.mono-font, sizes.caption * 0.9, pal.cover_slot_text,
                "Optional Cover Graphic", weight: "normal", style: "italic"))
            ]
          } else {
            visual
          }),
        )
      } else {
        block(width: 84%)[#left-block]
      }
    },
  )
})

// Navy focus slide with gold accent bar (alternative to sci-brain focus-slide).
#let hkust-focus-slide(body) = touying-slide-wrapper(self => {
  let pal = self.store.palette
  let sizes = self.store.sizes
  touying-slide(self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: true),
      config-page(header: none, footer: none, fill: pal.navy,
        margin: (left: 76pt, right: 76pt, top: 60pt, bottom: 60pt)),
    ),
    {
      set align(left + horizon)
      block(stroke: (left: 6pt + pal.gold_light), inset: (left: 28pt, y: 6pt))[
        #text(size: sizes.xlarge, weight: "bold", fill: pal.white)[#body]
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
  config: (:),
) = touying-slide-wrapper(self => {
  let pal = self.store.palette
  let sizes = self.store.sizes
  let cycle = if accent-cycle != none { accent-cycle } else { (pal.teal, pal.coral, pal.sage, pal.indigo) }
  let cards = stack(dir: ttb, spacing: 11pt, ..takeaways.enumerate().map(((i, item)) => {
    let c = if item.len() >= 3 { item.at(2) } else { cycle.at(calc.rem(i, cycle.len())) }
    block(
      width: 100%, fill: pal.paper_bg,
      stroke: (left: 5pt + c, rest: 0.8pt + pal.hairline),
      inset: (left: 14pt, right: 12pt, top: 9pt, bottom: 9pt),
      grid(
        columns: (auto, 1fr), column-gutter: 13pt, align: top,
        _mono(self.store.mono-font, sizes.large * 0.85, c, numbering("01", i + 1)),
        stack(dir: ttb, spacing: 4pt,
          text(size: sizes.normal * 0.88, weight: "bold", fill: pal.ink)[#item.at(0)],
          text(size: sizes.caption * 0.96, fill: pal.text_soft)[#item.at(1)],
        ),
      ),
    )
  }))
  let right-panel = block(width: 100%, height: 330pt, fill: pal.navy, inset: 0pt)[
    #stack(dir: ttb, spacing: 0pt,
      rect(width: 100%, height: 6pt, fill: pal.gold_light, stroke: none),
      block(inset: (x: 24pt, y: 22pt), width: 100%)[
        #_mono(self.store.mono-font, sizes.caption * 0.78, pal.gold_light, thanks-kicker)
        #v(12pt)
        #text(size: sizes.xlarge, weight: "bold", fill: pal.white)[#thanks-title]
        #v(18pt)
        #line(length: 100%, stroke: 0.9pt + pal.navy_mid)
        #v(16pt)
        #text(size: sizes.caption, fill: pal.cover_sub)[#contact]
      ],
    )
  ]
  touying-slide(self: self,
    config: utils.merge-dicts(
      config-page(
        header: make-header(title: title, kicker: kicker),
        footer: make-footer(),
      ),
      config,
    ),
    {
      citation-state.update(none)
      grid(columns: (1.62fr, 1fr), column-gutter: 28pt, align: top, cards, right-panel)
    },
  )
})
