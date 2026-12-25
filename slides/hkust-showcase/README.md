# HKUST Showcase Deck (Typst + Touying + sci-brain-slides)

- Resolved package specifier on line 1 of `main.typ`: `@preview/sci-brain-slides:0.2.0`
  (Touying `0.7.4`; initialized with `typst init @preview/sci-brain-slides slides/hkust-showcase`
  on Typst `0.15.1`).
- House theme module: `../../hkust-typst/lib.typ` (`setup-hkust`). Full parameter and
  layout reference: [`../../hkust-typst/README.md`](../../hkust-typst/README.md).

## Build (from the repository root)

```sh
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20
```

Live preview:

```sh
typst watch slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20
```

Chinese / bilingual mode (uses Typst font-array fallback via `cjk-font`):

```sh
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20 --input cjk-font="PingFang SC" --input lang=zh
```

Brand-exact bundled fonts (`Mulish` + `Noto Sans SC`, stored in `../../fonts/`):

```sh
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --font-path fonts --input text-size=20 \
  --input font=Mulish --input cjk-font="Noto Sans SC" --input lang=zh
```

Cross-platform font override (if `Helvetica Neue` / `Menlo` are unavailable):

```sh
typst compile slides/hkust-showcase/main.typ slides/hkust-showcase/main.pdf \
  --root . --input text-size=20 --input font=Arial --input mono-font="DejaVu Sans Mono"
```

## Contents of `main.pdf`

18 rendered pages mirroring the 13 PPTX slides in `previews/`:
navy cover, contents cards, automatic navy section dividers, Visual Layouts A–E
(Layout E includes a `#pause` reveal, so it spans 2 pages), three-column highlights,
2×2 grid, process timeline, compact `data_table`, a native sci-brain `spread` +
`callout` + `rail_pull` + `hl` composition, closing summary/thank-you slide, and a
navy focus statement slide. Sample SVG figures in `figures/` were generated with
`scripts/matplotlib_theme.py`.
