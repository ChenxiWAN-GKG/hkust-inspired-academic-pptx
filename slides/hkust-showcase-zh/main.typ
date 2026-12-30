#import "@preview/sci-brain-slides:0.2.0": *
#import "../../hkust-typst/lib.typ": setup-hkust

// 中文示范模板：默认使用 macOS 预装的 Helvetica Neue + PingFang SC；
// 也支持品牌开源字体组合：
//   --font-path fonts --input font=Mulish --input cjk-font="Noto Sans SC"
#let deck = setup-hkust(
  font: sys.inputs.at("font", default: "Helvetica Neue"),
  mono-font: sys.inputs.at("mono-font", default: "Menlo"),
  cjk-font: sys.inputs.at("cjk-font", default: "PingFang SC"),
  lang: sys.inputs.at("lang", default: "zh"),
  text-size: float(sys.inputs.at("text-size", default: "20")) * 1pt,
  footer-left: [香港科技大学（广州）  ·  先进材料学域],
)

#let sizes = deck.sizes
#let pal = deck.palette
#let (spread, twocol, hero, cards) = deck.layouts
#let (
  outline_cards, visual_a, visual_b, visual_c, visual_d, visual_e,
  three_highlights, quad_grid, process_steps, bottom_bar,
) = deck.layouts
#let (figbox, callout, data_table, hl, rail_pull, stat_row, stacked_bar) = deck.gadgets
#let cite-footer = deck.cite-footer

#show: deck.theme.with(config-info(
  title: [面向复杂服役环境的\ 高可靠先进材料预测框架],
  author: [主讲人姓名],
  institution: [先进材料学域  ·  功能枢纽  ·  香港科技大学（广州）],
  date: [学术邀请报告  ·  2026年12月],
))

// 01 封面：简洁宽敞的深海蓝封面（默认无副标题、无右侧配图、放大主讲人姓名），
// 左上角内置香港科技大学（广州）先进材料学域反白徽标。
#(deck.title-slide)(
  logo: deck.amat-logo,
  kicker: [学术邀请报告],
)

// 02 目录（使用 deck.slide，避免目录前出现多余的深蓝章节过渡页）
#(deck.slide)(title: [报告目录], kicker: [报告概览])[
  #outline_cards(items: (
    ("研究背景与科学问题", "极端服役条件下的长程性能退化预测挑战", pal.teal),
    ("方法框架与模型设计", "物理先验约束的潜空间滤波与不确定度估计", pal.indigo),
    ("核心实验与表征结果", "多体系误差对比、机制解耦与消融验证", pal.coral),
    ("总结与未来展望", "适用边界、跨体系迁移能力与工程落地路径", pal.sage),
  ))
]

// 03 章节分隔页 01
= 图文与数据版式
五类以图表为核心的学术版式，将高分辨率矢量图与凝练结论自然融合。

// 04 版式 A：左要点与结论 + 右图表 + 页脚文献引用
== 版式 A 将三项观测证据汇聚为一条核心结论
#cite-footer[参考文献：Author et al., Nature Materials 2025, 24, 412–419.]
#visual_a(
  bullets: (
    ("多组重复验证：", "每条误差曲线均基于 20 组独立随机种子统计平均。"),
    ("长程误差收敛：", "随预测步长增加，归一化误差相对基线持续扩大优势。"),
    ("零额外推理成本：", "单次前向推理延迟与标准基线模型几乎保持一致。"),
  ),
  takeaway: [所提估计器无需重新训练，即可在长程预测区间将误差降低近半。],
  fig: image("../hkust-showcase/figures/hero_result.svg", width: 100%, height: 100%, fit: "contain"),
)

