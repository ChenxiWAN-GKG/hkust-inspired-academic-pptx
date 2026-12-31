"""Drop-in Matplotlib theme matching the HKUST-Inspired Academic PPTX & Typst templates.

Palette philosophy ("Editorial Academic Triad"):
- Cool pair: Deep Navy (#003366) + Slate Cerulean (#2B6287)
- Warm pair: Warm Ochre Gold (#B5852A) + Muted Terracotta (#A84A32)
- Quiet warm-ivory canvas (#FCFCFA) so figures blend seamlessly into slides.

Usage:
    from scripts.matplotlib_theme import PALETTE, CYCLE, apply_theme
    apply_theme()
"""

import matplotlib.pyplot as plt

PALETTE = {
    # Institutional & Structural Cool Pair
    "navy": "#003366",
    "cerulean": "#2B6287",
    # Warm Earth Academic Counterpoint Pair
    "gold_light": "#E0B44C",   # Luminous antique gold on dark navy
    "gold": "#B5852A",         # Warm ochre gold on light canvas
    "terracotta": "#A84A32",   # Muted brick/terracotta for focal highlights
    # Distinct Muted Academic Accents (Plots, Themes & Theory Blocks)
    "sage": "#2F6F56",         # Muted forest green
    "plum": "#5D4B7A",         # Muted academic violet
    "slate": "#5B6B82",
    "indigo": "#5D4B7A",       # Alias -> plum (backward compatibility)
    "teal": "#2B6287",         # Alias -> cerulean (backward compatibility)
    "coral": "#A84A32",        # Alias -> terracotta (backward compatibility)
    # Soft 8-10% Highlight Tints
    "tint_navy": "#EDF2F7",
    "tint_cerulean": "#EAF3F8",
    "tint_sage": "#EDF5F1",
    "tint_plum": "#F2EFF6",
    "tint_gold": "#FAF4E6",
    "tint_terracotta": "#F9EEEC",
    # Neutrals
    "canvas": "#FCFCFA",       # Warm ivory paper canvas
    "paper": "#FCFCFA",        # Alias -> canvas
    "white": "#FFFFFF",
    "surface": "#F2F4F7",
    "ink": "#1A1F26",
    "muted": "#55606E",
    "faint": "#8A94A0",
    "rule": "#DCE2E9",
    "border": "#DCE2E9",       # Alias -> rule
}

CYCLE = [
    PALETTE["navy"],
    PALETTE["terracotta"],
    PALETTE["sage"],
    PALETTE["plum"],
    PALETTE["cerulean"],
    PALETTE["gold"],
]


def apply_theme(dpi: int = 300, cjk: bool = False, transparent: bool = False) -> None:
    """Apply clean publication-grade Matplotlib defaults matching the slide decks.

    Args:
        dpi: Output resolution (default 300 DPI for sharp projection).
        cjk: Include CJK sans-serif fallbacks when plotting Chinese labels.
        transparent: Save with transparent background (useful over any surface).
    """
    sans_stack = ["Helvetica Neue", "Inter", "Arial", "DejaVu Sans"]
    if cjk:
        sans_stack = [
            "Helvetica Neue",
            "Noto Sans CJK SC",
            "PingFang SC",
            "Hiragino Sans GB",
            "Microsoft YaHei",
            "Arial",
            "DejaVu Sans",
        ]

    bg = "none" if transparent else PALETTE["canvas"]
    plt.rcParams.update({
        "figure.dpi": dpi,
        "savefig.dpi": dpi,
        "figure.facecolor": bg,
        "axes.facecolor": bg,
        "savefig.facecolor": bg,
        "savefig.transparent": transparent,
        "savefig.bbox": "tight",
        "savefig.pad_inches": 0.08,
        "font.family": "sans-serif",
        "font.sans-serif": sans_stack,
        "axes.unicode_minus": False,
        "font.size": 10.5,
        "axes.titlesize": 11.5,
        "axes.titleweight": "bold",
        "axes.labelsize": 10.5,
        "xtick.labelsize": 9.5,
        "ytick.labelsize": 9.5,
        "legend.fontsize": 9.5,
        "legend.frameon": False,
        "axes.prop_cycle": plt.cycler(color=CYCLE),
        "axes.edgecolor": PALETTE["ink"],
        "axes.linewidth": 0.85,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "xtick.direction": "out",
        "ytick.direction": "out",
        "xtick.major.width": 0.8,
        "ytick.major.width": 0.8,
        "grid.color": "#E6EBF1",
        "grid.linestyle": "-",
        "grid.linewidth": 0.6,
        "axes.axisbelow": True,
        "text.color": PALETTE["ink"],
        "axes.labelcolor": PALETTE["ink"],
        "xtick.color": PALETTE["muted"],
        "ytick.color": PALETTE["muted"],
    })
