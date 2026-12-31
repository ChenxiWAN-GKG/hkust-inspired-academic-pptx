#import "@preview/sci-brain-slides:0.2.0": *
#import "../../hkust-typst/lib.typ": setup-hkust

// 中文学术演示模板（严格 <= 4 色、默认极简无页脚、纯通用占位风格）。
// 默认使用 macOS 预装的 Helvetica Neue + PingFang SC，也支持仓库内置品牌开源字体：
//   --font-path fonts --input font=Mulish --input cjk-font="Noto Sans SC"
#let deck = setup-hkust(
  font: sys.inputs.at("font", default: "Helvetica Neue"),
  mono-font: sys.inputs.at("mono-font", default: "Menlo"),
  cjk-font: sys.inputs.at("cjk-font", default: "PingFang SC"),
  lang: sys.inputs.at("lang", default: "zh"),
  text-size: float(sys.inputs.at("text-size", default: "20")) * 1pt,
  // 如需传统运行页脚，可显式开启：footer-style: "classic", footer-left: [演示标题 · 单位名称],
)

#let sizes = deck.sizes
#let pal = deck.palette
#let (spread, twocol, hero, cards) = deck.layouts
#let (
  outline_cards, visual_a, visual_b, visual_c, visual_d, visual_e,
  three_highlights, quad_grid, process_steps, bottom_bar, visual_slot,
  figure_frame, concept_flow,
) = deck.layouts
#let (
  figbox, callout, data_table, hl, rail_pull, stat_row, stacked_bar,
  theory_box, definition_box, theorem_box, intuition_box, takeaway_box,
) = deck.gadgets
#let cite-footer = deck.cite-footer

#show: deck.theme.with(config-info(
  title: [演示文稿主标题],
  subtitle: [可选副标题：简明介绍研究主题或核心贡献],
  author: [主讲人姓名],
  institution: [学域 / 学院  ·  机构名称],
  date: [地点  ·  年月],
))

// 01 深色封面 — 深海蓝 + 鎏金竖条 + 可选先进材料学域反白徽标（或 logo: none）
#(deck.title-slide)(
  variant: "dark",
  logo: deck.amat-logo,
  kicker: [机构名称  ·  学术会议 / 研讨会],
)

// 02 浅色封面 — 暖白纸面 + 蓝金双段竖条 + 可选深色徽标
#(deck.title-slide)(
  variant: "light",
  logo: deck.amat-logo-dark,
  kicker: [机构名称  ·  学术会议 / 研讨会],
)

// 03 报告目录
#(deck.slide)(title: [报告目录], kicker: [报告概览])[
  #outline_cards(items: (
    ("研究背景与动机", "研究语境、核心科学问题与主要目标"),
    ("方法与理论框架", "研究思路、实验设计或理论基础"),
    ("核心结果与分析", "主要发现、定量对比与深入讨论"),
    ("总结与未来展望", "研究意义、局限性与后续方向"),
  ))
]

// 04 章节分隔页
= 图文版式
用一句简洁过渡语引出本章节的核心问题。

// 05 图文版式 A — 左文右图（标准叙事页，与 PPTX 1:1 对齐）
== 左文右图（标准叙事页）
#cite-footer[参考文献：作者等，期刊名，年份，卷，页码。]
#visual_a(
  bullets: (
    ("要点一：", "简明观测，引导听众解读右侧图表。"),
    ("要点二：", "支撑证据、作用机制或定量指标。"),
    ("要点三：", "更广语境或与已有工作的对比。"),
  ),
  takeaway: [用一句清晰的话总结听众看过本页后应记住的核心结论。],
  fig: visual_slot("图表 / 插图 / 图像占位\n（替换为 image(...) 或 CeTZ 矢量图）"),
)

// 06 图文版式 B — 宽幅数据主图 + 双侧卡片 + 底部结论栏
== 宽幅数据主图 + 双侧洞见卡片 + 底部结论栏
#cite-footer[数据来源：数据集 / 方法出处（可选）]
#visual_b(
  fig: visual_slot("宽幅数据主图 / 多子图\n（约 2 : 1 比例，300 DPI SVG 或 PNG）"),
  observation: [提炼图中最关键的定量观测结果。\ \ 可注明误差棒、区间或样本规模。],
  insight: [突出该图揭示的最出人意料或最具决定性的核心洞见。],
  bottom: [*核心意义：*用一句凝练的话将上方图表转化为更广泛的研究意义。],
)