// 05 版式 B：宽幅主图 + 右侧双卡片 + 底部影响栏
== 版式 B 以宽幅数据主图搭配双侧洞见卡片
#cite-footer[数据来源：多工况性能基准测试集 v3（n = 1,280）]
#visual_b(
  fig: image("../hkust-showcase/figures/hero_result.svg", width: 100%, height: 100%, fit: "contain"),
  observation: [在步长 10 处，误差较基线下降 *38%*。\ \ 全部测试折的四分位距稳定在 ±0.03 以内。],
  insight: [精度优势随预测跨度单调放大，未出现早期饱和或漂移现象。],
  bottom: [*核心意义：*在不增加推理延迟的前提下，显著提升长程预测的稳定性与可靠性。],
)

// 06 版式 C：综合机制图 + 三大核心维度
== 版式 C 通过三大维度解构综合机制示意图
#visual_c(
  fig: image("../hkust-showcase/figures/mechanism.svg", width: 100%, height: 100%, fit: "contain"),
  themes: (
    ("1. 数据覆盖域", "极端与稀疏工况的采样密度决定了可达误差下界。"),
    ("2. 物理归纳偏置", "守恒律与平滑先验共同制约模型的外推可靠范围。"),
    ("3. 算力延迟预算", "中心交集区域可在固定端侧延迟约束下稳定达成。"),
  ),
)

// 07 版式 D：全宽流程/架构图 + 底部结论栏
== 版式 D 为全宽架构示意图预留充足展示空间
#visual_d(
  fig: image("../hkust-showcase/figures/wide_pipeline.svg", width: 100%, height: 100%, fit: "contain"),
  summary: [*流程摘要：*四阶段确定性架构将特征表征与不确定度校准清晰解耦。],
)

// 08–09 版式 E：左右双图对比 + `#pause` 分步揭示
== 版式 E 支持左右双图对照与分步结论揭示
#visual_e(
  a-label: [对照组 A],
  a-title: [未校准演化轨迹],
  a-fig: image("../hkust-showcase/figures/panel_a.svg", width: 100%, height: 100%, fit: "contain"),
  a-notes: (
    ("主要趋势：", "各条演化轨迹在峰值附近呈现较宽发散带。"),
    ("直接影响：", "预测方差随时间累积，置信区间过宽。"),
  ),
  b-label: [实验组 B],
  b-title: [潜空间校准后轨迹],
  b-fig: image("../hkust-showcase/figures/panel_b.svg", width: 100%, height: 100%, fit: "contain"),
  b-notes: (
    ("主要趋势：", "全部轨迹紧密收敛于真实均值曲线附近。"),
    ("直接影响：", "校准后轨迹方差降低约四倍，分布更锐利。"),
  ),
  panel-height: 336pt,
  fig-height: 152pt,
)
#pause
#v(10pt)
#align(center, text(size: sizes.caption * 0.95, fill: pal.coral, weight: "bold")[
  分步演示：`#pause` 原生生效 — 翻页一次即可逐步揭示底部结论。
])

// 10 章节分隔页 02
= 结构化展示与总结
三栏要点、四象限分析、工艺流程图、学术三线表与 sci-brain 组件。

// 11 三栏亮点
== 三项核心贡献围绕同一设计原则展开
#three_highlights((
  ("精准校准", "在分布偏移条件下仍保持锐利且可靠的不确定度估计。", (
    ("量化指标：", "校准误差控制在 3% 以内。"),
    ("标注成本：", "无需目标域额外真值标签。"),
  )),
  ("长程鲁棒", "面对测量噪声与数据缺失时性能退化平滑可控。", (
    ("抗噪能力：", "可承受 2× 传感器噪声扰动。"),
    ("参数复用：", "全程共享同一套冻结权重。"),
  )),
  ("高效推理", "端到端计算开销基本等同于单次标准前向传播。", (
    ("耗时对比：", "仅 1.02× 基线挂钟运行时间。"),
    ("部署门槛：", "单张常规 GPU 即可实时运行。"),
  )),
))

// 12 四象限 2x2 网格
== 四象限网格并列呈现适用区间与研究展望
#quad_grid((
  ("适用区间", "观测噪声适中、具备多站点连续表征数据的平稳及缓变服役工况。"),
  ("失效边界", "突发性相变或瞬态断裂会打破潜空间滤波器的局部平滑假设。"),
  ("跨体系迁移", "预训练编码器仅需线性探测微调即可迁移至新材料组分与传感器。"),
  ("后续工作", "结合在线增量反馈，将覆盖率理论保证拓展至非平稳突变场景。"),
))

