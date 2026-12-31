#import "@preview/sci-brain-slides:0.2.0": *
#import "../../hkust-typst/lib.typ": setup-hkust

// 中文示范模板：默认采用极简无页脚版式与 <= 4 色学术克制色板；
// 默认使用 macOS 预装的 Helvetica Neue + PingFang SC，也支持仓库内置品牌开源字体：
//   --font-path fonts --input font=Mulish --input cjk-font="Noto Sans SC"
#let deck = setup-hkust(
  font: sys.inputs.at("font", default: "Helvetica Neue"),
  mono-font: sys.inputs.at("mono-font", default: "Menlo"),
  cjk-font: sys.inputs.at("cjk-font", default: "PingFang SC"),
  lang: sys.inputs.at("lang", default: "zh"),
  text-size: float(sys.inputs.at("text-size", default: "20")) * 1pt,
  // 如需传统运行页脚，可显式开启：footer-style: "classic", footer-left: [单位名称 · 报告标题],
)

#let sizes = deck.sizes
#let pal = deck.palette
#let (spread, twocol, hero, cards) = deck.layouts
#let (
  outline_cards, visual_a, visual_b, visual_c, visual_d, visual_e,
  three_highlights, quad_grid, process_steps, bottom_bar, visual_slot,
  concept_flow,
) = deck.layouts
#let (
  figbox, callout, data_table, hl, rail_pull, stat_row, stacked_bar,
  theory_box, definition_box, theorem_box, intuition_box, takeaway_box,
) = deck.gadgets
#let cite-footer = deck.cite-footer

#show: deck.theme.with(config-info(
  title: [报告主标题],
  author: [主讲人姓名],
  institution: [学域 / 学院  ·  机构名称],
  date: [会议 / 报告场合  ·  日期],
))

// 01 深色封面（默认）：深海蓝底 + 鎏金竖条 + 可选先进材料学域反白徽标
#(deck.title-slide)(
  variant: "dark",
  logo: deck.amat-logo,
  kicker: [学术报告 / 研讨会],
)

// 02 浅色封面（可选双生版）：暖白纸面 + 蓝金双段竖条 + 可选深色徽标
#(deck.title-slide)(
  variant: "light",
  logo: deck.amat-logo-dark,
  kicker: [浅色封面样式  ·  可选],
  subtitle: [可选副标题：简明概括报告核心主题],
)

// 03 报告目录（遵循单页 <= 4 色规范：蓝系深浅层次 + 暖金收尾）
#(deck.slide)(title: [报告目录], kicker: [报告概览])[
  #outline_cards(items: (
    ("第一部分 · 图文版式", "五类以图表为核心的学术展示版式"),
    ("第二部分 · 概念与公式", "通用概念流程占位、统一公式字体与语义高亮块"),
    ("第三部分 · 结构与表格", "三栏亮点、四象限、流程图与经典学术三线表"),
    ("第四部分 · 总结与展望", "核心结论卡片、深蓝致谢面板与焦点结束页"),
  ))
]

// 04 章节分隔页 01
= 图文与数据版式
五类以图表为核心的学术版式，将清晰矢量图与凝练要点自然融合。

// 05 版式 A：左要点与结论 + 右图表 + 底部按需文献角标
== 版式 A 将三项观测证据汇聚为一条核心结论
#cite-footer[参考文献：作者等，期刊名（年份）。]
#visual_a(
  bullets: (
    ("核心要点 1：", "第一条简明观测，引导听众阅读右侧图表。"),
    ("核心要点 2：", "第二条要点，概括主要变化趋势或对比差异。"),
    ("核心要点 3：", "第三条要点，将图表证据回扣至核心论点。"),
  ),
  takeaway: [用一句话提炼听众看过此页后最需要记住的核心结论。],
  fig: image("../hkust-showcase/figures/hero_result.svg", width: 100%, height: 100%, fit: "contain"),
)

// 06 版式 B：宽幅主图 + 右侧双卡片 + 底部影响栏
== 版式 B 以宽幅数据主图搭配双侧洞见卡片
#cite-footer[数据来源：基准测试集 / 实验说明。]
#visual_b(
  fig: image("../hkust-showcase/figures/hero_result.svg", width: 100%, height: 100%, fit: "contain"),
  observation: [此处填写主要定量观测结果。\ \ 可补充误差范围或统计说明。],
  insight: [此处给出图表背后最关键的一条机理或趋势洞见。],
  bottom: [*核心意义：*用一句话说明上述结果对整体研究工作的意义。],
)

