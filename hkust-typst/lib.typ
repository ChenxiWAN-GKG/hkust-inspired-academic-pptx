// Public entrypoint for the HKUST-inspired sci-brain-slides theme.
// Drop-in companion to `@preview/sci-brain-slides:0.2.0`:
// returns the same `(theme, palette, sizes, font, gadgets, layouts)` shape as
// `setup()`, plus HKUST slide-level helpers.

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
  footer-left: none,
  extra-config: (:),
) = {
  let pal = make-palette(overrides: palette-overrides)
  let scale = type-scale(text-size: text-size, overrides: sizes)
  // Typst font arrays do per-script fallback: Latin glyphs from `font`, CJK glyphs
  // from `cjk-font`. Only list installed families (Typst warns on missing names).
  let font-family = if cjk-font != none and type(font) == str { (font, cjk-font) } else { font }
  let mono-family = if cjk-font != none and type(mono-font) == str { (mono-font, cjk-font) } else { mono-font }
  let hkust-layouts = make-hkust-layouts(pal, scale, mono-family)
  let theme-fn(font: font-family, ..args, body) = {
    set text(font: font, size: scale.normal, fill: pal.text, lang: lang)
    set par(leading: 0.68em)
    set list(
      indent: 0pt,
      body-indent: 0.65em,
      spacing: 0.6em,
      marker: text(font: font-family, fill: pal.teal, size: 0.72em)[▪],
    )
    show raw.where(block: false): set text(font: mono-family, size: 0.88em, fill: pal.teal_deep)
    show math.equation: set text(font: "New Computer Modern Math")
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
        footer-left: footer-left,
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
    // Override `data_table` and `callout` with HKUST-styled versions that preserve
    // sci-brain-slides signatures so `/write-slides` decks blend seamlessly.
    gadgets: sci-gadgets(pal, sizes: scale) + (
      data_table: hkust-layouts.hkust_table,
      callout: hkust-layouts.hkust_callout,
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
  )
}
