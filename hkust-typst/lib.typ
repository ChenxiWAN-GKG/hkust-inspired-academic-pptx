// Public entrypoint for the HKUST-inspired sci-brain-slides theme.
// Drop-in companion to `@preview/sci-brain-slides:0.2.0`:
// returns the same `(theme, palette, sizes, font, gadgets, layouts)` shape as
// `setup()`, plus HKUST slide-level helpers and theory/equation gadgets.

#import "@preview/touying:0.7.4": *
#import "@preview/sci-brain-slides:0.2.0": type-scale, gadgets as sci-gadgets, layouts as sci-layouts
#import "palette.typ": hkust-colors as hkust-colors-base, make-palette
#let hkust-colors = hkust-colors-base
#import "theme.typ": (
  hkust-body-slide,
  hkust-slide,
  hkust-section-slide,
  hkust-title-slide,
  hkust-focus-slide,
  hkust-closing-slide,
  cite-footer,
)
#import "layouts.typ": make-hkust-layouts

#let setup-hkust(
  font: "Helvetica Neue",
  mono-font: "Menlo",
  cjk-font: none,
  lang: "en",
  text-size: 20pt,
  sizes: (:),
  palette-overrides: (:),
  footer-style: "minimal",
  footer-left: none,
  extra-config: (:),
) = {
  let pal = make-palette(overrides: palette-overrides)
  let scale = type-scale(text-size: text-size, overrides: sizes)
  let is-zh = lang == "zh"
  // Typst font arrays do per-script fallback: Latin glyphs from `font`, CJK glyphs
  // from `cjk-font`. Only list installed families (Typst warns on missing names).
  let font-family = if cjk-font != none and type(font) == str { (font, cjk-font) } else { font }
  let mono-family = if cjk-font != none and type(mono-font) == str { (mono-font, cjk-font) } else { mono-font }
  let math-family = if type(font-family) == array { ("New Computer Modern Math",) + font-family } else { ("New Computer Modern Math", font-family) }
  let hkust-layouts = make-hkust-layouts(pal, scale, mono-family, lang: lang)
  let theme-fn(font: font-family, ..args, body) = {
    set text(font: font, size: scale.normal, fill: pal.text, lang: lang, cjk-latin-spacing: auto)
    set par(leading: if is-zh { 0.80em } else { 0.68em })
    set list(
      indent: 0pt,
      body-indent: 0.65em,
      spacing: 0.6em,
      marker: text(font: font-family, fill: pal.cerulean, size: 0.72em)[▪],
    )
    show raw.where(block: false): set text(font: mono-family, size: 0.88em, fill: pal.cerulean_deep)
    show math.equation: set text(font: math-family)
    show: touying-slides.with(
      config-page(
        width: 960pt,
        height: 540pt,
        fill: pal.paper,
        margin: (top: 102pt, bottom: 50pt, x: 45pt),
        header-ascent: 19pt,
        footer-descent: 18pt,
      ),
      config-common(
        slide-fn: hkust-body-slide,
        new-section-slide-fn: hkust-section-slide,
        receive-body-for-new-section-slide-fn: true,
        zero-margin-header: false,
        zero-margin-footer: false,
        breakable: false,
        detect-overflow: true,
      ),
      config-colors(
        primary: pal.primary,
        primary-light: pal.primary_light,
        secondary: pal.secondary,
        neutral-lightest: pal.paper,
        neutral-dark: pal.text_soft,
        neutral-darkest: pal.text,
      ),
      config-store(
        palette: pal,
        sizes: scale,
        mono-font: mono-family,
        footer-style: footer-style,
        footer-left: footer-left,
        lang: lang,
      ),
      extra-config,
      ..args,
    )
    body
  }

  (
    theme: theme-fn,
    palette: pal,
    sizes: scale,
    font: font-family,
    mono-font: mono-family,
    // Override `data_table`, `callout`, and `rail_pull` with HKUST-styled versions
    // and expose theory/equation helpers cleanly in `deck.gadgets`.
    gadgets: sci-gadgets(pal, sizes: scale) + (
      data_table: hkust-layouts.hkust_table,
      callout: hkust-layouts.hkust_callout,
      rail_pull: hkust-layouts.hkust_rail_pull,
      eq_term: hkust-layouts.eq_term,
      theory_box: hkust-layouts.theory_box,
      definition_box: hkust-layouts.definition_box,
      theorem_box: hkust-layouts.theorem_box,
      intuition_box: hkust-layouts.intuition_box,
      takeaway_box: hkust-layouts.takeaway_box,
    ),
    layouts: sci-layouts(pal, sizes: scale) + hkust-layouts,
    // HKUST slide-level helpers (avoid colliding with `*`-imported sci-brain names):
    title-slide: hkust-title-slide,
    section-slide: hkust-section-slide,
    focus-slide: hkust-focus-slide,
    closing-slide: hkust-closing-slide,
    slide: hkust-slide,
    body-slide: hkust-body-slide,
    cite-footer: cite-footer,
    // Optional HKUST(GZ) AMAT logos (paths resolve relative to hkust-typst/):
    // Use `amat-logo` on Dark cover and `amat-logo-dark` on Light cover.
    amat-logo: image("assets/amat-logo-light.png", height: 44pt),
    amat-logo-dark: image("assets/amat-logo-dark.png", height: 44pt),
  )
}
