#import "@preview/sci-brain-slides:0.2.0": *
#import "@preview/cetz:0.5.2": canvas, draw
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
  // 如需传统运行页脚，可显式开启：footer-style: "classic", footer-left: [香港科技大学（广州） · 先进材料学域],
)

#let sizes = deck.sizes
#let pal = deck.palette
#let (spread, twocol, hero, cards) = deck.layouts
#let (
  outline_cards, visual_a, visual_b, visual_c, visual_d, visual_e,
  three_highlights, quad_grid, process_steps, bottom_bar,
  equation_anatomy, concept_flow,
) = deck.layouts
#let (
  figbox, callout, data_table, hl, rail_pull, stat_row, stacked_bar,
  eq_term, theory_box, definition_box, theorem_box, intuition_box, takeaway_box,
) = deck.gadgets
#let cite-footer = deck.cite-footer

#show: deck.theme.with(config-info(
  title: [面向复杂服役环境的\ 高可靠先进材料预测框架],
  author: [主讲人姓名],
  institution: [先进材料学域  ·  功能枢纽  ·  香港科技大学（广州）],
  date: [学术邀请报告  ·  2026年12月],
))

// 01 深色封面（默认）：深海蓝底 + 鎏金竖条 + 先进材料学域反白徽标
#(deck.title-slide)(
  variant: "dark",
  logo: deck.amat-logo,
  kicker: [学术邀请报告],
)

// 02 浅色封面（可选双生版）：暖白纸面 + 蓝金双段竖条 + 深色先进材料学域徽标
#(deck.title-slide)(
  variant: "light",
  logo: deck.amat-logo-dark,
  kicker: [浅色封面样式  ·  可选],
  subtitle: [暖白学术纸面搭配经典蓝金双段竖条，适配高亮度报告厅投影],
)

// 03 报告目录（遵循单页 <= 4 色规范：蓝系深浅层次 + 暖金收尾）
#(deck.slide)(title: [报告目录], kicker: [报告概览])[
  #outline_cards(items: (
    ("图文与数据版式", "五类以高分辨率矢量图表为核心的学术展示版式"),
    ("理论推导与概念图解", "CeTZ 矢量机理图、公式逐项解剖与语义定理高亮块"),
    ("结构化展示与三线表", "三栏亮点、四象限分析、流程时间轴与学术三线表"),
    ("总结与未来展望", "核心结论卡片、深蓝致谢面板与全屏焦点结束页"),
  ))
]

// 04 章节分隔页 01
= 图文与数据版式
五类以图表为核心的学术版式，将高分辨率矢量图与凝练结论自然融合。

// 05 版式 A：左要点与结论 + 右图表 + 底部按需文献角标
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

// 06 版式 B：宽幅主图 + 右侧双卡片 + 底部影响栏
== 版式 B 以宽幅数据主图搭配双侧洞见卡片
#cite-footer[数据来源：多工况性能基准测试集 v3（n = 1,280）]
#visual_b(
  fig: image("../hkust-showcase/figures/hero_result.svg", width: 100%, height: 100%, fit: "contain"),
  observation: [在步长 10 处，误差较基线下降 *38%*。\ \ 全部测试折的四分位距稳定在 ±0.03 以内。],
  insight: [精度优势随预测跨度单调放大，未出现早期饱和或漂移现象。],
  bottom: [*核心意义：*在不增加推理延迟的前提下，显著提升长程预测的稳定性与可靠性。],
)

// 07 版式 C：综合机制图 + 三大核心维度
== 版式 C 通过三大维度解构综合机制示意图
#visual_c(
  fig: image("../hkust-showcase/figures/mechanism.svg", width: 100%, height: 100%, fit: "contain"),
  themes: (
    ("1. 数据覆盖域", "极端与稀疏工况的采样密度决定了可达误差下界。"),
    ("2. 物理归纳偏置", "守恒律与平滑先验共同制约模型的外推可靠范围。"),
    ("3. 算力延迟预算", "中心交集区域可在固定端侧延迟约束下稳定达成。"),
  ),
)

// 08 版式 D：全宽流程/架构图 + 底部结论栏
== 版式 D 为全宽架构示意图预留充足展示空间
#visual_d(
  fig: image("../hkust-showcase/figures/wide_pipeline.svg", width: 100%, height: 100%, fit: "contain"),
  summary: [*流程摘要：*四阶段确定性架构将特征表征与不确定度校准清晰解耦。],
)

// 09–10 版式 E：左右双图对比 + `#pause` 分步揭示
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
#align(center, text(size: sizes.caption * 0.95, fill: pal.terracotta, weight: "bold")[
  分步演示：`#pause` 原生生效 — 翻页一次即可逐步揭示底部结论。
])

