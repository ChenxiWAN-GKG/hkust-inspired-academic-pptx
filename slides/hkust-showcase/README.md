# HKUST Showcase Deck (Typst + Touying + sci-brain-slides)

- Resolved package specifier on line 1 of `main.typ`: `@preview/sci-brain-slides:0.2.0`
  (Touying `0.7.4`, CeTZ `0.5.2`; verified on Typst `0.15.1`).
- House theme module: `../../hkust-typst/lib.typ` (`setup-hkust`, exact `960 × 540 pt`
  1:1 PPTX canvas, minimal clutter-free footer by default, strict ≤ 4-color Editorial Academic Triad).
  Full reference: [`../../hkust-typst/README.md`](../../hkust-typst/README.md).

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

20 rendered pages (`960 × 540 pt`) matching the unified 16-slide PPTX template 1:1 in clean,
domain-agnostic placeholder style: Dark & Light covers (with optional HKUST(GZ) AMAT reversed/dark
logos), unified Navy + Gold contents cards, navy section dividers, Visual Layouts A–E with
single-slot matte placeholders (Layout E includes a `#pause` reveal), Conceptual Mechanism &
Intuition, Governing Equation & Formal Theory (`New Computer Modern Math` + CJK fallback),
Three-Column Highlights, Four-Part Grid, Process & Timeline, Compact Data Table, native
`sci-brain-slides` compatibility (`spread`, `callout`, `rail_pull`, `stacked_bar`, `stat_row`),
Summary & Takeaways, and a navy Focus Statement slide.