// 07 图文版式 C — 综合示意图 + 三大维度解构
== 综合示意图（韦恩图 / 机理图 / 关系图）+ 三维解构
#visual_c(
  fig: visual_slot("综合示意图 · 韦恩图 · 机理图\n（约 1.65 : 1 比例，300 DPI SVG 或 CeTZ）"),
  themes: (
    ("1. 维度一", "用 2–3 行简明阐释左侧图示中的第一块核心区域或机制。"),
    ("2. 维度二", "用 2–3 行简明阐释第二类分组、差异或相互作用。"),
    ("3. 维度三", "用 2–3 行简明阐释第三项科学或实际约束维度。"),
  ),
)

// 08 图文版式 D — 全宽大图、谱图或公式推导
== 全宽大图、架构示意图或推导画布
#visual_d(
  fig: visual_slot("全宽视觉画布 · 谱图 · 架构图 · 推导过程\n（替换为宽幅矢量图或公式推导）"),
  summary: [*图注摘要：*用一句简洁的话概括上方全宽图示的核心结论。],
)

// 09–10 图文版式 E — 左右双图对比 + `#pause` 分步揭示
== 左右双图对比（图 A vs. 图 B）
#visual_e(
  a-label: [面板 A],
  a-title: [第一组图表或情形],
  a-fig: visual_slot("图表 / 曲线 A（约 2.3 : 1）"),
  a-notes: (
    ("主要趋势：", "概括面板 A 呈现的首要定量现象。"),
    ("核心启示：", "直接结论或基线对照说明。"),
  ),
  b-label: [面板 B],
  b-title: [第二组图表或情形],
  b-fig: visual_slot("图表 / 曲线 B（约 2.3 : 1）"),
  b-notes: (
    ("主要趋势：", "与面板 A 形成直接视觉对比的变化特征。"),
    ("核心启示：", "阐明变化原因及其关键意义。"),
  ),
  panel-height: 336pt,
  fig-height: 152pt,
)
#pause
#v(10pt)
#align(center, text(size: sizes.caption * 0.95, fill: pal.terracotta, weight: "bold")[
  分步揭示：使用 `#pause` 可在下一次翻页时再展示此总结语。
])

// 11 章节分隔页 02
= 理论与结构版式
概念机理图槽、核心方程展示框架、结构化卡片与经典学术三线表。

// 12 概念机制与直觉示意（统一深海蓝框架 + 暖金与森林绿高亮块）
== 概念机制与直觉示意
#concept_flow(
  (
    (
      title: [01 · 阶段一],
      visual: visual_slot("示意图 / 图框占位\n（CeTZ 或插图）", height: 74pt),
      body: [简述初始状态、输入条件或研究设定。],
    ),
    (
      title: [02 · 阶段二],
      visual: visual_slot("示意图 / 图框占位\n（CeTZ 或插图）", height: 74pt),
      body: [简述核心作用机制、耦合或变换步骤。],
    ),
    (
      title: [03 · 阶段三],
      visual: visual_slot("示意图 / 图框占位\n（CeTZ 或插图）", height: 74pt),
      body: [简述最终呈现的目标性质或输出结果。],
    ),
  ),
  stage-height: 196pt,
)
#v(18pt)
#grid(
  columns: (1fr, 1fr),
  column-gutter: 22pt,
  intuition_box(title: [物理 / 概念直觉], height: 148pt)[
    用一句简明的话概括上方示意图背后的物理图像或方法直觉。
  ],
  theory_box([关键推论], [
    用一句简明的话总结该机制直接带来的定量或结构性结果。
  ], kind: "sage", height: 148pt),
)

// 13 核心方程与理论框架
== 核心方程与理论框架
#figure_frame(
  visual_slot("核心方程  ·  关键表达式  ·  公式推导\n（全局已配置数学字体 New Computer Modern Math，可直接替换为 $ ... $）"),
  height: 126pt,
  inset: 14pt,
)
#v(16pt)
#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 18pt,
  definition_box(number: "01", title: [核心定义], height: 212pt)[
    简明陈述核心研究对象、符号约定或问题设定。
  ],
  theorem_box(number: "01", title: [主要结论或保证], height: 212pt)[
    简明陈述关键理论命题、恒等式、标度律或成立边界。
  ],
  intuition_box(title: [物理意义与适用范围], height: 212pt)[
    用一句清晰的话解释结论成立的直观原因及假设适用区间。
  ],
)

