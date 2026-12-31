// HKUST page chrome and special slides (Dark & Light cover, section break, focus, closing).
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
#let _left-bar-card(
  body,
  fill: white,
  line-color: rgb("#DCE2E9"),
  bar-width: 5pt,
  bar-color: rgb("#2B6287"),
  height: auto,
  inset: 14pt,
) = {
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
  let is-zh = s.store.at("lang", default: "en") == "zh"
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
        _mono(mf, sizes.chrome * (if is-zh { 0.84 } else { 0.80 }), pal.gold, kicker-body,
          tracking: if is-zh { 0.04em } else { 0.05em }),
        [],
      ),
      text(size: sizes.large * (if is-zh { 0.95 } else { 0.98 }), weight: "bold", fill: pal.ink)[#title-body],
    ),
  )
})

// Footer builder:
// - `footer-style: "minimal"` (default): clutter-free bottom margin with ONLY
//   optional per-slide citation (bottom-left) + quiet slide number (bottom-right).
// - `footer-style: "classic"`: hairline + flush gold tick + running `footer-left`
//   title + right-aligned citation + navy mono slide number.
#let make-footer() = (s => {
  let pal = s.store.palette
  let sizes = s.store.sizes
  let mf = s.store.mono-font
  let is-zh = s.store.at("lang", default: "en") == "zh"
  let footer-style = s.store.at("footer-style", default: "minimal")
  let footer-left = s.store.at("footer-left", default: none)
  let footer-color = pal.at("faint", default: pal.text_soft)

  if footer-style == "classic" {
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
            align(right, text(
              size: sizes.chrome * (if is-zh { 0.78 } else { 0.74 }),
              style: if is-zh { "normal" } else { "italic" },
              fill: footer-color,
            )[#c])
          }
        },
        align(right, _mono(mf, sizes.chrome * 0.80, pal.navy, context utils.slide-counter.display())),
      )
    ]
  } else {
    // Minimal footer: zero running title, zero bottom hairline or tick.
    block(width: 100%, inset: (top: 8pt))[
      #grid(
        columns: (1fr, auto),
        column-gutter: 18pt,
        align: (left + horizon, right + horizon),
        context {
          let c = citation-state.get()
          if c != none {
            text(
              size: sizes.chrome * (if is-zh { 0.78 } else { 0.75 }),
              style: if is-zh { "normal" } else { "italic" },
              fill: footer-color,
            )[#c]
          }
        },
        _mono(mf, sizes.chrome * 0.78, footer-color, context utils.slide-counter.display(), weight: "regular"),
      )
    ]
  }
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
  let is-zh = self.store.at("lang", default: "en") == "zh"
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
            set par(leading: if is-zh { 0.56em } else { 0.48em })
            text(size: sizes.xlarge * (if is-zh { 1.12 } else { 1.17 }), weight: "bold", fill: pal.white)[
              #utils.display-current-heading(level: 1)
            ]
          },
          ..if body != none {
            ({
              set par(leading: if is-zh { 0.82em } else { 0.72em })
              text(size: sizes.large * (if is-zh { 0.70 } else { 0.73 }), fill: pal.cover_sub)[#body]
            },)
          } else { () },
        )),
      )
    },
  )
})

