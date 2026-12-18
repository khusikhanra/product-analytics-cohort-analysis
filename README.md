<div align="center">

# 📊 Product Analytics & Cohort Analysis

**An end-to-end Product Analytics & Cohort Analysis project built using Python, PostgreSQL/SQL, and Power BI to analyze revenue, customers, products, countries, and retention.**

[![Python](https://img.shields.io/badge/Python-Pandas%20%7C%20NumPy%20%7C%20Matplotlib-3776AB?logo=python&logoColor=white)](#python)
[![SQL](https://img.shields.io/badge/SQL-PostgreSQL-336791?logo=postgresql&logoColor=white)](#postgresql--sql)
[![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)](#power-bi)
[![Status](https://img.shields.io/badge/Status-Complete-2E7D32)](#)
[![License](https://img.shields.io/badge/License-MIT-lightgrey)](#-license)

**Developed by [Khusi Khanra](#-author)**

</div>

<br>

<p align="center">
  <img width="1622" height="723" alt="monthly_revenue_trend" src="https://github.com/user-attachments/assets/1f97e937-b1dc-47ed-a057-6b9125b96922" />

</p>

<br>

## Project Overview

This project analyzes transactional online retail data and transforms it into actionable business insights through three analytical layers:

| Layer | Tool | Purpose |
|---|---|---|
| **Data Analysis & Cleaning** | Python | Data cleaning, validation, transformation, and exploratory analysis |
| **Business Analysis** | PostgreSQL / SQL | KPI, revenue, customer, product, and cohort analysis |
| **Interactive Reporting** | Power BI | Interactive dashboard and business insights |

### Key Objectives

- Analyze overall business performance
- Track revenue trends
- Identify high-performing products and countries
- Analyze new vs. returning customers
- Understand customer acquisition patterns
- Measure customer cohort retention
- Evaluate product performance
- Present insights through an interactive Power BI dashboard

<br>

## ⚠️ A Note on Data Quality

Before the numbers — an honest flag, because a good analysis discloses its own limitations rather than hiding them.

The `Date` field in the source export is populated for only **42.9%** of valid line items (222,765 of 518,967 rows), while `Total Revenue`, `CustomerID`, and `Country` are populated throughout. This project handles that split deliberately:

- **KPIs that don't depend on `Date`** (total revenue, orders, customers, units, AOV, active countries) are computed on the **full dataset**.
- **Time-dependent views** (the revenue trend and cohort retention analysis) are necessarily computed on the **date-complete subset only**. Treat their absolute levels as directional, not exhaustive — the shape and pattern are reliable, the exact totals in those specific views are not the whole picture.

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
| **Average Revenue per Unit** | £1.92 |
| **Active Countries** | 38 |
| **Unique Products (SKUs)** | 3,834 |
| **Analysis Window** | Jan 2010 – Dec 2011 |

</div>

<br>

## ❓ Business Questions Answered

### Revenue & Business Performance
| Question | Answer |
|---|---|
| What is the total revenue? | **£10,406,565.54** |
| How many orders were placed? | **19,948** |
| How many unique customers are there? | **4,336** |
| How many units were sold? | **5,431,930** |
| What is the Average Order Value? | **£521.68** |
| What is the Average Revenue per Unit? | **£1.92** |
| How many active countries are represented? | **38** |

### Customer Analytics
| Question | Answer |
|---|---|
| How many customers are new vs. returning (by revenue)? | New: **13.2%** · Returning: **86.8%** of revenue |
| How does customer retention change across cohorts? | First-month repurchase typically **5–15%**, with a seasonal rebound around months 9–12 (see [cohort heatmap](#-customer-cohort-retention)) |
| How does customer acquisition change over time? | See the [monthly revenue trend](#project-overview) — acquisition and repeat activity both scale sharply from late 2010 into 2011 |

### Product Analytics
| Question | Answer |
|---|---|
| Which products generate the highest revenue? | Dotcom Postage, Regency Cakestand 3 Tier, White Hanging Heart T-Light Holder — see [chart](#-top-products-by-revenue) |
| Which products sell the most units? | See the notebook's units-sold ranking (`top_products_units`) |
| How do revenue, units, orders, and AOV compare across products? | See the revenue-vs-units-vs-orders scatter in the notebook — separates high-price/low-volume from high-volume/low-price SKUs |

### Geographic Analysis
| Question | Answer |
|---|---|
| Which countries generate the highest revenue? | United Kingdom, by a wide margin — see [chart](#️-revenue-geography) |
| How is revenue distributed across countries? | **84.3%** UK, **15.7%** spread across 37 other markets |
| Which countries contribute most internationally? | Netherlands, EIRE, Germany, France, Australia (ex-UK top 5) |

<br>

## 🗺️ Revenue Geography

<p align="center">
 <img width="1470" height="873" alt="top_countries_revenue" src="https://github.com/user-attachments/assets/0b175f0e-582c-4b9f-af79-228955ec1d55" />

</p>

<p align="center"><sub>UK excluded here — it accounts for 84.3% of total revenue and would flatten every other bar to invisibility on a shared axis.</sub></p>

<br>

## 🔁 Customer Cohort Retention

Customers are grouped into monthly cohorts by the date of their first purchase, then tracked forward to measure what share of each cohort is still buying in each subsequent month.

<p align="center">
 <img width="1817" height="1248" alt="cohort_retention_heatmap" src="https://github.com/user-attachments/assets/f9f23d4a-2ba9-46c1-a7ff-d048bb4f0df7" />


**Reading the heatmap:** each row is a cohort (customers acquired that month); each column is months-since-first-purchase; each cell is the % of that cohort still active. Column 0 is always 100% by definition — it's the baseline everything else is measured against.

<br>

## 👥 New vs. Returning Revenue

<p align="center">
 <img width="972" height="1023" alt="new_vs_returning_revenue" src="https://github.com/user-attachments/assets/93c5c586-c1f5-4f0d-ae64-f20055b0f37c" />

</p>

<br>

## 🏆 Top Products by Revenue

<p align="center">
  <img width="1473" height="873" alt="top_products_revenue" src="https://github.com/user-attachments/assets/26171184-a28e-4a19-972a-9f702a41eba8" />

</p>

<br>

## 🛠️ Tools & Technologies

### Python
- Pandas, NumPy, Matplotlib, Seaborn
- Data Cleaning & Validation
- Exploratory Data Analysis (EDA)
- Customer Analysis (New vs. Returning, RFM Segmentation)
- Product & Market Analysis

### PostgreSQL / SQL
- Aggregations & `GROUP BY`
- `CASE WHEN` logic
- Subqueries & Temp Tables
- Window Functions (`LAG()`, `SUM() OVER()`, `MAX() OVER()`)
- `DATE_TRUNC`, `EXTRACT`, `TO_CHAR`
- Customer, Product, and Cohort Analysis
- Retention Analysis

### Power BI
- Power Query (data shaping)
- Data Modeling & Relationships
- DAX measures
- KPI Cards, Line Charts, Bar Charts, Matrix Tables
- Cohort Retention Matrix
- Tooltips & Interactive Filters

<br>

## 🔄 Project Workflow

```text
Source Data (raw transactional CSV)
        ↓
Python — Data Cleaning & Exploratory Analysis
        ↓
Cleaned, Analysis-Ready Dataset
        ↓
PostgreSQL / SQL — Business & Cohort Analysis
        ↓
Business Metrics & Cohort Retention Tables
        ↓
Power BI — Data Model & DAX Measures
        ↓
Interactive Dashboard
        ↓
Business Insights & Recommendations
```

<br>

## 📁 Repository Structure

```
.
├── README.md                                    ← you are here
├── online_retail_cleaned.zip                    ← cleaned, analysis-ready transaction data
├── product_analytics_cohort_analysis.sql        ← SQL: KPIs, cohort tables, RFM-ready aggregates
├── product_analytics_cohort_analysis.ipynb      ← Python: cleaning, EDA, cohort & RFM analysis, charts
├── Product_Analytics_Cohort_Analysis.pbix       ← Power BI: interactive stakeholder dashboard
└── assets/                                      ← charts referenced in this README
```

<br>

## 🗄️ SQL Analysis — What's Inside

`product_analytics_cohort_analysis.sql` is the analytical backbone; every number in this README traces back to a query in this file:

1. **Data validation** — row counts, null audits per column, date range checks
2. **Headline KPIs** — revenue, orders, customers, units, AOV, revenue-per-unit, active markets, in one summary query
3. **Time-series decomposition** — monthly revenue, orders, AOV, and month-over-month growth % using `LAG()` window functions
4. **Segmentation** — revenue by country, product, and customer, with both leaderboard (`LIMIT 10`) and full unbounded variants
5. **Cohort engine** — built with temp tables (`cohort_data_temp`, `cohort_active_temp`) that assign each customer a `cohort_month` via `MIN(order_date) OVER (PARTITION BY customer_id)`, compute `month_number` as the calendar-month offset, then pivot into a retention % using `MAX() OVER (PARTITION BY cohort_month)` as the cohort-size denominator

Written for PostgreSQL (`DATE_TRUNC`, `TO_CHAR`, `NULLIF`, window functions throughout); portable to Snowflake or BigQuery with minor date-function substitutions.

<br>

## 🐍 Python Analysis — What's Inside

`product_analytics_cohort_analysis.ipynb` covers the full workflow end-to-end:

- **Cleaning** — deduplication, null audits, isolating cancelled orders (`InvoiceNo` starting with `C`) from genuine sales, reconciling a `Calculated Revenue` field against source `Total Revenue` to catch discrepancies
- **New vs. returning classification** — tags each transaction by comparing its month against the customer's first-purchase month
- **Cohort retention** — same cohort-index logic as the SQL file, independently implemented in `pandas`, pivoted into a retention matrix and rendered as a `seaborn` heatmap
- **RFM segmentation** — Recency, Frequency, and Monetary value per customer, scored into quintiles (`pd.qcut`) to produce an `RFM Score` for lifecycle marketing segmentation
- **Product & market analysis** — top products by revenue and units, a revenue-vs-units-vs-orders scatter, top markets by revenue
- **Correlation diagnostics** — a sanity heatmap across quantity, unit price, and revenue

<br>

## 📈 Power BI Dashboard

`Product_Analytics_Cohort_Analysis.pbix` packages the analysis into a self-service report for non-technical stakeholders — filterable by date range, country, and customer type, with KPI cards, the cohort retention matrix, and product/market breakdowns as interactive visuals. Open it in [Power BI Desktop](https://www.microsoft.com/en-us/power-platform/products/power-bi/downloads) (free) to explore.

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

## 🧾 Methodology Notes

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

Released under the [MIT License](https://opensource.org/licenses/MIT). The underlying transactional data is a cleaned derivative of the publicly available UCI "Online Retail" dataset, provided here for educational and portfolio purposes.

<br>

<div align="center">
<sub>Built with Python, PostgreSQL, and Power BI · Analysis window: Jan 2010 – Dec 2011</sub>
</div>
