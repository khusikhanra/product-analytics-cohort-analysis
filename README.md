<p align="center">
  <img src="assets/banner.svg" alt="Product Analytics and Cohort Analysis: who buys, what sells, and who comes back?" width="100%">
</p>

<p align="center">
  <img src="assets/stack.svg" alt="Python, pandas, PostgreSQL, SQL, Power BI, DAX, Power Query">
</p>

<p align="center">
  An end-to-end analysis of one year of UK online retail transactions: revenue, customers, products, markets and retention.<br>
  <b>Khusi Khanra</b> · Data Analyst · MIT licensed
</p>

<p align="center">
  <img src="assets/kpi_cards.svg" alt="Key metrics: £10.64M revenue, 19,960 orders, 4,338 customers, £533 AOV, 84.6% UK share, 23.7% month-1 retention" width="100%">
</p>

<p align="center"><sub>Completed sales, 1 Dec 2010 – 9 Dec 2011. Cancellations are excluded, not netted off. See <a href="#metric-definitions">Metric definitions</a>.</sub></p>

---

**Contents:** [Summary](#summary) · [Business questions](#business-questions-answered) · [Dashboard tour](#dashboard-tour) · [Analysis](#analysis) · [SQL highlight](#sql-highlight) · [Known issues](#known-issues) · [Skills](#skills-demonstrated) · [Reproduce](#reproduce) · [Definitions](#metric-definitions) · [License](#data-and-license)

## Summary

**Question:** where does this retailer's revenue come from, and do customers come back?

**Answer:** from a loyal, concentrated base. One market (the UK) supplies **84.6%** of revenue. The top 10% of identified customers supply **61%** of it. Nearly two thirds of customers order more than once, but only about **24%** buy again in the month after their first purchase.

| | Finding | Evidence | Suggested next step |
|---|---|---|---|
| 🇬🇧 | Revenue depends on one market | The UK is **84.6%** of revenue | Test growth in the Netherlands, EIRE, Germany and France |
| 👑 | Revenue is concentrated in few customers | Top 10% of customers = **61%** of identified revenue | Build account management for the top tier |
| 🔁 | Most customers return, slowly | **65.6%** placed 2+ orders; **23.7%** return within a month | Focus onboarding on the first 30 days |
| 🎄 | Q4 drives the year | September–November 2011 are the three strongest full months | Plan stock and campaigns early |
| 🏆 | A quarter of customers are Champions | **25.8%** of customers generate **66%** of revenue (RFM) | Protect them first; reactivate the "At risk" group (15% of customers) |
| 👤 | A sixth of revenue is anonymous | **16.5%** has no customer ID | Capture IDs at checkout |

These are hypotheses to test. The data has no margin, marketing or experiment information.

## Business questions answered

| Question | Answer |
|---|---|
| How much revenue, and from how many orders? | **£10,642,107** from **19,960** completed orders |
| How many customers, and what do they spend? | **4,338** identified customers; AOV **£533.17**; mean 4.3 orders (median 2) |
| What is the revenue per unit? | **£1.91** across 5,572,418 units |
| Which markets matter? | UK **84.6%**. Outside it: Netherlands, EIRE, Germany, France, Australia |
| Which products lead? | Regency Cakestand 3 Tier, White Hanging Heart T-Light Holder, Party Bunting (net of cancellations) |
| How concentrated are customers? | Top 10% = **61%** of identified revenue; top 20% = **75%** |
| Which customers matter most? | RFM Champions: **25.8%** of customers, **66%** of revenue |
| How well are customers retained? | **23.7%** at month 1, **26.9%** at month 3, **28.7%** at month 6 |
| When does revenue peak? | November 2011, at **£1.50M** |

## Dashboard tour

<p align="center">
  <img src="assets/dashboard_tour.gif" alt="Animated tour of the five dashboard pages" width="90%">
</p>

> The dashboard labels money in `$`, but the data is in GBP. It also uses different rules from the headline metrics above. Read [Known issues](#known-issues) before quoting its figures.

<table>
<tr>
<td width="50%"><b>Executive overview</b><br><img src="assets/screenshots/01_executive_overview.png" alt="Executive overview page"></td>
<td width="50%"><b>Customer and cohort analysis</b><br><img src="assets/screenshots/02_customer_cohort.png" alt="Customer and cohort analysis page"></td>
</tr>
<tr>
<td width="50%"><b>Product and revenue analysis</b><br><img src="assets/screenshots/03_product_revenue.png" alt="Product and revenue analysis page"></td>
<td width="50%"><b>Sales and market analysis</b><br><img src="assets/screenshots/04_sales_market.png" alt="Sales and market analysis page"></td>
</tr>
</table>

| Page | Purpose |
|---|---|
| Executive overview | Revenue, orders, customers, units and AOV at a glance |
| Customer & cohort analysis | Acquisition, new vs returning, cohort tables |
| Product & revenue analysis | Product ranking, units vs revenue, revenue by month |
| Sales & market analysis | Country performance and market concentration |
| About | Documentation, objectives and tooling |

## Analysis

### Revenue over time

<img src="assets/charts/monthly_revenue.png" alt="Monthly revenue chart" width="100%">

Revenue builds through autumn 2011 and peaks in November at £1.50M. December 2011 holds nine days of data, so its drop is not a decline.

### Who drives revenue

<img src="assets/charts/new_vs_returning_revenue.png" alt="New versus returning customer revenue by month" width="100%">

Returning customers generate **74.7%** of identified-customer revenue. December 2010 appears all new only because the data starts there. Treat it as an artifact.

<table>
<tr>
<td width="55%"><img src="assets/charts/customer_concentration.png" alt="Customer revenue concentration curve"></td>
<td width="45%">

**Concentration:** the top 10 customers alone generate **17.3%** of identified revenue. Losing a few large accounts would hurt more than losing many small ones.

Figures are gross of cancellations.

</td>
</tr>
</table>

### Customer segments (RFM)

<table>
<tr>
<td width="55%"><img src="assets/charts/rfm_segments.png" alt="RFM segments: share of customers and share of revenue"></td>
<td width="45%">

Customers are scored 1 to 5 on recency, frequency and monetary value, then grouped by simple rules (see the [notebook](product_analytics_cohort_analysis.ipynb)).

- **Champions** (1,118 customers) bring in two thirds of revenue.
- **At risk** (663) were frequent buyers who have gone quiet. They hold 9% of revenue and are the clearest win-back target.
- **Hibernating** (1,072) are a quarter of customers but only 6% of revenue.

Recency is measured from 10 December 2011.

</td>
</tr>
</table>

### Retention

<img src="assets/charts/cohort_retention.png" alt="Cohort retention heatmap" width="100%">

A cohort is the month of a customer's first purchase in this data. Each cell is the share of that cohort that bought again that many months later.

<table>
<tr>
<td width="55%"><img src="assets/charts/retention_curve.png" alt="Weighted retention curve"></td>
<td width="45%">

- Weighted retention is **23.7%** at month 1, **26.9%** at month 3 and **28.7%** at month 6.
- Month-1 retention ranges from 15.0% to 36.6% across cohorts.
- The lowest value in each heatmap row is December 2011, a nine-day month. It is incomplete, not churn.
- The December 2010 cohort probably includes existing customers.
- Later months rest on fewer cohorts, so compare them cautiously.

</td>
</tr>
</table>

### Markets and products

<table>
<tr>
<td width="50%"><img src="assets/charts/top_countries_ex_uk.png" alt="Top ten markets outside the UK"></td>
<td width="50%"><img src="assets/charts/top_products_net.png" alt="Top ten products net of cancellations"></td>
</tr>
</table>

The UK is excluded from the market chart because it would flatten every other bar. The product chart nets off cancellations and keeps merchandise only, meaning stock codes starting with a digit. The dashboard's product ranking is gross: it includes postage, and its third product, "Paper Craft, Little Birdie" (£168K), is a single order that was later cancelled.

## SQL highlight

The cohort engine in [`product_analytics_cohort_analysis.sql`](product_analytics_cohort_analysis.sql) assigns each customer a cohort month with a window function, then divides each month's active customers by the cohort's month-0 size:

```sql
-- Each customer's cohort is the month of their first completed purchase
CREATE TEMP TABLE cohort_data_temp AS
SELECT customer_id,
       DATE_TRUNC('month', order_date)::DATE AS purchase_month,
       MIN(DATE_TRUNC('month', order_date)::DATE) OVER (PARTITION BY customer_id) AS cohort_month
FROM completed_sales
WHERE customer_id IS NOT NULL;

-- Active customers per cohort and month offset
CREATE TEMP TABLE cohort_active_temp AS
SELECT cohort_month,
       (EXTRACT(YEAR  FROM AGE(purchase_month, cohort_month)) * 12
      + EXTRACT(MONTH FROM AGE(purchase_month, cohort_month)))::INT AS month_number,
       COUNT(DISTINCT customer_id) AS active_customers
FROM cohort_data_temp
GROUP BY cohort_month, 2;

-- Retention = active customers / the cohort's month-0 size
SELECT TO_CHAR(cohort_month, 'YYYY-MM') AS cohort, month_number,
       ROUND(100.0 * active_customers
             / MAX(active_customers) FILTER (WHERE month_number = 0)
                 OVER (PARTITION BY cohort_month), 1) AS retention_pct
FROM cohort_active_temp
ORDER BY cohort_month, month_number;
```

Every metric reads from a `completed_sales` view, so cancellations cannot leak into revenue, orders or retention. Other queries cover validation, KPIs, month-on-month growth with `LAG()`, country and product rankings, customer concentration with `NTILE()`, and RFM segments. Tested on PostgreSQL 16; the results match the notebook.

## Known issues

**Fixed:** the notebook's date parsing, the dates in `online_retail_cleaned.zip`, the SQL (cancellations, load script, view) and all README figures. The notebook, SQL and Python scripts now reproduce the same numbers to the cent.

**Still open: the Power BI dashboard.** Its measures and several visuals are inconsistent with the corrected figures. The exact DAX fixes are in [`DASHBOARD_FIXES.md`](DASHBOARD_FIXES.md). Until they are applied, treat the screenshots as a design preview and quote the figures in this README instead.

| Area | Issue |
|---|---|
| Revenue and orders | Revenue (9.73M) is net of cancellations; orders (25.90K) include cancelled invoices |
| Retention | The 0.75% rate and the 100% cohort bars are calculation errors. Use the heatmap above |
| Comparisons | "vs Prior Period" values do not compare two complete, separate periods |
| Chart axes | The executive Revenue Trend is sorted by revenue, not date; two cohort-page charts have reversed axes |
| Labels | Money is shown in `$` (the data is GBP), and a 1999 cohort row appears. The map needs *Options → Global → Security → Map and filled map visuals* |
| Country field | The 38 labels include non-countries such as "Unspecified" and "European Community" |

## Skills demonstrated

| Area | Evidence |
|---|---|
| Data validation | Found a date-parsing defect and metric inconsistencies across three tools, fixed them at the source and reconciled the tools to the cent |
| SQL | Views, CTEs, temp tables, window functions (`LAG`, `NTILE`, `MAX() OVER`), date functions; tested on PostgreSQL 16 |
| Python | pandas cleaning, cohort indexing, RFM segmentation, an executed notebook and reproducible chart scripts |
| Power BI | Data model, DAX measures, five-page report |
| Analytical judgment | Handled partial months, anonymous revenue, cancellations and cohort edge effects explicitly |
| Communication | Findings tied to evidence and suggested actions, with limits stated |

## Repository

```text
.
├── README.md
├── LICENSE
├── DASHBOARD_FIXES.md                     # exact DAX and chart fixes for the .pbix
├── requirements.txt
├── Product Analytics Cohort Analysis.pbix
├── product_analytics_cohort_analysis.ipynb
├── product_analytics_cohort_analysis.sql
├── online_retail_cleaned.zip              # corrected data, ISO dates
├── scripts/
│   ├── verify_metrics.py                  # headline metrics and cohort heatmap
│   ├── build_charts.py                    # all README charts
│   └── build_visuals.py                   # banner, KPI cards, tour GIF
└── assets/                                # banner, charts, screenshots, tour GIF
```

## Reproduce

```bash
pip install -r requirements.txt
```

| What | Command |
|---|---|
| **Notebook** | `jupyter notebook product_analytics_cohort_analysis.ipynb`, run from the repository root. It reads `online_retail_cleaned.zip` directly |
| **SQL** | Unzip the data, create a database, then `psql -d yourdb -f product_analytics_cohort_analysis.sql`. Uncomment the `\copy` line in section 0 and point it at the CSV |
| **Metrics and heatmap** | `python scripts/verify_metrics.py` (reads the data model inside the `.pbix`) |
| **Charts** | `python scripts/build_charts.py` |
| **Dashboard** | Open the `.pbix` in Power BI Desktop, then apply [`DASHBOARD_FIXES.md`](DASHBOARD_FIXES.md) |

## Metric definitions

| Term | Definition |
|---|---|
| Completed sale | Invoice does not start with `C`, with positive quantity and unit price |
| Revenue | Sum of `Total Revenue` over completed sales, in GBP |
| Orders | Distinct completed invoices |
| Identified customers | Distinct customer IDs on completed sales |
| AOV | Revenue divided by orders |
| Cohort | Month of a customer's first completed purchase in this data |
| Retention | Share of a cohort with a completed purchase in the given later month |

One exact duplicate row is dropped before any calculation. The notebook, SQL and scripts all use these definitions and agree to the cent; the dashboard does not yet.

## Data and license

The data appears to derive from the [UCI Online Retail dataset](https://archive.ics.uci.edu/dataset/352/online+retail) (Daqing Chen), published under CC BY 4.0.

The code and documentation are released under the [MIT License](LICENSE). The MIT License does not replace the dataset's own terms.

---

<p align="center">
  <b>Khusi Khanra</b> · Data Analyst<br>
  SQL · Python · Excel · Power BI
</p>