// 14 三栏要点
== 三栏要点展示
#three_highlights((
  ("要点一标题", "用一句简短导语引出该主题、指标或核心贡献。", (
    ("细节 A：", "简明支撑事实或实验证据。"),
    ("细节 B：", "关键定量结果或实用结论。"),
  )),
  ("要点二标题", "用一句简短导语引出该主题、指标或核心贡献。", (
    ("细节 A：", "简明支撑事实或实验证据。"),
    ("细节 B：", "关键定量结果或实用结论。"),
  )),
  ("要点三标题", "用一句简短导语引出该主题、指标或核心贡献。", (
    ("细节 A：", "简明支撑事实或实验证据。"),
    ("细节 B：", "关键定量结果或实用结论。"),
  )),
))

// 15 四象限网格 (2x2)
== 四象限网格
#quad_grid((
  ("主题一", "用 2–3 行简明概括一项关键发现、子课题、挑战或开放问题。"),
  ("主题二", "用 2–3 行简明描述，保持四个象限的视觉信息密度均衡。"),
  ("主题三", "用 2–3 行简明描述；任一象限也可嵌入紧凑子图。"),
  ("主题四", "用 2–3 行简明描述，适用于实验结论、假设或讨论要点。"),
))

// 16 流程与时间线
== 流程与时间线
#process_steps(
  (
    ("阶段一", "简述起始阶段、输入条件或首个里程碑。"),
    ("阶段二", "简述第二阶段或核心建模与实验步骤。"),
    ("阶段三", "简述第三阶段或系统评估与验证环节。"),
    ("阶段四", "简述最终阶段或研究成果产出。"),
  ),
  note: [可选总结说明：概述整体推进逻辑、阶段依赖关系或时间规划。],
)

// 17 紧凑三线表（谨慎使用）
== 紧凑三线表（仅在需要精确数值时使用）
#v(6pt)
#data_table(
  ("类别", "指标 A", "指标 B", "指标 C", "说明"),
  ("条目 1", "数值", "数值", "数值", "简短注释"),
  ("条目 2", "数值", "数值", "数值", "简短注释"),
  ("条目 3（高亮）", "数值", "数值", "数值", "关键结果"),
  ("条目 4", "数值", "数值", "数值", "简短注释"),
  highlight: (2,),
)
#v(18pt)
#bottom_bar(text(size: sizes.caption * 0.90, fill: pal.text_soft)[
  注：展示趋势变化时优先使用图表（版式 A–E），仅在需要精确数值对比时使用紧凑三线表。
], accent: pal.hairline, fill: pal.matte, height: 52pt)

// 18 sci-brain 原生布局与组件中文兼容展示
== sci-brain 原生布局与组件自动适配中文风格
#spread(
  [
    #callout([核心定义], [
      幻灯片主题由*统一色板*、*字号阶梯*与*页眉页脚版式*组成，所有 sci-brain 组件均自动读取 `deck.palette`。
    ], kind: "info")
    #v(16pt)
    #rail_pull[一套色板统一图表、公式、卡片与标题。]
    #v(18pt)
    #stacked_bar(
      [典型单页视觉面积分配],
      (label: [核心图表], pct: 58, color: pal.navy),
      (label: [结构要点], pct: 28, color: pal.sage),
      (label: [提炼结论], pct: 14, color: pal.terracotta),
      height: 22pt,
    )
  ],
  [
    #callout([统一与区分并重], [
      同级结构页统一使用深蓝与暖金；需要语义区分时以森林绿、学术紫、青蓝与赤陶清晰分层。
    ], kind: "primary")
    #v(16pt)
    #callout([无缝工具链兼容], [
      `spread`、`stat_row`、`data_table`、`theorem` 与 `#pause` 均可与 `/hkust-slides` 直接协同。
    ], kind: "success")
    #v(18pt)
    #stat_row(
      (value: [≤ 4], label: [单页配色上限]),
      (value: [1:1], label: [PPTX 画布比例]),
    )
  ],
  ratio: (1.25fr, 1fr),
)

// 19 总结与核心结论
#(deck.closing-slide)(
  takeaways: (
    ("核心结论一", [用一句简洁的话突出最首要的研究结果或核心信息。]),
    ("核心结论二", [用一句简洁的话突出关键洞见或方法贡献。]),
    ("核心结论三", [用一句简洁的话指向后续影响、开放问题或下一步工作。]),
  ),
  contact: [
    主讲人姓名 \
    学域 / 学院 · 机构名称 \
    email\@institution.edu \
    \
    *致谢* \
    合作者 · 资助项目
  ],
)

// 19 结束语焦点页
#(deck.focus-slide)(kicker: [结束语])[
  此处放置一句凝练有力的收束语或供现场讨论的核心问题。
]