// 07 版式 C：综合机制图 + 三大核心维度
== 版式 C 通过三大维度解构综合机制示意图
#visual_c(
  fig: image("../hkust-showcase/figures/mechanism.svg", width: 100%, height: 100%, fit: "contain"),
  themes: (
    ("1. 维度一", "简明说明左侧图示中的第一项核心要素。"),
    ("2. 维度二", "简明说明第二项核心假设或关键变量。"),
    ("3. 维度三", "简明说明第三项约束条件或交集区域。"),
  ),
)

// 08 版式 D：全宽流程/架构图 + 底部结论栏
== 版式 D 为全宽架构示意图预留充足展示空间
#visual_d(
  fig: image("../hkust-showcase/figures/wide_pipeline.svg", width: 100%, height: 100%, fit: "contain"),
  summary: [*流程摘要：*用一句话概括上方全宽示意图或架构的核心逻辑。],
)

// 09–10 版式 E：左右双图对比 + `#pause` 分步揭示
== 版式 E 支持左右双图对照与分步结论揭示
#visual_e(
  a-label: [对照组 A],
  a-title: [对照组标题],
  a-fig: image("../hkust-showcase/figures/panel_a.svg", width: 100%, height: 100%, fit: "contain"),
  a-notes: (
    ("主要趋势：", "简明概括左图呈现的主要现象。"),
    ("直接影响：", "说明该现象带来的实际影响。"),
  ),
  b-label: [实验组 B],
  b-title: [实验组标题],
  b-fig: image("../hkust-showcase/figures/panel_b.svg", width: 100%, height: 100%, fit: "contain"),
  b-notes: (
    ("主要趋势：", "简明概括右图呈现的主要变化。"),
    ("直接影响：", "突出与左图对比后的关键改进。"),
  ),
  panel-height: 336pt,
  fig-height: 152pt,
)
#pause
#v(10pt)
#align(center, text(size: sizes.caption * 0.95, fill: pal.terracotta, weight: "bold")[
  分步演示：`#pause` 原生生效 — 翻页一次即可逐步揭示底部结论。
])

// 11 章节分隔页 02
= 概念与公式版式
纯通用概念流程占位、统一数学字体规范与语义高亮块。

// 12 通用概念流程版式（纯图框占位，不绑定具体领域图形）
== 三阶段概念流程与语义高亮块
#concept_flow(
  (
    (
      title: [1 · 阶段一],
      visual: visual_slot("示意图 / 图框占位", height: 74pt),
      body: [初始状态、输入条件或研究问题。],
      kind: "cerulean",
    ),
    (
      title: [2 · 阶段二],
      visual: visual_slot("示意图 / 图框占位", height: 74pt),
      body: [核心方法、作用机制或关键变换。],
      kind: "navy",
    ),
    (
      title: [3 · 阶段三],
      visual: visual_slot("示意图 / 图框占位", height: 74pt),
      body: [目标性质、核心输出或验证结论。],
      kind: "terracotta",
    ),
  ),
  stage-height: 196pt,
)
#v(18pt)
#grid(
  columns: (1fr, 1fr),
  column-gutter: 22pt,
  intuition_box(title: [核心直觉], height: 148pt)[
    使用暖金色高亮块，用一两句平实直观的话概括上方流程背后的核心思路。
  ],
  theory_box([关键结论], [
    使用青蓝色高亮块，提炼该流程带来的结构性或定量结果，与上方三阶段形成呼应。
  ], kind: "cerulean", height: 148pt),
)

// 13 统一公式字体与结构化理论块（纯“公式”占位）
== 统一公式字体规范与语义理论高亮块
#block(
  width: 100%,
  fill: pal.paper_bg,
  stroke: 0.85pt + pal.hairline,
  inset: (x: 24pt, y: 24pt),
  align(center + horizon, stack(
    dir: ttb,
    spacing: 10pt,
    text(size: sizes.xlarge * 1.05, fill: pal.navy)[$ "公式" $],
    text(size: sizes.chrome * 0.90, fill: pal.faint)[
      公式字体已在 `setup-hkust` 全局统一配置（`New Computer Modern Math` + 中文自动回退）
    ],
  )),
)
#v(18pt)
#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 18pt,
  definition_box(number: "1", title: [标题], height: 226pt)[
    此处简明填写核心定义、符号约定或设定。
    #v(10pt)
    #align(center, text(size: sizes.normal * 0.95, fill: pal.cerulean)[$ "公式" $])
  ],
  theorem_box(number: "1", title: [标题], height: 226pt)[
    此处陈述主要定理、命题或核心关系式。
    #v(10pt)
    #align(center, text(size: sizes.normal * 0.95, fill: pal.navy)[$ "公式" $])
  ],
  intuition_box(title: [核心直觉 / 适用范围], height: 226pt)[
    用一句平实的话解释公式背后的直观含义、物理图像或实际适用边界。
  ],
)

// 14 章节分隔页 03
= 结构化展示与总结
三栏要点、四象限分析、流程图、学术三线表与 sci-brain 组件。

