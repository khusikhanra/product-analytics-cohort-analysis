/* =====================================================================
   Product Analytics & Cohort Analysis  |  PostgreSQL
   Author: Khusi Khanra

   Run order: 0 (load) -> 1 (validate) -> 2 (KPIs) -> 3 (time series)
              -> 4 (segmentation) -> 5 (customers) -> 6 (cohorts) -> 7 (RFM)

   Convention: every business metric reads from the view completed_sales,
   so cancellations never leak into revenue, orders or retention.
   ===================================================================== */


/* ---------------------------------------------------------------------
   0. LOAD
   Unzip online_retail_cleaned.zip first, then from psql:
       \copy online_retail FROM 'online_retail_cleaned.csv' CSV HEADER
   --------------------------------------------------------------------- */
DROP VIEW  IF EXISTS completed_sales;
DROP TABLE IF EXISTS online_retail;

CREATE TABLE online_retail (
    invoice_no    TEXT,
    stock_code    TEXT,
    description   TEXT,
    quantity      INTEGER,
    unit_price    NUMERIC,          -- keep full precision: a few prices are 0.001
    customer_id   NUMERIC,          -- may be NULL
    country       TEXT,
    order_date    DATE,
    total_revenue NUMERIC
);

-- \copy online_retail FROM 'online_retail_cleaned.csv' CSV HEADER

-- Completed sale: not a cancellation, positive quantity and price.
-- DISTINCT drops the one exact duplicate row in the source.
CREATE VIEW completed_sales AS
SELECT DISTINCT *
FROM online_retail
WHERE invoice_no NOT LIKE 'C%'
  AND quantity   > 0
  AND unit_price > 0;


/* ---------------------------------------------------------------------
   1. DATA VALIDATION
   --------------------------------------------------------------------- */
-- Row counts, date range, nulls (raw table)
SELECT COUNT(*)                                     AS raw_rows,
       MIN(order_date)                              AS first_date,
       MAX(order_date)                              AS last_date,
       COUNT(*) FILTER (WHERE order_date  IS NULL)  AS null_dates,
       COUNT(*) FILTER (WHERE customer_id IS NULL)  AS null_customer_ids,
       COUNT(*) FILTER (WHERE description IS NULL)  AS null_descriptions,
       COUNT(*) FILTER (WHERE invoice_no LIKE 'C%') AS cancelled_rows
FROM online_retail;

-- Stored revenue should equal quantity x price
SELECT COUNT(*) AS mismatched_rows
FROM online_retail
WHERE ABS(total_revenue - quantity * unit_price) > 0.01;


/* ---------------------------------------------------------------------
   2. HEADLINE KPIs
   --------------------------------------------------------------------- */
SELECT ROUND(SUM(total_revenue), 2)                          AS revenue,
       COUNT(DISTINCT invoice_no)                            AS orders,
       COUNT(DISTINCT customer_id)                           AS identified_customers,
       SUM(quantity)                                         AS units,
       ROUND(SUM(total_revenue) / COUNT(DISTINCT invoice_no), 2) AS avg_order_value,
       ROUND(SUM(total_revenue) / SUM(quantity), 2)          AS revenue_per_unit,
       COUNT(DISTINCT country)                               AS country_labels,
       COUNT(DISTINCT stock_code)                            AS products
FROM completed_sales;

-- Share of revenue with no customer ID, and UK share
SELECT ROUND(100.0 * SUM(total_revenue) FILTER (WHERE customer_id IS NULL)
             / SUM(total_revenue), 1)                        AS pct_revenue_anonymous,
       ROUND(100.0 * SUM(total_revenue) FILTER (WHERE country = 'United Kingdom')
             / SUM(total_revenue), 1)                        AS pct_revenue_uk
FROM completed_sales;


/* ---------------------------------------------------------------------
   3. TIME SERIES: monthly revenue with month-on-month growth
   (December 2011 holds only nine days, so its growth is not meaningful)
   --------------------------------------------------------------------- */
