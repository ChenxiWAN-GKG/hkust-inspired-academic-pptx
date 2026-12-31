#!/usr/bin/env python3
"""Generate clean, publication-grade demo scientific figures for README previews & Typst demo.

Outputs both 300-DPI PNG (for PPTX demo/previews) and crisp vector SVG (for Typst)
into assets/demo-figures/.
"""

from pathlib import Path
import sys

import matplotlib.pyplot as plt
import matplotlib.colors as mcolors
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from scripts.matplotlib_theme import PALETTE, apply_theme

OUT_DIR = Path(__file__).resolve().parent.parent / "assets" / "demo-figures"


def save_both(fig: plt.Figure, stem: str) -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    fig.savefig(OUT_DIR / f"{stem}.png", dpi=300)
    fig.savefig(OUT_DIR / f"{stem}.svg")
    plt.close(fig)


def make_convergence_plot() -> None:
    """Figure 1: Log-log scaling convergence with 1-sigma bands & direct curve labels."""
    rng = np.random.default_rng(42)
    n = np.geomspace(1e2, 1e5, 22)

    y_base = 1.6 * (n ** -0.42) * (1 + 0.04 * rng.standard_normal(len(n)))
    s_base = 0.14 * y_base

    y_reg = 1.2 * (n ** -0.58) * (1 + 0.035 * rng.standard_normal(len(n)))
    s_reg = 0.12 * y_reg

    y_prop = 0.85 * (n ** -0.81) * (1 + 0.03 * rng.standard_normal(len(n)))
    s_prop = 0.10 * y_prop

    fig, ax = plt.subplots(figsize=(6.4, 4.1))

    # Subtle reference slope guide placed cleanly below the proposed curve
    n_ref = np.array([6e3, 6e4])
    ax.plot(n_ref, 0.42 * (n_ref ** -0.8), ls="--", lw=1.0, color=PALETTE["faint"], zorder=1)
    ax.text(1.9e4, 0.42 * (1.9e4 ** -0.8) * 0.56, r"$\mathcal{O}(N^{-0.8})$",
            color=PALETTE["muted"], fontsize=9.5, ha="center")

    curves = [
        (y_base, s_base, PALETTE["slate"], "o", "Standard baseline", 1.15),
        (y_reg, s_reg, PALETTE["cerulean"], "s", "Spectral preconditioner", 1.05),
        (y_prop, s_prop, PALETTE["navy"], "D", "Proposed estimator", 0.92),
    ]

    for y, s, col, mk, label, label_mult in curves:
        ax.fill_between(n, np.maximum(y - s, 1e-6), y + s, color=col, alpha=0.12, lw=0)
        ax.plot(n, y, color=col, lw=2.0, marker=mk, markersize=4.2,
                markevery=3, markerfacecolor=PALETTE["canvas"], markeredgewidth=1.4)
        ax.text(n[-1] * 1.12, y[-1] * label_mult, label,
                color=col, fontsize=9.8, fontweight="bold", va="center")

    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlim(90, 5.2e5)
    ax.set_ylim(3.5e-5, 0.5)
    ax.grid(True, which="major", axis="y")
    ax.set_xlabel("Sample budget  $N$")
    ax.set_ylabel("Relative estimation error  $\\epsilon_N$")
    ax.set_title("Asymptotic error decay across sample budgets", loc="left", pad=10)

    # Highlight 10x sample efficiency gap cleanly in open whitespace
    ax.annotate(
        "10× fewer samples\nat $\\epsilon = 10^{-3}$",
        xy=(4.3e3, 1e-3), xytext=(2.4e2, 2.2e-4),
        fontsize=9.2, color=PALETTE["terracotta"], fontweight="bold",
        arrowprops=dict(arrowstyle="->", color=PALETTE["terracotta"], lw=1.2,
                        connectionstyle="arc3,rad=0.16"),
    )
    ax.axhline(1e-3, color=PALETTE["terracotta"], ls=":", lw=1.0, alpha=0.7)

    save_both(fig, "fig_convergence")


