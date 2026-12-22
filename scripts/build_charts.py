"""Build README charts from the data model inside the .pbix.  Run from repo root."""
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.ticker as mt
import pandas as pd
from pbixray import PBIXRay

NAVY, BLUE, LIGHT, ORANGE, GREY = "#0B1F3A", "#1976D2", "#9CC3F0", "#F28C28", "#8A94A6"
plt.rcParams.update({"font.size": 11, "axes.spines.top": False, "axes.spines.right": False,
                     "axes.edgecolor": GREY, "axes.labelcolor": NAVY, "text.color": NAVY,
                     "xtick.color": NAVY, "ytick.color": NAVY, "axes.titleweight": "bold",
                     "axes.titlesize": 14, "axes.titlelocation": "left"})
out = Path("assets/charts"); out.mkdir(parents=True, exist_ok=True)

df = PBIXRay(str(next(Path(".").glob("*.pbix")))).get_table("Sales")[
    ["InvoiceNo", "StockCode", "Description", "Quantity", "UnitPrice", "CustomerID", "Country", "Date", "Total Revenue"]
].drop_duplicates()   # the source has one exact duplicate row
s = df[~df.InvoiceNo.str.startswith("C") & (df.Quantity > 0) & (df.UnitPrice > 0)].copy()
s["month"] = s.Date.dt.to_period("M")

def save(name):
    plt.tight_layout(); plt.savefig(out / name, dpi=160, facecolor="white"); plt.close()

# 1 Monthly revenue
m = s.groupby("month")["Total Revenue"].sum() / 1e6
fig, ax = plt.subplots(figsize=(11, 4.6))
cols = [BLUE] * len(m); cols[-1] = LIGHT
bars = ax.bar(m.index.astype(str), m.values, color=cols)
bars[-1].set_hatch("//"); bars[-1].set_edgecolor(BLUE)
pk = m.idxmax()
ax.annotate(f"Peak: £{m.max():.2f}M ({pk})", (list(m.index).index(pk), m.max()),
            xytext=(-190, -4), textcoords="offset points", color=NAVY,
            arrowprops=dict(arrowstyle="->", color=GREY))
ax.text(len(m) - 1, m.iloc[-1] + 0.04, "9 days only", ha="center", fontsize=9, color=GREY)
ax.yaxis.set_major_formatter(mt.FormatStrFormatter("£%.1fM"))
ax.set_title("Monthly revenue: strong build into Q4 2011"); plt.xticks(rotation=45, ha="right")
save("monthly_revenue.png")

# 2 Countries excl UK
c = s.groupby("Country")["Total Revenue"].sum().drop("United Kingdom").nlargest(10).sort_values() / 1e3
fig, ax = plt.subplots(figsize=(8, 4.8))
ax.barh(c.index, c.values, color=BLUE)
for y, v in enumerate(c.values): ax.text(v + 3, y, f"£{v:,.0f}K", va="center", fontsize=10)
ax.set_xlim(0, c.max() * 1.18); ax.xaxis.set_visible(False); ax.spines["bottom"].set_visible(False)
ax.set_title("Top 10 markets outside the UK")
save("top_countries_ex_uk.png")

# 3 Products, net of cancellations, merchandise only (stock code starts with a digit)
a = df.copy(); a = a[a.StockCode.str[0].str.isdigit() & a.Description.notna()]
p = a.groupby("Description")["Total Revenue"].sum().nlargest(10).sort_values() / 1e3
fig, ax = plt.subplots(figsize=(8, 4.8))
ax.barh(p.index.str.title(), p.values, color=BLUE)
for y, v in enumerate(p.values): ax.text(v + 1, y, f"£{v:,.0f}K", va="center", fontsize=10)
ax.set_xlim(0, p.max() * 1.18); ax.xaxis.set_visible(False); ax.spines["bottom"].set_visible(False)
ax.set_title("Top 10 products, net of cancellations")
save("top_products_net.png")
print(p.round(0).to_string())

# 4 New vs returning revenue
k = s.dropna(subset=["CustomerID"]).copy()
k["first"] = k.groupby("CustomerID").month.transform("min")
k["type"] = (k.month == k["first"]).map({True: "New customers", False: "Returning customers"})
t = k.groupby(["month", "type"])["Total Revenue"].sum().unstack().fillna(0) / 1e6
t = t.iloc[:-1]
fig, ax = plt.subplots(figsize=(11, 4.6))
ax.bar(t.index.astype(str), t["Returning customers"], color=BLUE, label="Returning customers")
ax.bar(t.index.astype(str), t["New customers"], bottom=t["Returning customers"], color=ORANGE, label="New customers")
ax.yaxis.set_major_formatter(mt.FormatStrFormatter("£%.1fM")); ax.legend(frameon=False, loc="upper left")
ax.set_title("Revenue from identified customers: returning customers carry the business")
plt.xticks(rotation=45, ha="right"); save("new_vs_returning_revenue.png")
share = k.groupby("type")["Total Revenue"].sum(); print((share / share.sum()).round(3).to_string())

