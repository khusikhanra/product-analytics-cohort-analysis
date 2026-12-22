"""Recompute the README figures from the data model inside the .pbix.

Run from the repository root:
    pip install pbixray pandas matplotlib seaborn
    python scripts/verify_metrics.py
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
import seaborn as sns
from pbixray import PBIXRay

pbix = next(Path(".").glob("*.pbix"))
df = PBIXRay(str(pbix)).get_table("Sales")[
    ["InvoiceNo", "StockCode", "Description", "Quantity", "UnitPrice", "CustomerID", "Country", "Date", "Total Revenue"]
].drop_duplicates()   # the source has one exact duplicate row

# Completed sales: not cancelled, positive quantity and price
s = df[~df.InvoiceNo.str.startswith("C") & (df.Quantity > 0) & (df.UnitPrice > 0)].copy()
revenue, orders = s["Total Revenue"].sum(), s.InvoiceNo.nunique()
uk = s.loc[s.Country == "United Kingdom", "Total Revenue"].sum()
print(f"Rows {len(s):,} | {s.Date.min():%Y-%m-%d} to {s.Date.max():%Y-%m-%d}")
print(f"Revenue {revenue:,.2f} | Orders {orders:,} | Customers {s.CustomerID.nunique():,}")
print(f"Units {s.Quantity.sum():,} | AOV {revenue / orders:,.2f} | Countries {s.Country.nunique()}")
print(f"UK revenue share {uk / revenue:.1%}")
print(f"Revenue without CustomerID {s.loc[s.CustomerID.isna(), 'Total Revenue'].sum() / revenue:.1%}")

c = s.dropna(subset=["CustomerID"]).copy()
c["month"] = c.Date.dt.to_period("M")
c["cohort"] = c.groupby("CustomerID").month.transform("min")
c["offset"] = (c.month - c.cohort).apply(lambda x: x.n)
per_customer = c.groupby("CustomerID").InvoiceNo.nunique()
print(f"Customers with 2+ orders {(per_customer > 1).mean():.1%}")

counts = c.groupby(["cohort", "offset"]).CustomerID.nunique().unstack()
retention = counts.div(counts[0], axis=0) * 100

# December 2011 is a partial month, so leave it out of the comparison
full = c[c.month < pd.Period("2011-12")]
fc = full.groupby(["cohort", "offset"]).CustomerID.nunique().unstack()
for k in (1, 3, 6):
    eligible = fc[k].notna()
    print(f"Month {k} retention (weighted) {fc.loc[eligible, k].sum() / fc.loc[eligible, 0].sum():.1%}")
m1 = (fc[1] / fc[0]).dropna() * 100
print(f"Month 1 range {m1.min():.1f}% to {m1.max():.1f}%")
top = s.groupby("Description")["Total Revenue"].sum().nlargest(5)
print(top.round(0).to_string())
print(s.groupby("Country")["Total Revenue"].sum().nlargest(6).round(0).to_string())

Path("assets/charts").mkdir(parents=True, exist_ok=True)
plt.figure(figsize=(12, 7))
sns.heatmap(retention, annot=True, fmt=".0f", cmap="Blues", vmin=0, vmax=50,
            cbar_kws={"label": "% of cohort active"})
plt.yticks(plt.yticks()[0], [str(i) for i in retention.index], rotation=0)
plt.title("Monthly cohort retention, % (December 2011 is partial)")
plt.xlabel("Months since first purchase")
plt.ylabel("First-purchase month")
plt.tight_layout()
plt.savefig("assets/charts/cohort_retention.png", dpi=150)
