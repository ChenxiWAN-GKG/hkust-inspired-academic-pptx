# HKUST 中文示范演示文稿（Typst + Touying + sci-brain-slides）

- 包版本声明：`@preview/sci-brain-slides:0.2.0`（Touying `0.7.4`、CeTZ `0.5.2`，Typst `0.15.1` 验证通过）。
- 主题模块：`../../hkust-typst/lib.typ`（`setup-hkust`，精确 `960 × 540 pt` 16:9 画布，`lang: "zh"`，默认极简无页脚与严格 ≤ 4 色学术克制色板）。

## 编译命令（在仓库根目录执行）

```sh
# macOS 系统字体（Helvetica Neue + PingFang SC，默认）
typst compile slides/hkust-showcase-zh/main.typ slides/hkust-showcase-zh/main.pdf \
  --root . --input text-size=20

# 品牌开源字体（仓库内置 Mulish + 思源黑体 Noto Sans SC，跨平台通用）
typst compile slides/hkust-showcase-zh/main.typ slides/hkust-showcase-zh/main.pdf \
  --root . --font-path fonts --input text-size=20 \
  --input font=Mulish --input cjk-font="Noto Sans SC" --input lang=zh

# 实时预览
typst watch slides/hkust-showcase-zh/main.typ slides/hkust-showcase-zh/main.pdf \
  --root . --input text-size=20
```

## 内容概览（20 页）

与 16 页 PPTX 模板 1:1 对齐的纯通用占位版中文学术演示模板：深浅双封面（适配可选先进材料学域反白/深色徽标）、统一深蓝+暖金目录、深蓝章节分隔页、纯灰底图槽占位的图文版式 A–E（含 `#pause` 分步揭示）、概念机制与直觉示意、核心方程与理论框架（统一数学字体，森林绿/深蓝/暖金清晰区分）、三栏要点、四象限网格、流程时间线、紧凑三线表、`sci-brain` 原生组件中文兼容展示、总结与致谢页以及焦点结束页。