# 5 Retention curve
k["off"] = (k.month - k["first"]).apply(lambda x: x.n)
f = k[k.month < pd.Period("2011-12")]
g = f.groupby(["first", "off"]).CustomerID.nunique().unstack()
w = {o: g.loc[g[o].notna(), o].sum() / g.loc[g[o].notna(), 0].sum() * 100 for o in range(1, 9)}
fig, ax = plt.subplots(figsize=(8, 4.4))
ax.plot(list(w), list(w.values()), color=BLUE, marker="o", lw=2.5)
for o in (1, 3, 6): ax.annotate(f"{w[o]:.0f}%", (o, w[o]), xytext=(0, 9), textcoords="offset points", ha="center")
ax.set_ylim(0, 40); ax.yaxis.set_major_formatter(mt.PercentFormatter(decimals=0))
ax.set_xlabel("Months since first purchase"); ax.set_title("Share of a cohort buying again (months 1-8)")
save("retention_curve.png"); print({k_: round(v, 1) for k_, v in w.items()})

# 6 Customer concentration (Pareto)
cust = k.groupby("CustomerID")["Total Revenue"].sum().sort_values(ascending=False)
cum = cust.cumsum() / cust.sum() * 100
x = (pd.Series(range(1, len(cust) + 1)) / len(cust) * 100).values
fig, ax = plt.subplots(figsize=(8, 4.4))
ax.plot(x, cum.values, color=BLUE, lw=2.8)
ax.fill_between(x, cum.values, color=LIGHT, alpha=0.4)
for p in (10, 20):
    v = cum.iloc[int(len(cust) * p / 100) - 1]
    ax.plot([p], [v], "o", color=ORANGE); ax.annotate(f"Top {p}% of customers\n= {v:.0f}% of revenue", (p, v), xytext=(18, -34), textcoords="offset points", fontsize=10, arrowprops=dict(arrowstyle="-", color=GREY))
ax.xaxis.set_major_formatter(mt.PercentFormatter(decimals=0)); ax.yaxis.set_major_formatter(mt.PercentFormatter(decimals=0))
ax.set_xlabel("Customers, ranked by revenue"); ax.set_ylabel("Cumulative revenue")
ax.set_title("A small group of customers drives most identified revenue"); save("customer_concentration.png")
print("top10%", round(cum.iloc[int(len(cust)*.1)-1],1), "top20%", round(cum.iloc[int(len(cust)*.2)-1],1))
print("SKUs", s.StockCode.nunique(), "median orders/customer", k.groupby("CustomerID").InvoiceNo.nunique().median(),
      "mean", round(k.groupby("CustomerID").InvoiceNo.nunique().mean(),1))
print("top10 customers share", round(cust.head(10).sum()/cust.sum()*100,1))
print("units top", s.groupby("Description").Quantity.sum().nlargest(3).to_string())

# 7 RFM segments
ref = s.Date.max() + pd.Timedelta(days=1)
rfm = (k.groupby("CustomerID").agg(Recency=("Date", lambda x: (ref - x.max()).days),
                                   Frequency=("InvoiceNo", "nunique"), Monetary=("Total Revenue", "sum")).reset_index())
rfm["R"] = pd.qcut(rfm.Recency.rank(method="first"), 5, labels=[5, 4, 3, 2, 1]).astype(int)
rfm["F"] = pd.qcut(rfm.Frequency.rank(method="first"), 5, labels=[1, 2, 3, 4, 5]).astype(int)

def segment(r):
    if r.R >= 4 and r.F >= 4: return "Champions"
    if r.R >= 3 and r.F >= 3: return "Loyal"
    if r.R >= 4 and r.F <= 2: return "New / promising"
    if r.R <= 2 and r.F >= 3: return "At risk"
    if r.R <= 2 and r.F <= 2: return "Hibernating"
    return "Needs attention"

rfm["Segment"] = rfm.apply(segment, axis=1)
seg = rfm.groupby("Segment").agg(c=("CustomerID", "count"), r=("Monetary", "sum"))
seg = (seg / seg.sum() * 100).sort_values("r")
fig, ax = plt.subplots(figsize=(8, 4.6))
yy = range(len(seg)); h = 0.38
ax.barh([i + h / 2 for i in yy], seg.r, h, color=BLUE, label="% of revenue")
ax.barh([i - h / 2 for i in yy], seg.c, h, color=ORANGE, label="% of customers")
ax.set_yticks(list(yy)); ax.set_yticklabels(seg.index)
for i, (c_, r_) in enumerate(zip(seg.c, seg.r)):
    ax.text(r_ + 1, i + h / 2, f"{r_:.0f}%", va="center", fontsize=9); ax.text(c_ + 1, i - h / 2, f"{c_:.0f}%", va="center", fontsize=9)
ax.xaxis.set_visible(False); ax.spines["bottom"].set_visible(False); ax.legend(frameon=False, loc="lower right")
ax.set_title("RFM segments: Champions are 26% of customers, 66% of revenue"); save("rfm_segments.png")
print(seg.round(1).to_string())
