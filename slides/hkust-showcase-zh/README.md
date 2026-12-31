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

## 内容概览（21 页）

完整展示统一后的双端学术模板体系（全部采用纯通用占位文本，零特定领域绑定）：深海蓝默认封面与暖白浅色封面（分别适配先进材料学域反白/深色徽标）、克制色系报告目录、自动编号深蓝章节页、图文版式 A–E（含 `#pause` 分步揭示）、纯图框占位的三阶段概念流程页、统一公式字体规范与定义/定理/直觉高亮块、三栏亮点、四象限、流程时间轴、经典三线表、`sci-brain` 组件、总结致谢页以及全屏焦点结束页。
