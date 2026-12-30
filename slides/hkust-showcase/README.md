# HKUST Showcase Deck (Typst + Touying + sci-brain-slides)

- Resolved package specifier on line 1 of `main.typ`: `@preview/sci-brain-slides:0.2.0`
  (Touying `0.7.4`; verified on Typst `0.15.1`).
- House theme module: `../../hkust-typst/lib.typ` (`setup-hkust`, exact `960 × 540 pt`
  1:1 PPTX canvas). Full reference: [`../../hkust-typst/README.md`](../../hkust-typst/README.md).

## Build (from the repository root)

```sh
# Standard build (Helvetica Neue + Menlo)
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20

# Live preview
typst watch slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20

# Brand-exact bundled fonts (Mulish + Noto Sans SC)
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --font-path fonts --input text-size=20 \
  --input font=Mulish --input cjk-font="Noto Sans SC" --input lang=zh

# Cross-platform system fonts
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20 --input font=Arial --input mono-font="DejaVu Sans Mono"
```

## Contents of `main.pdf`

17 rendered pages (`960 × 540 pt`) faithfully matching the 13 PPTX slides in `previews/`:
navy cover, contents cards (no redundant section break beforehand), automatic navy
section dividers with subtitles, Visual Layouts A–E (Layout E includes a `#pause` reveal
spanning 2 pages), three-column highlights, 2×2 grid, process timeline with connector
rail, classic three-line booktabs `data_table`, a native sci-brain `spread` + `callout` +
`rail_pull` + `stacked_bar` + `hl` composition, closing summary/thank-you slide, and a
navy focus statement slide. Sample SVG figures in `figures/` were generated with
`scripts/matplotlib_theme.py`.
