"""Drop-in Matplotlib theme matching HKUST_Inspired_Academic_Template.pptx.

Usage:
    from scripts.matplotlib_theme import PALETTE, apply_theme
    apply_theme()
"""

import matplotlib.pyplot as plt

PALETTE = {
    # Institutional Chrome (Cover / Section Dividers / Header-Footer)
    "navy": "#003366",
    "gold_light": "#E0B44C",
    "gold_dark": "#B8860B",
    # Content Semantic Accents (Use in plots & diagrams)
    "teal": "#2C6E7F",
    "coral": "#C2593F",
    "sage": "#2F7D5B",
    "indigo": "#4E5D94",
    # Neutrals
    "paper": "#FAFAF8",
    "white": "#FFFFFF",
    "matte": "#F3F5F7",
    "ink": "#1E242B",
    "muted": "#55606E",
    "faint": "#8B95A1",
    "border": "#DDE1E6",
}

CYCLE = [PALETTE["teal"], PALETTE["coral"], PALETTE["sage"], PALETTE["indigo"], PALETTE["navy"]]


def apply_theme(dpi: int = 300) -> None:
    """Apply clean editorial scientific defaults matching the slide template."""
    plt.rcParams.update({
        "figure.dpi": dpi,
        "savefig.dpi": dpi,
        "figure.facecolor": PALETTE["white"],
        "axes.facecolor": PALETTE["white"],
        "font.family": "sans-serif",
        "font.sans-serif": ["Helvetica Neue", "Arial", "DejaVu Sans"],
        "axes.prop_cycle": plt.cycler(color=CYCLE),
        "axes.edgecolor": PALETTE["border"],
        "axes.linewidth": 0.9,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "grid.color": "#EAECEF",
        "grid.linestyle": "--",
        "grid.linewidth": 0.6,
        "text.color": PALETTE["ink"],
        "axes.labelcolor": PALETTE["muted"],
        "xtick.color": PALETTE["muted"],
        "ytick.color": PALETTE["ink"],
    })