def make_pareto_and_ablation() -> None:
    """Figure 2: Two-panel comparison — Pareto frontier (a) and ablation delta (b)."""
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(8.8, 3.7), gridspec_kw={"width_ratios": [1.12, 1.0]})
    fig.subplots_adjust(wspace=0.52)

    # Panel (a): Pareto frontier
    latency = np.array([18, 34, 58, 92, 145, 210])
    acc_prev = np.array([76.2, 82.0, 86.1, 88.4, 89.6, 90.2])
    lat_prop = np.array([15, 28, 46, 74, 118])
    acc_prop = np.array([81.8, 87.9, 91.6, 93.4, 94.1])

    ax1.plot(latency, acc_prev, "-o", color=PALETTE["slate"], lw=1.8, markersize=5,
             markerfacecolor=PALETTE["canvas"], markeredgewidth=1.4, label="Prior SOTA")
    ax1.plot(lat_prop, acc_prop, "-D", color=PALETTE["navy"], lw=2.1, markersize=5.2,
             markerfacecolor=PALETTE["navy"], label="Proposed")
    ax1.scatter([46], [91.6], s=110, facecolors="none", edgecolors=PALETTE["terracotta"],
                linewidths=1.8, zorder=5)
    ax1.annotate("Operating point\n(46 ms, 91.6%)", xy=(46, 91.6), xytext=(86, 84.0),
                 fontsize=8.8, color=PALETTE["terracotta"], fontweight="bold",
                 arrowprops=dict(arrowstyle="->", color=PALETTE["terracotta"], lw=1.1))

    ax1.set_xlabel("Inference latency (ms)")
    ax1.set_ylabel("Validation accuracy (%)")
    ax1.set_title("a   Accuracy–latency Pareto frontier", loc="left", pad=8)
    ax1.set_ylim(74, 96)
    ax1.grid(True, axis="y")
    ax1.legend(loc="lower right")

    # Panel (b): Lollipop ablation
    components = [
        "Full model",
        "− Adaptive step",
        "− Variance control",
        "− Preconditioning",
        "Base solver",
    ][::-1]
    scores = np.array([91.6, 89.8, 87.3, 84.1, 81.2][::-1])
    y_pos = np.arange(len(components))

    ax2.hlines(y_pos, 78, scores, color=PALETTE["rule"], lw=2.2, zorder=1)
    colors = [PALETTE["slate"]] * 4 + [PALETTE["navy"]]
    ax2.scatter(scores, y_pos, color=colors, s=52, zorder=3)
    for y, s, c in zip(y_pos, scores, colors):
        ax2.text(s + 0.65, y, f"{s:.1f}%", va="center", fontsize=9.0,
                 color=c, fontweight="bold" if c == PALETTE["navy"] else "normal")

    ax2.set_yticks(y_pos)
    ax2.set_yticklabels(components)
    ax2.set_xlim(78, 95.5)
    ax2.set_xlabel("Accuracy (%)")
    ax2.set_title("b   Component ablation", loc="left", pad=8)
    ax2.grid(True, axis="x")

    save_both(fig, "fig_pareto_ablation")


def make_phase_diagram() -> None:
    """Figure 3: Clean scientific contour / phase map (ideal for dual-panel or hero)."""
    x = np.linspace(-2.4, 2.4, 220)
    y = np.linspace(-1.8, 1.8, 180)
    X, Y = np.meshgrid(x, y)

    # Smooth double-well + coupling landscape
    Z = 0.25 * (X**2 - 1.5)**2 + 0.55 * Y**2 - 0.18 * X * Y + 0.15 * np.cos(1.6 * X)

    cmap = mcolors.LinearSegmentedColormap.from_list(
        "hkust_seq", ["#F7F9FC", "#C9D8E8", "#5B84AE", "#003366"]
    )

    fig, ax = plt.subplots(figsize=(5.4, 3.8))
    levels = np.linspace(0.0, 2.4, 15)
    cf = ax.contourf(X, Y, Z, levels=levels, cmap=cmap, extend="max")
    ax.contour(X, Y, Z, levels=levels[::2], colors="#FFFFFF", linewidths=0.55, alpha=0.65)

    # Minimum-energy transition pathway
    t = np.linspace(-1.18, 1.18, 80)
    path_y = 0.22 * t + 0.14 * np.sin(np.pi * t / 1.18)
    ax.plot(t, path_y, color=PALETTE["terracotta"], lw=2.2, ls="-", zorder=4)
    ax.scatter([-1.18, 0.0, 1.18], [-0.26, 0.0, 0.26],
               s=[48, 52, 48],
               color=[PALETTE["canvas"], PALETTE["terracotta"], PALETTE["canvas"]],
               edgecolors=PALETTE["terracotta"], linewidths=1.6, zorder=5)

    ax.text(-1.18, -0.58, "State A", color=PALETTE["ink"], fontsize=9.2,
            ha="center", fontweight="bold",
            bbox=dict(boxstyle="round,pad=0.18", fc="#FFFFFFCC", ec="none"))
    ax.text(1.18, 0.52, "State B", color=PALETTE["ink"], fontsize=9.2,
            ha="center", fontweight="bold",
            bbox=dict(boxstyle="round,pad=0.18", fc="#FFFFFFCC", ec="none"))
    ax.text(0.0, 0.36, "Saddle $x^\\ddagger$", color=PALETTE["terracotta"],
            fontsize=9.2, ha="center", fontweight="bold",
            bbox=dict(boxstyle="round,pad=0.18", fc="#FFFFFFD9", ec="none"))

    cbar = fig.colorbar(cf, ax=ax, fraction=0.046, pad=0.04, ticks=[0.0, 0.6, 1.2, 1.8, 2.4])
    cbar.set_label("Free energy  $F / k_\\mathrm{B}T$", fontsize=9.5)
    cbar.outline.set_linewidth(0.6)
    cbar.outline.set_edgecolor(PALETTE["rule"])

    ax.set_xlabel("Order parameter  $q_1$")
    ax.set_ylabel("Coupling mode  $q_2$")
    ax.set_title("Minimum-energy pathway on the reduced manifold", loc="left", pad=9)

    save_both(fig, "fig_landscape")


if __name__ == "__main__":
    apply_theme(dpi=300)
    make_convergence_plot()
    make_pareto_and_ablation()
    make_phase_diagram()
    print(f"Generated demo figures in {OUT_DIR}")