// 11 章节分隔页 02
= 理论推导与概念图解
原生 CeTZ 矢量概念图、公式逐项色块解剖与语义定理高亮体系。

// 12 CeTZ 概念机理图 + 物理直觉
== 低秩谱投影将刚性模式与体相噪声几何解耦
#align(center, canvas(length: 1.03cm, {
  import draw: *

  // 阶段 1：各向异性空间
  rect((0, 0), (8.5, 5.2), radius: 0.16, fill: pal.cerulean_pale, stroke: 0.95pt + pal.cerulean)
  content((4.25, 4.65), text(size: 13pt, weight: "bold", fill: pal.cerulean)[1 · 各向异性空间 $x in RR^d$])
  group({
    translate((4.25, 2.45))
    rotate(22deg)
    circle((0, 0), radius: (2.6, 0.72), stroke: 0.95pt + pal.cerulean.lighten(25%), fill: none)
    circle((0, 0), radius: (1.75, 0.46), stroke: 1.05pt + pal.cerulean, fill: none)
    circle((0, 0), radius: (0.85, 0.22), stroke: 1.15pt + pal.navy, fill: pal.navy_pale)
    line((-2.9, 0), (2.9, 0), stroke: (paint: pal.terracotta, thickness: 1.1pt, dash: "dashed"))
  })
  content((4.25, 0.62), text(size: 11.2pt, fill: pal.muted)[刚性方向限制步长（$kappa ~ d^2$）])

  // 箭头 1 -> 2
  line((8.8, 2.6), (10.35, 2.6), stroke: 1.8pt + pal.navy, mark: (end: "stealth", fill: pal.navy))

  // 阶段 2：谱预条件算子
  rect((10.65, 0), (19.15, 5.2), radius: 0.16, fill: pal.navy_pale, stroke: 1.05pt + pal.navy)
  content((14.9, 4.65), text(size: 13pt, weight: "bold", fill: pal.navy)[2 · 谱预条件算子 $P_r^(-1)$])
  content((14.9, 3.20), text(size: 14.5pt, fill: pal.ink)[$ P_r = U_r Lambda_r U_r^top + lambda_(r+1) I_perp $])
  let heights = (1.40, 1.02, 0.66, 0.30, 0.23, 0.19, 0.17)
  for (i, bh) in heights.enumerate() {
    let bx = 12.15 + i * 0.82
    let col = if i < 3 { pal.navy } else { pal.faint.lighten(30%) }
    rect((bx, 1.02), (bx + 0.50, 1.02 + bh), fill: col, stroke: none)
  }
  content((14.9, 0.62), text(size: 11.2pt, fill: pal.muted)[精确处理前 $r$ 阶主模，体相一致正则])

  // 箭头 2 -> 3
  line((19.45, 2.6), (21.0, 2.6), stroke: 1.8pt + pal.navy, mark: (end: "stealth", fill: pal.navy))

  // 阶段 3：各向同性约化流形
  rect((21.3, 0), (29.8, 5.2), radius: 0.16, fill: pal.terracotta_pale, stroke: 0.95pt + pal.terracotta)
  content((25.55, 4.65), text(size: 13pt, weight: "bold", fill: pal.terracotta)[3 · 约化流形 $tilde(x) = P_r^(-1\/2) x$])
  group({
    translate((25.55, 2.50))
    circle((0, 0), radius: 1.42, stroke: 0.95pt + pal.terracotta.lighten(25%), fill: none)
    circle((0, 0), radius: 0.94, stroke: 1.05pt + pal.terracotta, fill: none)
    circle((0, 0), radius: 0.45, stroke: 1.15pt + pal.terracotta, fill: pal.white)
    line((-1.15, -0.62), (0.0, 0.0), stroke: 1.6pt + pal.navy, mark: (end: "stealth", fill: pal.navy))
  })
  content((25.55, 0.62), text(size: 11.2pt, fill: pal.muted)[等能面近似球形（$kappa = cal(O)(1)$）])
}))
#v(18pt)
#grid(
  columns: (1fr, 1fr),
  column-gutter: 22pt,
  intuition_box(title: [几何与物理直觉], height: 142pt)[
    常规采样器受制于曲率最陡的刚性方向；对前 $r$ 个特征子空间重标度后，能量等值面趋近各向同性球面，使演化步可直接沿慢流形推进。
  ],
  theory_box([为何低秩 $r$ 已足够], [
    经验 Hessian 谱通常按 $lambda_k ~ k^(-2)$ 迅速衰减；仅保留 $r approx 16$ 阶主模即可消除 $90%$ 以上方差，每步开销仅 $cal(O)(d r)$。
  ], kind: "cerulean", height: 142pt),
)