// 13 流程与时间线
== 四阶段研发流程打通从表征到部署的闭环
#process_steps(
  (
    ("样品与数据", "汇总多批次表征曲线并执行自动化质量校验与清洗。"),
    ("联合建模", "在训练折上联合优化特征编码器与潜空间滤波器。"),
    ("极限评估", "在留出材料体系与偏移工况下开展压力测试。"),
    ("冻结部署", "锁定模型权重并按周监测线上校准漂移指标。"),
  ),
  note: [每个阶段均设置明确准入门槛，数据集快照、配置文件与随机种子统一版本归档。],
)

// 14 经典学术三线表
== 紧凑三线表突出关键定量指标对比
#v(6pt)
#data_table(
  ("方法", "RMSE ↓", "推理耗时", "参数量", "说明"),
  ("基线模型", "0.42", "8.4 ms", "12 M", "标准对照"),
  ("深度集成", "0.36", "41.0 ms", "60 M", "5× 算力开销"),
  ("本文方法", "0.26", "8.6 ms", "12 M", "综合最优"),
  ("消融模型", "0.33", "8.5 ms", "12 M", "移除潜空间滤波"),
  highlight: (2,),
)
#v(18pt)
#bottom_bar(text(size: sizes.caption * 0.90, fill: pal.text_soft)[
  注：展示趋势变化时优先使用图表（版式 A–E），仅在需要精确数值对比时使用紧凑三线表。
], accent: pal.hairline, fill: pal.matte, height: 52pt)

// 15 sci-brain 原生布局与组件中文兼容展示
== sci-brain 原生布局与组件自动适配中文风格
#spread(
  [
    #callout([核心定义], [
      幻灯片主题由*统一色板*、*字号阶梯*与*页眉页脚版式*组成，所有 sci-brain 组件均自动读取 `deck.palette`。
    ], kind: "info")
    #v(16pt)
    #rail_pull[一套色板统一图表、卡片、三线表与标题。]
    #v(18pt)
    #stacked_bar(
      [典型单页视觉面积分配],
      (label: [核心图表], pct: 58, color: pal.teal),
      (label: [结构要点], pct: 28, color: pal.indigo),
      (label: [提炼结论], pct: 14, color: pal.coral),
    )
  ],
  [
    #callout([灵活定制], [
      在 `palette-overrides:` 中调整任意色值，重新编译即可同步更新全套卡片与强调色。
    ], kind: "primary")
    #v(16pt)
    #callout([无缝兼容], [
      `spread`、`twocol`、`stat_row`、`theorem`、`data_table` 与 `#pause` 均可与 `/write-slides` 直接协同。
    ], kind: "success")
    #v(16pt)
    #align(center, hl[HKUST 深蓝 #pal.navy.to-hex()])
  ],
  ratio: (1.25fr, 1fr),
)

// 16 总结与致谢
#(deck.closing-slide)(
  takeaways: (
    ("高度一致的校风视觉", [深海蓝与鎏金锚定结构层次，暖白纸面与低饱和学术色突出图表信息。]),
    ("中文排版细节优化", [自动调整中文行距、全角冒号间距与默认中文标签，杜绝伪斜体与溢出。]),
    ("完整工具链协同", [全面兼容 `/write-slides`、`/hkust-slides` 技能及 `sci-brain-slides` 组件库。]),
  ),
  contact: [
    主讲人姓名 \
    先进材料学域 · 功能枢纽 \
    香港科技大学（广州） \
    email\@hkust-gz.edu.cn \
    \
    *致谢* \
    课题组成员 · 资助项目
  ],
)

// 17 结束语焦点页
#(deck.focus-slide)(kicker: [核心寄语])[
  以纯文本构建图表优先的中文学术演示，\
  兼顾优雅排版与可复现研究流程。
]
