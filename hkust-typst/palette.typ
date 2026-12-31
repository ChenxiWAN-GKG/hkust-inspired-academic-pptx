// Unified "Editorial Academic Triad" color tokens, synced 1:1 across:
//   - hkust-typst/palette.typ      (Typst + Touying)
//   - scripts/build_template.py    (PowerPoint / Keynote PPTX)
//   - scripts/matplotlib_theme.py  (300-DPI Matplotlib figures)
//
// Strict per-slide color discipline (<= 4 colors per slide):
//   - Cool structural family : Deep Navy (#003366), Mid Navy (#2B5B8A), Slate Cerulean (#2B6287)
//   - Warm focal counterpoint: Warm Ochre Gold (#B5852A / #E0B44C), Muted Terracotta (#A84A32)
//   - Editorial neutrals     : Warm Alabaster Paper (#FCFCFA), Charcoal Ink (#1A1F26), Slate Muted (#55606E)
//
// Legacy token names (`teal`, `coral`, `sage`, `indigo`) are preserved so all
// existing `hkust-typst` and `sci-brain-slides` decks remain 100% compatible.

#let hkust-colors = (
  // --- Cool Structural Backbone (Headers, Operators, Primary Data) ---
  navy: rgb("#003366"),
  navy_mid: rgb("#2B5B8A"),
  navy_pale: rgb("#EDF2F7"),
  cerulean: rgb("#2B6287"),
  cerulean_pale: rgb("#EAF3F8"),
  cerulean_deep: rgb("#1E4966"),

  // --- Warm Earth Academic Counterpoint (Kickers, Intuition, Focal Contrast) ---
  gold_light: rgb("#E0B44C"),     // luminous antique gold for dark navy surfaces
  gold: rgb("#B5852A"),           // warm ochre gold for kickers & intuition on light paper
  gold_pale: rgb("#FAF4E6"),
  terracotta: rgb("#A84A32"),     // muted brick/terracotta for key findings & contrast
  terracotta_pale: rgb("#F9EEEC"),

  // --- Backward-compatible aliases synced to the Editorial Triad ---
  teal: rgb("#2B6287"),
  teal_pale: rgb("#EAF3F8"),
  teal_deep: rgb("#1E4966"),
  coral: rgb("#A84A32"),
  coral_pale: rgb("#F9EEEC"),

  // --- Restrained auxiliary tokens (multi-series plots & `callout(kind: "success")`) ---
  sage: rgb("#346B55"),
  sage_pale: rgb("#EEF5F1"),
  indigo: rgb("#465878"),
  indigo_pale: rgb("#EFF2F7"),

  // --- Editorial Neutrals ---
  paper: rgb("#FCFCFA"),          // warm alabaster / ivory paper canvas
  white: rgb("#FFFFFF"),
  matte: rgb("#F2F4F7"),
  ink: rgb("#1A1F26"),
  muted: rgb("#55606E"),
  faint: rgb("#8A94A0"),
  border: rgb("#DCE2E9"),

  // --- Dark-surface metadata & placeholder slots ---
  cover_sub: rgb("#C7DBEE"),
  cover_muted: rgb("#9CBCD8"),
  cover_slot: rgb("#093D72"),
  cover_slot_border: rgb("#366796"),
  cover_slot_text: rgb("#9CC4DF"),
)

// Merge order lets callers override any token (sci-brain semantic keys or
// HKUST color names) via `setup-hkust(palette-overrides: (...))`.
#let make-palette(overrides: (:)) = {
  let base = hkust-colors + overrides
  let cerulean = overrides.at("cerulean", default: overrides.at("teal", default: base.cerulean))
  let cerulean-pale = overrides.at("cerulean_pale", default: overrides.at("teal_pale", default: base.cerulean_pale))
  let cerulean-deep = overrides.at("cerulean_deep", default: overrides.at("teal_deep", default: base.cerulean_deep))
  let terracotta = overrides.at("terracotta", default: overrides.at("coral", default: base.terracotta))
  let terracotta-pale = overrides.at("terracotta_pale", default: overrides.at("coral_pale", default: base.terracotta_pale))
  let c = base + (
    cerulean: cerulean,
    cerulean_pale: cerulean-pale,
    cerulean_deep: cerulean-deep,
    teal: cerulean,
    teal_pale: cerulean-pale,
    teal_deep: cerulean-deep,
    terracotta: terracotta,
    terracotta_pale: terracotta-pale,
    coral: terracotta,
    coral_pale: terracotta-pale,
  )
  (
    // --- sci-brain-slides standard palette vocabulary ---
    primary: c.navy,
    primary_light: c.cover_sub,
    secondary: c.cerulean,
    on_primary: c.white,
    accent: c.cerulean,
    accent_deep: c.cerulean_deep,
    ink: c.ink,
    text: c.ink,
    text_soft: c.muted,
    paper: c.paper,
    paper_bg: c.white,
    hairline: c.border,
    success: c.sage,
    warning: c.terracotta,
    neutral_lightest: c.white,
    neutral_dark: c.muted,
    neutral_darkest: c.ink,
  ) + overrides + c
}