// 13 公式逐项解剖
== 逐项解剖预条件估计器的方差上界公式
#v(6pt)
#equation_anatomy(
  $ op("Var")[hat(theta)_N] <= #eq_term(kind: "cerulean")[$kappa(P_r^(-1) H)$] dot #eq_term(kind: "gold", pad-y: 0.50em, baseline: 34%)[$frac(sigma_0^2, N)$] + #eq_term(kind: "terracotta")[$cal(O)(N^(-3\/2))$] $,
  (
    (
      "有效条件数",
      [刻画预条件后残留的各向异性程度；当 $P_r$ 捕获前 $r$ 阶主模时，从 $cal(O)(d^2)$ 坍缩至 $cal(O)(1)$。],
      "cerulean",
    ),
    (
      "蒙特卡洛基线速率",
      [本征观测噪声 $sigma_0^2$ 与采样预算 $N$ 之比，决定了任意无偏估计器的渐近收敛下界。],
      "gold",
    ),
    (
      "高阶流形曲率余项",
      [源于非线性流形局部曲率的有限样本偏差项，在样本量 $N > 10^3$ 后迅速衰减至可忽略。],
      "terracotta",
    ),
  ),
  card-height: 186pt,
)

// 14 形式化理论块（定义 + 定理 + 工程落点）
== 在温和 Lipschitz 与谱隙条件下满足维度无关方差收缩
#grid(
  columns: (1fr, 1fr),
  column-gutter: 22pt,
  definition_box(number: "1", title: [秩-$r$ 谱预条件算子], height: 204pt)[
    给定试探态处的经验 Hessian 矩阵 $H$，定义
    $ P_r = U_r Lambda_r U_r^top + lambda_(r+1)(I - U_r U_r^top) $
    其中 $(U_r, Lambda_r)$ 为 $H$ 的前 $r$ 阶主特征对。
  ],
  theorem_box(number: "1", title: [方差收缩定理], height: 204pt)[
    若 $nabla f$ 满足 $L$-Lipschitz 条件且 $lambda_(r+1) \/ lambda_min <= c_0$，则有
    $ op("Var")[hat(theta)_N] <= frac(c_0 sigma_0^2, N) + cal(O)(N^(-3\/2)) $
    其常数完全独立于环境维度 $d$。
  ],
)
#v(14pt)
#intuition_box(title: [计算代价与工程落点], height: 136pt)[
  实际实现中无需显式求逆 $d times d$ 矩阵：借助 Woodbury 恒等式，每次作用 $P_r^(-1)$ 仅需 $cal(O)(d r)$ 线性复杂度，可直接部署于高维材料模拟与在线推理流程。
]

// 15 章节分隔页 03
= 结构化展示与总结
三栏要点、四象限分析、工艺流程图、学术三线表与 sci-brain 组件。

// 16 三栏亮点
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

// 17 四象限 2x2 网格
== 四象限网格并列呈现适用区间与研究展望
#quad_grid((
  ("适用区间", "观测噪声适中、具备多站点连续表征数据的平稳及缓变服役工况。"),
  ("失效边界", "突发性相变或瞬态断裂会打破潜空间滤波器的局部平滑假设。"),
  ("跨体系迁移", "预训练编码器仅需线性探测微调即可迁移至新材料组分与传感器。"),
  ("后续工作", "结合在线增量反馈，将覆盖率理论保证拓展至非平稳突变场景。"),
))

// 18 流程与时间线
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

// 19 经典学术三线表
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

// 20 sci-brain 原生布局与组件中文兼容展示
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
      在 `palette-overrides:` 中调整任意色值，重新编译即可同步更新全套卡片、公式与强调色。
    ], kind: "primary")
    #v(16pt)
    #callout([无缝工具链兼容], [
      `spread`、`stat_row`、`data_table`、`equation_anatomy` 与 `#pause` 均可与 `/hkust-slides` 直接协同。
    ], kind: "intuition")
    #v(18pt)
    #stat_row(
      (value: [≤ 4], label: [单页配色上限]),
      (value: [1:1], label: [PPTX 画布比例]),
    )
  ],
  ratio: (1.25fr, 1fr),
)

// 21 总结与致谢
#(deck.closing-slide)(
  takeaways: (
    ("克制统一的学术视觉", [深海蓝与青灰构成冷静骨架，暖金与赤陶聚焦关键结论，默认极简无冗余页脚。]),
    ("理论与概念表达完备", [提供深浅双封面、CeTZ 矢量机理图、公式逐项解剖及中文本地化定理块。]),
    ("PPTX 与 Typst 三端同步", [一套色板与版式规范同时驱动 PowerPoint、Typst 与 300-DPI Python 科研绘图。]),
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

// 22 结束语焦点页
#(deck.focus-slide)(kicker: [核心寄语])[
  以纯文本构建图表优先、理论清晰的学术演示，\
  兼顾克制美学与可复现研究流程。
]