WITH monthly AS (
    SELECT DATE_TRUNC('month', order_date)::DATE AS month,
           SUM(total_revenue)                    AS revenue,
           COUNT(DISTINCT invoice_no)            AS orders
    FROM completed_sales
    GROUP BY 1
)
SELECT TO_CHAR(month, 'YYYY-MM')                                  AS month,
       ROUND(revenue, 2)                                          AS revenue,
       orders,
       ROUND(revenue / orders, 2)                                 AS avg_order_value,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / NULLIF(LAG(revenue) OVER (ORDER BY month), 0), 1)  AS mom_growth_pct
FROM monthly
ORDER BY month;


/* ---------------------------------------------------------------------
   4. SEGMENTATION: countries and products
   --------------------------------------------------------------------- */
-- Top 10 countries by revenue, with share of total
SELECT country,
       ROUND(SUM(total_revenue), 2)                                    AS revenue,
       COUNT(DISTINCT invoice_no)                                      AS orders,
       COUNT(DISTINCT customer_id)                                     AS customers,
       ROUND(100.0 * SUM(total_revenue) / SUM(SUM(total_revenue)) OVER (), 2) AS pct_of_revenue
FROM completed_sales
GROUP BY country
ORDER BY revenue DESC
LIMIT 10;

-- Top 10 products, net of cancellations, merchandise only
-- (stock codes starting with a digit; this excludes postage, manual entries and fees)
SELECT description,
       ROUND(SUM(total_revenue), 0) AS net_revenue
FROM (SELECT DISTINCT * FROM online_retail) AS r
WHERE stock_code ~ '^[0-9]'
  AND description IS NOT NULL
GROUP BY description
ORDER BY net_revenue DESC
LIMIT 10;


/* ---------------------------------------------------------------------
   5. CUSTOMERS: concentration and repeat behaviour
   --------------------------------------------------------------------- */
-- Revenue share of the top 10% and top 20% of identified customers
WITH customer_revenue AS (
    SELECT customer_id,
           SUM(total_revenue) AS revenue,
           NTILE(10) OVER (ORDER BY SUM(total_revenue) DESC) AS decile
    FROM completed_sales
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
),
deciles AS (
    SELECT decile,
           COUNT(*)     AS customers,
           SUM(revenue) AS revenue
    FROM customer_revenue
    GROUP BY decile
)
SELECT decile,
       customers,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 1)                            AS pct_of_revenue,
       ROUND(100.0 * SUM(revenue) OVER (ORDER BY decile) / SUM(revenue) OVER (), 1) AS cumulative_pct
FROM deciles
ORDER BY decile;

-- Share of customers with two or more orders
SELECT ROUND(100.0 * COUNT(*) FILTER (WHERE orders >= 2) / COUNT(*), 1) AS pct_repeat_customers
FROM (SELECT customer_id, COUNT(DISTINCT invoice_no) AS orders
      FROM completed_sales
      WHERE customer_id IS NOT NULL
      GROUP BY customer_id) AS c;

