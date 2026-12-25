// Exact color tokens from scripts/build_template.py, mapped onto the
// sci-brain-slides palette vocabulary so all sci-brain gadgets and layouts
// render natively in the HKUST house style.

#let hkust-colors = (
  navy: rgb("#003366"),
  gold: rgb("#B8860B"),        // warm gold for text/accents on light paper
  gold_light: rgb("#E0B44C"),  // luminous gold for dark navy surfaces
  paper: rgb("#FAFAF8"),       // warm alabaster canvas
  white: rgb("#FFFFFF"),
  matte: rgb("#F3F5F7"),
  ink: rgb("#1E242B"),
  muted: rgb("#55606E"),
  faint: rgb("#8B95A1"),
  border: rgb("#DDE1E6"),
  teal: rgb("#2C6E7F"),
  teal_pale: rgb("#EEF5F7"),
  teal_deep: rgb("#1F5462"),   // darker teal for high-contrast text emphasis
  sage: rgb("#2F7D5B"),
  sage_pale: rgb("#EEF6F2"),
  coral: rgb("#C2593F"),
  coral_pale: rgb("#FBF1EE"),
  indigo: rgb("#4E5D94"),
  indigo_pale: rgb("#F0F2F8"),
  navy_pale: rgb("#EEF3F8"),
  navy_mid: rgb("#2B5B8A"),
  cover_sub: rgb("#C7DBEE"),
  cover_muted: rgb("#9CBCD8"),
  cover_slot: rgb("#093D72"),
  cover_slot_border: rgb("#366796"),
  cover_slot_text: rgb("#9CC4DF"),
)

// Merge order lets callers override any token (sci-brain semantic keys or
// HKUST color names) via `setup-hkust(palette-overrides: (...))`.
#let make-palette(overrides: (:)) = {
  let c = hkust-colors + overrides
  (
    // --- sci-brain-slides standard palette vocabulary ---
    primary: c.navy,
    primary_light: c.cover_sub,
    secondary: c.teal,
    on_primary: c.white,
    accent: c.teal,
    accent_deep: c.teal_deep,
    ink: c.ink,
    text: c.ink,
    text_soft: c.muted,
    paper: c.paper,
    paper_bg: c.white,
    hairline: c.border,
    success: c.sage,
    warning: c.coral,
    neutral_lightest: c.white,
    neutral_dark: c.muted,
    neutral_darkest: c.ink,
  ) + overrides + c
}