// 15 三栏亮点
== 三栏结构并列展示核心要点或贡献
#three_highlights((
  ("要点 01", "第一项核心要点或贡献的简明概括。", (
    ("细节 A：", "补充指标或关键说明。"),
    ("细节 B：", "进一步简短注解。"),
  )),
  ("要点 02", "第二项核心要点或贡献的简明概括。", (
    ("细节 A：", "补充指标或关键说明。"),
    ("细节 B：", "进一步简短注解。"),
  )),
  ("要点 03", "第三项核心要点或贡献的简明概括。", (
    ("细节 A：", "补充指标或关键说明。"),
    ("细节 B：", "进一步简短注解。"),
  )),
))

// 16 四象限 2x2 网格
== 四象限网格并列呈现四个维度或问题
#quad_grid((
  ("维度 01", "第一象限内容的简明说明，例如适用场景或主要发现。"),
  ("维度 02", "第二象限内容的简明说明，例如局限性或边界条件。"),
  ("维度 03", "第三象限内容的简明说明，例如扩展性或迁移能力。"),
  ("维度 04", "第四象限内容的简明说明，例如后续计划或开放问题。"),
))

// 17 流程与时间线
== 四阶段流程清晰串联研究路线
#process_steps(
  (
    ("阶段 01", "第一阶段任务或数据准备的简短描述。"),
    ("阶段 02", "第二阶段建模、合成或计算过程的简短描述。"),
    ("阶段 03", "第三阶段测试、表征或验证环节的简短描述。"),
    ("阶段 04", "第四阶段总结、应用或落地环节的简短描述。"),
  ),
  note: [可选底部摘要栏：说明各阶段衔接关系或关键准入条件。],
)

// 18 经典学术三线表
== 紧凑三线表突出关键定量指标对比
#v(6pt)
#data_table(
  ("方法", "指标 A ↓", "指标 B", "指标 C", "说明"),
  ("基线方法", "0.42", "8.4", "12", "对照基准"),
  ("对比方法", "0.36", "41.0", "60", "常规对比"),
  ("本文方法", "0.26", "8.6", "12", "高亮推荐行"),
  ("消融对照", "0.33", "8.5", "12", "消融实验"),
  highlight: (2,),
)
#v(18pt)
#bottom_bar(text(size: sizes.caption * 0.90, fill: pal.text_soft)[
  注：展示趋势变化时优先使用图表（版式 A–E），仅在需要精确数值对比时使用紧凑三线表。
], accent: pal.hairline, fill: pal.matte, height: 52pt)

// 19 sci-brain 原生布局与组件中文兼容展示
== sci-brain 原生布局与组件自动适配中文风格
#spread(
  [
    #callout([核心定义], [
      幻灯片主题由*统一色板*、*字号阶梯*与*页眉页脚版式*组成，所有 sci-brain 组件均自动读取 `deck.palette`。
    ], kind: "info")
    #v(16pt)
    #rail_pull[一套克制色板统一图表、公式、卡片与标题。]
    #v(18pt)
    #stacked_bar(
      [典型单页视觉面积分配],
      (label: [核心图表], pct: 58, color: pal.navy),
      (label: [结构要点], pct: 28, color: pal.cerulean),
      (label: [提炼结论], pct: 14, color: pal.terracotta),
      height: 22pt,
    )
  ],
  [
    #callout([严格 ≤ 4 色规范], [
      在 `palette-overrides:` 中调整任意色值，重新编译即可同步更新全套卡片与强调色。
    ], kind: "primary")
    #v(16pt)
    #callout([无缝工具链兼容], [
      `spread`、`stat_row`、`data_table`、`concept_flow` 与 `#pause` 均可与 `/hkust-slides` 直接协同。
    ], kind: "intuition")
    #v(18pt)
    #stat_row(
      (value: [≤ 4], label: [单页配色上限]),
      (value: [1:1], label: [PPTX 画布比例]),
    )
  ],
  ratio: (1.25fr, 1fr),
)

// 20 总结与致谢
#(deck.closing-slide)(
  takeaways: (
    ("核心结论 01", [用一句话概括听众最需要记住的首要研究结论。]),
    ("核心结论 02", [用一句话提炼方法学或理论层面的核心贡献。]),
    ("核心结论 03", [用一句话展望后续工作、应用场景或开源资源。]),
  ),
  contact: [
    主讲人姓名 \
    学域 / 学院 · 机构名称 \
    email\@institution.edu \
    \
    *致谢* \
    课题组成员 · 资助项目
  ],
)

// 21 结束语焦点页
#(deck.focus-slide)(kicker: [核心寄语])[
  此处放置一句凝练有力的结束语或核心展望。
]
