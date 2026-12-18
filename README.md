<p align="center">
  <img src="assets/banner.svg" alt="Product Analytics and Cohort Analysis: who buys, what sells, and who comes back?" width="100%">
</p>

<p align="center">
  <img src="assets/stack.svg" alt="Python, pandas, PostgreSQL, SQL, Power BI, DAX, Power Query">
</p>

<p align="center">
  An analysis of one year of transactions from a UK online retailer, covering revenue, customers, products, markets and retention.<br>
  <b>By Khusi Khanra</b> · MIT licensed
</p>

<p align="center">
  <img src="assets/kpi_cards.svg" alt="Key metrics: £10.64M revenue, 19,960 orders, 4,338 customers, £533 AOV, 84.6% UK share, 23.7% month-1 retention" width="100%">
</p>

<p align="center"><sub>Completed sales, 1 Dec 2010 – 9 Dec 2011. Cancellations are excluded, not netted off. Definitions are in <a href="#metric-definitions">Metric definitions</a>.</sub></p>

---

## Contents

[Key findings](#key-findings) · [Dashboard tour](#dashboard-tour) · [Analysis](#analysis) · [Known issues](#known-issues) · [How it was built](#how-it-was-built) · [Reproduce](#reproduce) · [Metric definitions](#metric-definitions) · [Data and license](#data-and-license)

## Key findings

| | Finding | Evidence | Suggested next step |
|---|---|---|---|
| 🇬🇧 | Revenue depends on one market | The UK is **84.6%** of revenue | Test growth in the Netherlands, EIRE, Germany and France |
| 🔁 | Most identified customers return | **65.6%** placed two or more orders | Protect the repeat base |
| 📉 | The first month is the biggest drop | **23.7%** buy again the month after their first purchase | Focus onboarding on the first 30 days |
| 🎄 | Q4 drives the year | September to November 2011 are the three strongest full months | Plan stock and campaigns early |
| 👤 | A sixth of revenue is anonymous | **16.5%** has no customer ID | Capture IDs at checkout |

These are hypotheses to test. The data has no margin, marketing or experiment information.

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

## Analysis

### Revenue over time

<img src="assets/charts/monthly_revenue.png" alt="Monthly revenue chart" width="100%">

Revenue builds through autumn 2011 and peaks in November at £1.50M. December 2011 holds nine days of data, so its drop is not a decline.

### Who drives revenue

<img src="assets/charts/new_vs_returning_revenue.png" alt="New versus returning customer revenue by month" width="100%">

Returning customers generate **74.7%** of identified-customer revenue. December 2010 appears all new only because the data starts there. Treat it as an artifact.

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

## Known issues

| Area | Issue |
|---|---|
| Dates in Python | Day-first dates were parsed month-first. The notebook's time and cohort results, RFM recency, and the dates in `online_retail_cleaned.zip` are unreliable |
| SQL | Queries include cancellations, so results differ from the headline metrics. No table-creation or load script is included |
| Dashboard revenue and orders | Revenue (9.73M) is net of cancellations; orders (25.90K) include cancelled invoices |
| Dashboard retention | The 0.75% rate and the 100% cohort bars are calculation errors. Use the heatmap above |
| Dashboard comparisons | "vs Prior Period" values do not compare two complete, separate periods |
| Dashboard maps | The map needs *Options → Global → Security → Map and filled map visuals* enabled |

**Next fixes:** correct date parsing and re-export the data, apply one revenue definition everywhere, then rebuild the retention and comparison measures.

## How it was built

<p align="center">
  <img src="assets/workflow.svg" alt="Workflow: raw CSV, Python, PostgreSQL, Power BI, insights" width="100%">
</p>

| Stage | Tool | Work |
|---|---|---|
| Cleaning and exploration | Python (pandas, Matplotlib, Seaborn) | Validation, cancellation flags, product and country analysis, RFM scoring |
| Business queries | PostgreSQL | KPIs, month-on-month growth, rankings, cohort tables |
| Reporting | Power BI, DAX | Data model, measures and a five-page report |

## Repository

```text
.
├── README.md
├── LICENSE
├── Product Analytics Cohort Analysis.pbix
├── product_analytics_cohort_analysis.ipynb
├── product_analytics_cohort_analysis.sql
├── online_retail_cleaned.zip
├── scripts/
│   ├── verify_metrics.py      # headline metrics and cohort heatmap
│   └── build_charts.py        # all README charts
└── assets/                    # banner, charts, screenshots, tour GIF
```

## Reproduce

**Metrics and charts**, read from the data model inside the `.pbix`:

```bash
pip install pbixray pandas matplotlib seaborn
python scripts/verify_metrics.py
python scripts/build_charts.py
```

**Dashboard:** open the `.pbix` in Power BI Desktop.

**Notebook:** it expects the raw file at `D:\data.csv`, which is not in this repository. Change the path and parse dates using the raw file's actual day-first format.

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

Revenue and customer counts differ from the notebook by under £4 and 5 rows, because the notebook drops one duplicate row.

## Data and license

The data appears to derive from the [UCI Online Retail dataset](https://archive.ics.uci.edu/dataset/352/online+retail) (Daqing Chen), published under CC BY 4.0.

The code and documentation are released under the [MIT License](LICENSE). The MIT License does not replace the dataset's own terms.

---

<p align="center">
  <b>Khusi Khanra</b> · Data Analyst<br>
  SQL · Python · Excel · Power BI
</p>