-- New vs returning revenue by month (new = the customer's first purchase month)
WITH customer_months AS (
    SELECT customer_id,
           DATE_TRUNC('month', order_date)::DATE AS purchase_month,
           MIN(DATE_TRUNC('month', order_date)::DATE) OVER (PARTITION BY customer_id) AS first_month,
           total_revenue
    FROM completed_sales
    WHERE customer_id IS NOT NULL
)
SELECT TO_CHAR(purchase_month, 'YYYY-MM') AS month,
       ROUND(SUM(total_revenue) FILTER (WHERE purchase_month  = first_month), 2) AS new_customer_revenue,
       ROUND(SUM(total_revenue) FILTER (WHERE purchase_month <> first_month), 2) AS returning_customer_revenue
FROM customer_months
GROUP BY purchase_month
ORDER BY purchase_month;


/* ---------------------------------------------------------------------
   6. COHORT RETENTION
   A cohort is the month of a customer's first completed purchase.
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS cohort_data_temp;
CREATE TEMP TABLE cohort_data_temp AS
SELECT customer_id,
       DATE_TRUNC('month', order_date)::DATE AS purchase_month,
       MIN(DATE_TRUNC('month', order_date)::DATE) OVER (PARTITION BY customer_id) AS cohort_month
FROM completed_sales
WHERE customer_id IS NOT NULL;

DROP TABLE IF EXISTS cohort_active_temp;
CREATE TEMP TABLE cohort_active_temp AS
SELECT cohort_month,
       (EXTRACT(YEAR  FROM AGE(purchase_month, cohort_month)) * 12
      + EXTRACT(MONTH FROM AGE(purchase_month, cohort_month)))::INT AS month_number,
       COUNT(DISTINCT customer_id)                                   AS active_customers
FROM cohort_data_temp
GROUP BY cohort_month, 2;

-- Retention matrix in long form: one row per cohort and month
SELECT TO_CHAR(cohort_month, 'YYYY-MM') AS cohort,
       month_number,
       active_customers,
       ROUND(100.0 * active_customers
             / MAX(active_customers) FILTER (WHERE month_number = 0)
                 OVER (PARTITION BY cohort_month), 1) AS retention_pct
FROM cohort_active_temp
ORDER BY cohort_month, month_number;

-- Weighted retention at months 1, 3 and 6, excluding the partial December 2011 month.
-- Only cohorts old enough to have reached month k count towards month k.
WITH full_months AS (
    SELECT cohort_month,
           (EXTRACT(YEAR FROM AGE(DATE '2011-11-01', cohort_month)) * 12
          + EXTRACT(MONTH FROM AGE(DATE '2011-11-01', cohort_month)))::INT AS max_month
    FROM (SELECT DISTINCT cohort_month FROM cohort_active_temp) AS c
),
sizes AS (
    SELECT cohort_month, active_customers AS cohort_size
    FROM cohort_active_temp
    WHERE month_number = 0
)
SELECT k AS month_number,
       ROUND(100.0 * SUM(a.active_customers)
             / SUM(s.cohort_size), 1) AS weighted_retention_pct
FROM (VALUES (1), (3), (6)) AS m(k)
JOIN full_months f ON f.max_month >= m.k
JOIN sizes s       ON s.cohort_month = f.cohort_month
JOIN cohort_active_temp a ON a.cohort_month = f.cohort_month AND a.month_number = m.k
GROUP BY k
ORDER BY k;


/* ---------------------------------------------------------------------
   7. RFM SEGMENTATION
   Recency is measured from the day after the last date in the data.
   --------------------------------------------------------------------- */
WITH rfm_base AS (
    SELECT customer_id,
           (SELECT MAX(order_date) + 1 FROM completed_sales) - MAX(order_date) AS recency,
           COUNT(DISTINCT invoice_no)                                           AS frequency,
           SUM(total_revenue)                                                   AS monetary
    FROM completed_sales
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
),
scored AS (
    SELECT *,
           6 - NTILE(5) OVER (ORDER BY recency, customer_id)   AS r,
           NTILE(5) OVER (ORDER BY frequency, customer_id)      AS f
    FROM rfm_base
),
segmented AS (
    SELECT *,
           CASE WHEN r >= 4 AND f >= 4 THEN 'Champions'
                WHEN r >= 3 AND f >= 3 THEN 'Loyal'
                WHEN r >= 4 AND f <= 2 THEN 'New / promising'
                WHEN r <= 2 AND f >= 3 THEN 'At risk'
                WHEN r <= 2 AND f <= 2 THEN 'Hibernating'
                ELSE 'Needs attention' END AS segment
    FROM scored
)
SELECT segment,
       COUNT(*)                                                    AS customers,
       ROUND(SUM(monetary), 0)                                     AS revenue,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)          AS pct_customers,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS pct_revenue
FROM segmented
GROUP BY segment
ORDER BY revenue DESC;
