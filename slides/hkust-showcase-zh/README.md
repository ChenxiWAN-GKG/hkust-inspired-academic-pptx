# HKUST 中文示范演示文稿（Typst + Touying + sci-brain-slides）

- 包版本声明：`@preview/sci-brain-slides:0.2.0`（Touying `0.7.4`，Typst `0.15.1` 验证通过）。
- 主题模块：`../../hkust-typst/lib.typ`（`setup-hkust`，精确 `960 × 540 pt` 16:9 画布，`lang: "zh"`）。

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

## 内容概览（17 页）

完整覆盖 13 类核心 PPTX 版式与 `sci-brain-slides` 组件的中文排版效果：宽敞深蓝封面（无副标题、突出主讲人姓名、预留先进材料学域徽标位）、报告目录、自动编号深蓝章节分隔页、图文版式 A–E（含 `#pause` 分步揭示）、三栏亮点、2×2 四象限、带连接轴的流程图、经典学术三线表、`sci-brain` 卡片与比例条、总结致谢页以及全屏焦点结束页。