// Cover slide supporting both Dark (`variant: "dark"`) and Light (`variant: "light"`).
// - `variant`: `"dark"` (deep navy + gold vertical bar) or `"light"` (warm paper + two-tone navy/gold bar).
// - `visual`: none (default, uncluttered cover), content (e.g. image(...)), or `auto` (dashed placeholder slot).
// - `logo`: optional institutional/thrust logo content (use `deck.amat-logo` on dark, `deck.amat-logo-dark` on light).
// - `logo-align`: placement on the cover (default `top + left`; also `top + right`, `bottom + right`).
// - `logo-box`: set true to place a subtle crisp white badge behind dark-on-light logos on dark covers.
// - `kicker`: optional gold mono label above title (pass `none` to omit).
#let hkust-title-slide(
  variant: "dark",
  visual: none,
  logo: auto,
  logo-align: top + left,
  logo-box: false,
  kicker: [HKUST(GZ)  ·  SEMINAR],
  extra: none,
  config: (:),
  ..args,
) = touying-slide-wrapper(self => {
  let pal = self.store.palette
  let sizes = self.store.sizes
  let is-zh = self.store.at("lang", default: "en") == "zh"
  let is-dark = variant != "light"
  let info = self.info + args.named()
  let resolved-logo = if logo != auto { logo } else { info.at("logo", default: none) }
  let has-visual = visual != none
  let has-subtitle = info.at("subtitle", default: none) != none
  let margin-x = if has-visual { 54pt } else { 68pt }

  let bg-fill = if is-dark { pal.navy } else { pal.paper }
  let kicker-fill = if is-dark { pal.gold_light } else { pal.gold }
  let title-fill = if is-dark { pal.white } else { pal.navy }
  let sub-fill = if is-dark { pal.cover_sub } else { pal.muted }
  let rule-fill = if is-dark { pal.navy_mid } else { pal.hairline }
  let author-fill = if is-dark { pal.white } else { pal.ink }
  let inst-fill = if is-dark { pal.cover_sub } else { pal.muted }
  let date-fill = if is-dark { pal.cover_muted } else { pal.faint }

  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-common(freeze-slide-counter: true),
      config-page(
        header: none,
        footer: none,
        fill: bg-fill,
        margin: (left: margin-x, right: if has-visual { 46pt } else { 68pt }, top: 42pt, bottom: 44pt),
      ),
      config,
    ),
    {
      let rendered-logo = if resolved-logo != none {
        if logo-box {
          box(fill: pal.white, radius: 3pt, inset: (x: 12pt, y: 7pt), resolved-logo)
        } else {
          resolved-logo
        }
      } else { none }

      if rendered-logo != none {
        place(logo-align, rendered-logo)
      }

      let sub-meta = ()
      if info.institution != none {
        sub-meta.push(text(size: sizes.caption * 1.0, fill: inst-fill)[#info.institution])
      }
      if info.date != none {
        sub-meta.push(text(size: sizes.caption * 0.95, fill: date-fill)[#utils.display-info-date(self)])
      }

      let title-size = if has-visual {
        sizes.xlarge * (if is-zh { 1.12 } else { 1.18 })
      } else {
        sizes.xlarge * (if is-zh { 1.20 } else { 1.28 })
      }

      let left-inner = stack(
        dir: ttb,
        spacing: 0pt,
        ..if kicker != none {
          (_mono(self.store.mono-font, sizes.chrome * 0.90, kicker-fill, kicker, tracking: 0.07em), v(20pt))
        } else { () },
        {
          set par(leading: if is-zh { 0.56em } else { 0.42em })
          text(size: title-size, weight: "bold", fill: title-fill)[#info.title]
        },
        ..if has-subtitle {
          (v(18pt), {
            set par(leading: if is-zh { 0.82em } else { 0.72em })
            text(size: sizes.large * (if is-zh { 0.72 } else { 0.75 }), fill: sub-fill)[#info.subtitle]
          })
        } else { () },
        v(if has-subtitle { 26pt } else { 32pt }),
        line(length: if has-visual { 100% } else { 68% }, stroke: 0.9pt + rule-fill),
        v(22pt),
        ..if info.author != none {
          (
            text(size: sizes.normal * 1.10, weight: "bold", fill: author-fill)[
              #info.author
            ],
            ..if sub-meta.len() > 0 { (v(10pt),) } else { () },
          )
        } else { () },
        ..if sub-meta.len() > 0 {
          (stack(dir: ttb, spacing: 6pt, ..sub-meta),)
        } else { () },
        ..if extra != none { (v(12pt), extra) } else { () },
      )

      let left-block = if is-dark {
        block(
          stroke: (left: 6pt + pal.gold_light),
          inset: (left: 28pt, y: 8pt),
          width: 100%,
          left-inner,
        )
      } else {
        // Light cover uses the iconic two-tone vertical bar (72% Navy + 28% Gold)
        layout(avail => {
          let inner-w = avail.width - 34pt
          let padded = block(width: inner-w, inset: (y: 8pt), left-inner)
          let h = measure(width: inner-w, padded).height
          let upper-h = h * 0.72
          let lower-h = calc.max(h - upper-h - 3pt, 14pt)
          grid(
            columns: (6pt, 1fr),
            column-gutter: 28pt,
            align: (top, top),
            stack(
              dir: ttb,
              spacing: 3pt,
              rect(width: 6pt, height: upper-h, fill: pal.navy, stroke: none),
              rect(width: 6pt, height: lower-h, fill: pal.gold, stroke: none),
            ),
            padded,
          )
        })
      }

      // Shift main stack down gently when a top logo is present so it never crowds the logo.
      let top-pad = if rendered-logo != none and (logo-align == top + left or logo-align == top + right or logo-align == top + center) {
        44pt
      } else { 0pt }

      set align(left + horizon)
      block(width: 100%, inset: (top: top-pad))[
        #if has-visual {
          grid(
            columns: (1.56fr, 1fr),
            column-gutter: 42pt,
            align: (left + horizon, center + horizon),
            left-block,
            block(width: 100%, height: if top-pad > 0pt { 334pt } else { 374pt }, align(center + horizon, if visual == auto {
              block(
                width: 100%,
                height: 100%,
                fill: if is-dark { pal.cover_slot } else { pal.matte },
                stroke: (
                  paint: if is-dark { pal.cover_slot_border } else { pal.hairline },
                  thickness: 0.9pt,
                  dash: "dashed",
                ),
                inset: 18pt,
                align(center + horizon, _mono(
                  self.store.mono-font,
                  sizes.chrome * 0.95,
                  if is-dark { pal.cover_slot_text } else { pal.faint },
                  "Optional Cover Graphic",
                  weight: "regular",
                  style: "italic",
                )),
              )
            } else {
              visual
            })),
          )
        } else {
          block(width: 90%)[#left-block]
        }
      ]
    },
  )
})

// Navy focus slide with gold accent bar (alternative to sci-brain focus-slide).
#let hkust-focus-slide(kicker: none, body) = touying-slide-wrapper(self => {
  let pal = self.store.palette
  let sizes = self.store.sizes
  let is-zh = self.store.at("lang", default: "en") == "zh"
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
        #set par(leading: if is-zh { 0.68em } else { 0.56em })
        #text(size: sizes.xlarge * (if is-zh { 0.98 } else { 1.05 }), weight: "bold", fill: pal.white)[#body]
      ]
    },
  )
})

