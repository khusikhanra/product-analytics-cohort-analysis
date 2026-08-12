<div align="center">

# 📊 Online Retail — Product Analytics & Customer Cohort Analysis

**A full-stack analytics case study on transactional e-commerce data — from raw CSV to SQL modeling, Python analysis, and an interactive Power BI dashboard.**

[![SQL](https://img.shields.io/badge/SQL-PostgreSQL-336791?logo=postgresql&logoColor=white)](#-sql-analysis)
[![Python](https://img.shields.io/badge/Python-Pandas%20%7C%20Matplotlib%20%7C%20Seaborn-3776AB?logo=python&logoColor=white)](#-python-analysis)
[![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)](#-power-bi-dashboard)
[![Status](https://img.shields.io/badge/Status-Complete-2E7D32)](#)
[![License](https://img.shields.io/badge/License-MIT-lightgrey)](#-license)

**Developed by [Khusi Khanra](#-author)**

</div>

<br>

<p align="center">
  <img src="assets/01_monthly_revenue_trend.png" alt="Monthly revenue trend" width="100%">
</p>

<br>

## Overview

This project turns a raw, two-year transactional export from a UK-based online retailer into a decision-ready analytics package. It answers the questions a Head of Growth or CFO would actually ask:

- **Where is revenue coming from**, and how concentrated is it — by customer, product, and country?
- **Are customers coming back**, and how quickly does retention decay after the first purchase?
- **Who are the highest-value customers**, and how should they be segmented for retention and marketing spend?

The same underlying dataset is analyzed three times, deliberately, through three different lenses — because in a real analytics stack, no single tool does everything well:

| Layer | Tool | Purpose |
|---|---|---|
| **Data modeling & aggregation** | SQL (`.sql`) | Source-of-truth queries: KPIs, cohort tables, RFM-ready aggregates — the logic other tools build on |
| **Exploration & statistical analysis** | Python / Jupyter (`.ipynb`) | Data cleaning, EDA, cohort retention, RFM scoring, correlation analysis, static visualizations |
| **Interactive reporting** | Power BI (`.pbix`) | A self-service dashboard for stakeholders to filter, drill down, and explore without writing code |

> **On data quality — read this first.** This export has a genuine, disclosed quality issue: the `Date` field is populated for only **42.9%** of line items (222,765 of 518,967 valid rows), while `Total Revenue`, `CustomerID`, and `Country` are populated throughout. Headline KPIs below (revenue, orders, customers, units) are computed on the **full dataset**, since they don't depend on `Date`. The revenue-trend and cohort-retention visuals are necessarily computed on the **date-complete subset only** — treat their absolute levels as directional, not exhaustive. This distinction matters, and burying it would make the analysis look more authoritative than the source data supports.

<br>

## 🔑 Key Metrics

<div align="center">

| Metric | Value |
|---|---:|
| **Total Revenue** | £10,406,565.54 |
| **Total Orders** | 19,948 |
| **Unique Customers** | 4,336 |
| **Units Sold** | 5,431,930 |
| **Average Order Value** | £521.68 |
| **Revenue per Unit** | £1.92 |
| **Active Markets** | 38 countries |
| **Unique SKUs** | 3,834 |
| **Analysis Window** | Jan 2010 – Dec 2011 |

</div>

<br>

## 🧭 Headline Findings

- **Revenue is heavily UK-concentrated.** The United Kingdom accounts for **84.3%** of total revenue; the next nine markets combined (Netherlands, EIRE, Germany, France, Australia, Spain, Switzerland, Belgium, Sweden) contribute the remaining international share. This is a classic "home-market dependency" profile — international expansion is a lever, not a rounding error.
- **Retention is real but decays fast, then re-engages seasonally.** First-month repurchase rates in the ~5–15% range are typical for non-subscription retail, but several cohorts show a **rebound around months 9–12**, consistent with gift-driven seasonal buying (this is a gift/homeware catalog — think Christmas and event-driven repurchase).
- **Returning customers, not acquisition, drive the business.** Returning customers generate **86.8%** of revenue versus **13.2%** from first-time buyers — retention economics matter more than top-of-funnel volume here.
- **Revenue is not evenly spread across the catalog.** A small set of SKUs (postage/freight lines, the Regency Cake Stand, the White Hanging Heart T-Light Holder) account for a disproportionate share of top-line revenue — a signal for inventory and marketing prioritization.

<br>

## 🗺️ Revenue Geography

<p align="center">
  <img src="assets/03_top_countries_revenue.png" alt="Top international markets by revenue, excluding UK" width="85%">
</p>

<p align="center"><sub>UK excluded here (it dwarfs every other market at 84.3% of revenue) so the international mix is actually legible.</sub></p>

<br>

## 🔁 Customer Cohort Retention

The core analytical centerpiece: customers are grouped into monthly cohorts by the date of their first purchase, then tracked forward to measure what share of each cohort is still buying in each subsequent month.

<p align="center">
  <img src="assets/02_cohort_retention_heatmap.png" alt="Customer cohort retention heatmap" width="100%">
</p>

**Reading the heatmap:** each row is a cohort (customers acquired that month); each column is months-since-first-purchase; each cell is the percentage of that cohort still active. Column 0 is always 100% by definition — it's the baseline everything else is measured against.

<br>

## 👥 New vs. Returning Revenue

<p align="center">
  <img src="assets/05_new_vs_returning_revenue.png" alt="Revenue share by customer type" width="55%">
</p>

<br>

## 🏆 Top Products by Revenue

<p align="center">
  <img src="assets/04_top_products_revenue.png" alt="Top 10 products by revenue" width="100%">
</p>

<br>

## 📁 Repository Structure

```
.
├── README.md                                    ← you are here
├── online_retail_cleaned.csv                    ← cleaned, analysis-ready transaction data
├── product_analytics_cohort_analysis.sql        ← SQL: KPIs, cohort tables, RFM-ready aggregates
├── product_analytics_cohort_analysis.ipynb      ← Python: cleaning, EDA, cohort & RFM analysis, charts
├── Product_Analytics_Cohort_Analysis.pbix       ← Power BI: interactive stakeholder dashboard
└── assets/                                      ← charts referenced in this README
```

<br>

## 🗄️ SQL Analysis

`product_analytics_cohort_analysis.sql` is the analytical backbone — every number in this README traces back to a query in this file. It's organized as a progressive build, not a flat script:

1. **Data validation** — row counts, null audits per column, date range sanity checks
2. **Headline KPIs** — revenue, orders, customers, units, AOV, revenue-per-unit, active markets, all in one summary query
3. **Time-series decomposition** — monthly revenue, orders, AOV, and month-over-month growth % using `LAG()` window functions
4. **Segmentation** — revenue by country, by product, by customer, each with a `LIMIT 10` "leaderboard" variant and an unbounded variant for downstream tooling
5. **Cohort engine** — built with temp tables (`cohort_data_temp`, `cohort_active_temp`) that assign each customer a `cohort_month` via `MIN(order_date) OVER (PARTITION BY customer_id)`, compute `month_number` as the calendar-month offset, then pivot into a retention percentage using `MAX() OVER (PARTITION BY cohort_month)` as the cohort-size denominator

Designed to run against PostgreSQL (uses `DATE_TRUNC`, `TO_CHAR`, `NULLIF`, and window functions throughout); portable to Snowflake or BigQuery with minor date-function substitutions.

<br>

## 🐍 Python Analysis

`product_analytics_cohort_analysis.ipynb` covers the full workflow end-to-end using `pandas`, `numpy`, `matplotlib`, and `seaborn`:

- **Cleaning** — deduplication, null audits, isolating cancelled orders (`InvoiceNo` starting with `C`) from genuine sales, reconciling a `Calculated Revenue` field against the source `Total Revenue` to catch discrepancies
- **New vs. returning classification** — tags each transaction by comparing its month against the customer's first-purchase month
- **Cohort retention** — the same cohort-index logic as the SQL file, independently implemented in `pandas`, pivoted into a retention matrix and rendered as a `seaborn` heatmap
- **RFM segmentation** — Recency, Frequency, and Monetary value computed per customer and scored into quintiles (`pd.qcut`) to produce an `RFM Score` usable for lifecycle marketing segmentation
- **Product & market analysis** — top products by revenue and by units, a revenue-vs-units-vs-orders scatter to separate high-price/low-volume items from high-volume/low-price items, and top markets by revenue
- **Correlation diagnostics** — a quick sanity heatmap across quantity, unit price, and revenue

<br>

## 📈 Power BI Dashboard

`Product_Analytics_Cohort_Analysis.pbix` packages the analysis into a self-service report for non-technical stakeholders — filterable by date range, country, and customer type, with the cohort retention matrix, KPI cards, and product/market breakdowns as interactive visuals. Open it in [Power BI Desktop](https://www.microsoft.com/en-us/power-platform/products/power-bi/downloads) (free) to explore.

<br>

## 🚀 Getting Started

**SQL**
```bash
# Load the cleaned CSV into your warehouse/table of choice, then run:
psql -d your_database -f product_analytics_cohort_analysis.sql
```

**Python**
```bash
pip install pandas numpy matplotlib seaborn jupyter
jupyter notebook product_analytics_cohort_analysis.ipynb
```

**Power BI**
```
Open Product_Analytics_Cohort_Analysis.pbix in Power BI Desktop → Refresh data source → Explore
```

<br>

## 🛠️ Methodology Notes

- **Cancellations excluded from sales metrics.** Orders where `InvoiceNo` starts with `"C"` are refunds/cancellations and are excluded from revenue, AOV, and cohort calculations to avoid double-counting or negative-revenue artifacts.
- **Cohort assignment is at the customer level, not the order level.** A customer's cohort is fixed at their earliest valid-dated transaction; all subsequent activity is measured relative to that anchor.
- **AOV is revenue-per-invoice, not revenue-per-customer.** A single customer can generate multiple invoices; AOV reflects transaction size, not customer lifetime value.
- **RFM quintiles are dataset-relative.** Scores of 1–5 are computed via quantile binning on this specific customer base — they are not calibrated against an external retail benchmark.

<br>

## 👤 Author

**Khusi Khanra**
Product / Data Analyst — SQL, Python, and Power BI

Feel free to connect, fork this repo, or reach out with feedback.

<br>

## 📄 License

Released under the [MIT License](https://opensource.org/licenses/MIT). The underlying transactional data is a cleaned derivative of the publicly available UCI "Online Retail" dataset and is provided here for educational and portfolio purposes.

<br>

<div align="center">
<sub>Built with SQL, Python, and Power BI · Analysis window: Jan 2010 – Dec 2011</sub>
</div>
