from pathlib import Path

import matplotlib.pyplot as plt
from matplotlib.ticker import StrMethodFormatter

from dubai_property_analytics.db import connect

ROOT = Path(__file__).resolve().parents[1]
QUERY = ROOT / "sql/queries/01_top_areas_price_per_sqm.sql"


def main() -> None:
    with connect() as conn:
        rows = conn.execute(QUERY.read_text()).fetchall()

    if not rows:
        raise SystemExit("no data: load the CSV first")

    areas, deals, medians = zip(*rows, strict=True)
    fig, ax = plt.subplots(figsize=(8, 5))
    bars = ax.barh(areas, medians)

    ax.invert_yaxis()
    ax.set_xlabel("Median sale price, AED per sqm")
    ax.xaxis.set_major_formatter(StrMethodFormatter("{x:,.0f}"))
    ax.set_title("Top-10 Dubai areas by median sale price per sqm, Oct 2026")
    ax.bar_label(bars, labels=[f"n={d}" for d in deals], padding=3)
    ax.margins(x=0.08)

    out = ROOT / "docs/images/top_areas_price_per_sqm.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(out, dpi=150, bbox_inches="tight")


if __name__ == "__main__":
    main()