// Summary & Thank-You closing slide (PPTX closing slide).
// `takeaways`: array of (title, body) or (title, body, color) records.
// Defaults to unified Navy bars + Gold numerals matching the dark closing panel.
#let hkust-closing-slide(
  takeaways: (),
  kicker: auto,
  title: auto,
  thanks-kicker: auto,
  thanks-title: auto,
  contact: none,
  accent-cycle: none,
  num-color: auto,
  panel-height: 382pt,
  config: (:),
) = touying-slide-wrapper(self => {
  let pal = self.store.palette
  let sizes = self.store.sizes
  let is-zh = self.store.at("lang", default: "en") == "zh"
  let resolved-kicker = if kicker != auto { kicker } else if is-zh { [总结与展望] } else { [CONCLUSION] }
  let resolved-title = if title != auto { title } else if is-zh { [总结与核心结论] } else { [Summary & Takeaways] }
  let resolved-tkicker = if thanks-kicker != auto { thanks-kicker } else if is-zh { [交流与讨论] } else { [QUESTIONS & DISCUSSION] }
  let resolved-ttitle = if thanks-title != auto { thanks-title } else if is-zh { [感谢聆听] } else { [Thank You] }
  let cycle = if accent-cycle != none { accent-cycle } else { (pal.navy,) }
  let n = calc.max(takeaways.len(), 1)
  let card-gap = if n <= 3 { 18pt } else { 12pt }
  let card-h = (panel-height - (n - 1) * card-gap) / n
  let cards = stack(dir: ttb, spacing: card-gap, ..takeaways.enumerate().map(((i, item)) => {
    let c = if item.len() >= 3 { item.at(2) } else { cycle.at(calc.rem(i, cycle.len())) }
    let nc = if num-color != auto { num-color } else if accent-cycle != none or item.len() >= 3 { c } else { pal.gold }
    _left-bar-card(
      fill: pal.paper_bg,
      line-color: pal.hairline,
      bar-width: 5pt,
      bar-color: c,
      height: card-h,
      inset: (left: 18pt, right: 18pt, y: 12pt),
      align(left + horizon, grid(
        columns: (auto, 1fr),
        column-gutter: 16pt,
        align: (left + top, left + top),
        _mono(self.store.mono-font, sizes.large * 0.92, nc, numbering("01", i + 1)),
        stack(
          dir: ttb,
          spacing: 7pt,
          text(size: sizes.normal * 0.80, weight: "bold", fill: pal.ink)[#item.at(0)],
          {
            set par(leading: if is-zh { 0.78em } else { 0.68em })
            text(size: sizes.caption * 0.92, fill: pal.text_soft)[#item.at(1)]
          },
        ),
      )),
    )
  }))
  let right-panel = block(width: 100%, height: panel-height, fill: pal.navy, inset: 0pt, clip: true)[
    #rect(width: 100%, height: 6pt, fill: pal.gold_light, stroke: none)
    #block(inset: (x: 26pt, top: 24pt, bottom: 18pt), width: 100%)[
      #_mono(self.store.mono-font, sizes.chrome * 0.86, pal.gold_light, resolved-tkicker, tracking: 0.06em)
      #v(10pt)
      #text(size: sizes.xlarge * (if is-zh { 1.0 } else { 1.06 }), weight: "bold", fill: pal.white)[#resolved-ttitle]
      #v(14pt)
      #line(length: 100%, stroke: 0.9pt + pal.navy_mid)
      #v(14pt)
      #{
        set par(leading: if is-zh { 0.70em } else { 0.66em })
        text(size: sizes.caption * 0.93, fill: pal.cover_sub)[#contact]
      }
    ]
  ]
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config-page(
        header: make-header(title: resolved-title, kicker: resolved-kicker),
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
