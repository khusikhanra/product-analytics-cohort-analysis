SELECT COUNT(*) AS total_rows
FROM online_retail;

SELECT *
FROM online_retail
LIMIT 10;

SELECT
    COUNT(*) AS total_rows,
    COUNT(invoice_no) AS invoice_count,
    COUNT(stock_code) AS stock_code_count,
    COUNT(description) AS description_count,
    COUNT(customer_id) AS customer_count,
    COUNT(country) AS country_count,
    COUNT(order_date) AS date_count,
    COUNT(total_revenue) AS revenue_count
FROM online_retail;

SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date
FROM online_retail;

SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date
FROM online_retail;

SELECT
    ROUND(SUM(total_revenue), 2) AS total_revenue
FROM online_retail;

SELECT
    COUNT(DISTINCT invoice_no) AS total_orders
FROM online_retail;

SELECT
    COUNT(DISTINCT customer_id) AS total_customers
FROM online_retail;

SELECT
    SUM(quantity) AS total_units
FROM online_retail;

SELECT
    ROUND(
        SUM(total_revenue) / NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS average_order_value
FROM online_retail;

SELECT
    ROUND(
        SUM(total_revenue) / NULLIF(SUM(quantity), 0),
        2
    ) AS average_revenue_per_unit
FROM online_retail;

SELECT
    COUNT(DISTINCT country) AS active_countries
FROM online_retail;

SELECT
    ROUND(SUM(total_revenue), 2) AS total_revenue,
    COUNT(DISTINCT invoice_no) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS total_units,
    ROUND(
        SUM(total_revenue) /
        NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS average_order_value,
    ROUND(
        SUM(total_revenue) /
        NULLIF(SUM(quantity), 0),
        2
    ) AS average_revenue_per_unit,
    COUNT(DISTINCT country) AS active_countries
FROM online_retail;

SELECT
    country,
    ROUND(SUM(total_revenue), 2) AS total_revenue
FROM online_retail
GROUP BY country
ORDER BY total_revenue DESC;

SELECT
    country,
    ROUND(SUM(total_revenue), 2) AS total_revenue
FROM online_retail
GROUP BY country
ORDER BY total_revenue DESC
LIMIT 10;

SELECT
    DATE_TRUNC('month', order_date) AS month,
    ROUND(SUM(total_revenue), 2) AS total_revenue
FROM online_retail
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;

SELECT
    TO_CHAR(order_date, 'YYYY-MM') AS month,
    ROUND(SUM(total_revenue), 2) AS total_revenue
FROM online_retail
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY month;

SELECT
    TO_CHAR(order_date, 'YYYY-MM') AS month,
    ROUND(SUM(total_revenue), 2) AS revenue,
    COUNT(DISTINCT invoice_no) AS orders,
    COUNT(DISTINCT customer_id) AS customers,
    SUM(quantity) AS units
FROM online_retail
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY month;

SELECT
    TO_CHAR(order_date, 'YYYY-MM') AS month,
    ROUND(SUM(total_revenue), 2) AS revenue,
    COUNT(DISTINCT invoice_no) AS orders,
    ROUND(
        SUM(total_revenue) /
        NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS average_order_value
FROM online_retail
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY month;

WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', order_date) AS month,
        SUM(total_revenue) AS revenue
    FROM online_retail
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    TO_CHAR(month, 'YYYY-MM') AS month,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        LAG(revenue) OVER (ORDER BY month),
        2
    ) AS previous_month_revenue,
    ROUND(
        (
            revenue - LAG(revenue) OVER (ORDER BY month)
        )
        / NULLIF(
            LAG(revenue) OVER (ORDER BY month),
            0
        ) * 100,
        2
    ) AS revenue_growth_pct
FROM monthly_revenue
ORDER BY month;

SELECT
    description,
    ROUND(SUM(total_revenue), 2) AS total_revenue
FROM online_retail
GROUP BY description
ORDER BY total_revenue DESC;

SELECT
    description,
    ROUND(SUM(total_revenue), 2) AS total_revenue
FROM online_retail
GROUP BY description
ORDER BY total_revenue DESC
LIMIT 10;

SELECT
    description,
    ROUND(SUM(total_revenue), 2) AS revenue,
    SUM(quantity) AS units,
    COUNT(DISTINCT invoice_no) AS orders,
    ROUND(
        SUM(total_revenue) /
        NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS aov
FROM online_retail
GROUP BY description
ORDER BY revenue DESC;

SELECT
    description,
    ROUND(SUM(total_revenue), 2) AS revenue,
    SUM(quantity) AS units,
    COUNT(DISTINCT invoice_no) AS orders,
    ROUND(
        SUM(total_revenue) /
        NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS aov
FROM online_retail
GROUP BY description
ORDER BY revenue DESC
LIMIT 10;

SELECT
    customer_id,
    ROUND(SUM(total_revenue), 2) AS revenue,
    COUNT(DISTINCT invoice_no) AS orders,
    SUM(quantity) AS units
FROM online_retail
WHERE customer_id IS NOT NULL
GROUP BY customer_id
ORDER BY revenue DESC
LIMIT 10;

SELECT
    customer_id,
    ROUND(SUM(total_revenue), 2) AS revenue,
    COUNT(DISTINCT invoice_no) AS orders,
    ROUND(
        SUM(total_revenue) /
        NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS aov
FROM online_retail
WHERE customer_id IS NOT NULL
GROUP BY customer_id
ORDER BY revenue DESC;

WITH first_purchase AS (
    SELECT
        customer_id,
        MIN(order_date) AS first_purchase_date
    FROM online_retail
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)

SELECT COUNT(*) AS total_rows
FROM online_retail;

SELECT
    customer_id,
    MIN(order_date) AS first_purchase_date
FROM online_retail
WHERE customer_id IS NOT NULL
GROUP BY customer_id
ORDER BY customer_id
LIMIT 20;

SELECT
    customer_type,
    COUNT(DISTINCT customer_id) AS customers
FROM (
    SELECT
        o.customer_id,
        CASE
            WHEN o.order_date = (
                SELECT MIN(o2.order_date)
                FROM online_retail AS o2
                WHERE o2.customer_id = o.customer_id
            )
            THEN 'New Customer'
            ELSE 'Returning Customer'
        END AS customer_type
    FROM online_retail AS o
    WHERE o.customer_id IS NOT NULL
) AS customer_status
GROUP BY customer_type
ORDER BY customer_type;

SELECT
    country,
    ROUND(SUM(total_revenue), 2) AS revenue,
    COUNT(DISTINCT invoice_no) AS orders,
    COUNT(DISTINCT customer_id) AS customers,
    SUM(quantity) AS units
FROM online_retail
GROUP BY country
ORDER BY revenue DESC;

SELECT
    country,
    ROUND(SUM(total_revenue), 2) AS revenue,
    COUNT(DISTINCT invoice_no) AS orders,
    COUNT(DISTINCT customer_id) AS customers
FROM online_retail
GROUP BY country
ORDER BY revenue DESC
LIMIT 10;

SELECT
    country,
    ROUND(SUM(total_revenue), 2) AS revenue,
    ROUND(
        SUM(total_revenue)
        / SUM(SUM(total_revenue)) OVER () * 100,
        2
    ) AS revenue_share_pct
FROM online_retail
GROUP BY country
ORDER BY revenue DESC;

SELECT
    description,
    ROUND(SUM(total_revenue), 2) AS revenue
FROM online_retail
GROUP BY description
ORDER BY revenue DESC
LIMIT 10;

SELECT
    description,
    ROUND(SUM(total_revenue), 2) AS revenue,
    SUM(quantity) AS units,
    COUNT(DISTINCT invoice_no) AS orders,
    ROUND(
        SUM(total_revenue)
        / NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS aov
FROM online_retail
GROUP BY description
ORDER BY revenue DESC
LIMIT 10;

SELECT
    customer_id,
    ROUND(SUM(total_revenue), 2) AS revenue,
    COUNT(DISTINCT invoice_no) AS orders,
    SUM(quantity) AS units
FROM online_retail
WHERE customer_id IS NOT NULL
GROUP BY customer_id
ORDER BY revenue DESC
LIMIT 10;

SELECT
    customer_id,
    ROUND(SUM(total_revenue), 2) AS revenue,
    COUNT(DISTINCT invoice_no) AS orders,
    ROUND(
        SUM(total_revenue)
        / NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS aov
FROM online_retail
WHERE customer_id IS NOT NULL
GROUP BY customer_id
ORDER BY revenue DESC;

DROP TABLE IF EXISTS cohort_data_temp;

CREATE TEMP TABLE cohort_data_temp AS
SELECT
    o.customer_id,
    DATE_TRUNC(
        'month',
        MIN(o.order_date) OVER (
            PARTITION BY o.customer_id
        )
    ) AS cohort_month,
    DATE_TRUNC(
        'month',
        o.order_date
    ) AS purchase_month
FROM online_retail AS o
WHERE o.customer_id IS NOT NULL;

SELECT *
FROM cohort_data_temp
LIMIT 20;

SELECT
    customer_id,
    cohort_month,
    purchase_month
FROM cohort_data_temp
LIMIT 20;

SELECT COUNT(*) AS total_rows
FROM online_retail;

SELECT
    cohort_month,
    purchase_month,
    (
        EXTRACT(YEAR FROM purchase_month) * 12
        + EXTRACT(MONTH FROM purchase_month)
        - EXTRACT(YEAR FROM cohort_month) * 12
        - EXTRACT(MONTH FROM cohort_month)
    ) AS month_number
FROM cohort_data_temp;

SELECT
    cohort_month,
    purchase_month,
    month_number,
    COUNT(DISTINCT customer_id) AS active_customers
FROM (
    SELECT
        customer_id,
        cohort_month,
        purchase_month,
        (
            EXTRACT(YEAR FROM purchase_month) * 12
            + EXTRACT(MONTH FROM purchase_month)
            - EXTRACT(YEAR FROM cohort_month) * 12
            - EXTRACT(MONTH FROM cohort_month)
        ) AS month_number
    FROM cohort_data_temp
) AS cohort_month_data
GROUP BY
    cohort_month,
    purchase_month,
    month_number;

DROP TABLE IF EXISTS cohort_active_temp;

CREATE TEMP TABLE cohort_active_temp AS
SELECT
    cohort_month,
    purchase_month,
    (
        EXTRACT(YEAR FROM purchase_month) * 12
        + EXTRACT(MONTH FROM purchase_month)
        - EXTRACT(YEAR FROM cohort_month) * 12
        - EXTRACT(MONTH FROM cohort_month)
    ) AS month_number,
    COUNT(DISTINCT customer_id) AS active_customers
FROM cohort_data_temp
GROUP BY
    cohort_month,
    purchase_month;

SELECT *
FROM cohort_active_temp
LIMIT 20;

SELECT cohort_month, purchase_month, month_number, active_customers,
ROUND(
    active_customers::NUMERIC /
    MAX(
        CASE
            WHEN month_number = 0 THEN active_customers
        END
    ) OVER (PARTITION BY cohort_month) * 100,
    2
) AS retention_percentage
FROM cohort_active_temp;

SELECT *
FROM cohort_active_temp;

SELECT
    cohort_month,
    purchase_month,
    month_number,
    active_customers
FROM cohort_active_temp;

SELECT
    cohort_month,
    purchase_month,
    month_number,
    active_customers,
    ROUND(
        active_customers::NUMERIC
        /
        MAX(
            CASE
                WHEN month_number = 0
                THEN active_customers
            END
        ) OVER (
            PARTITION BY cohort_month
        )
        * 100,
        2
    ) AS retention_percentage
FROM cohort_active_temp;

SELECT
    ROUND(SUM(total_revenue), 2) AS total_revenue,
    COUNT(DISTINCT invoice_no) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS total_units,
    ROUND(
        SUM(total_revenue)
        / NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS average_order_value,
    ROUND(
        SUM(total_revenue)
        / NULLIF(SUM(quantity), 0),
        2
    ) AS average_revenue_per_unit,
    COUNT(DISTINCT country) AS active_countries
FROM online_retail;

SELECT
    ROUND(SUM(total_revenue), 2) AS total_revenue,
    COUNT(DISTINCT invoice_no) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS total_units,
    ROUND(
        SUM(total_revenue)
        / NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS average_order_value,
    ROUND(
        SUM(total_revenue)
        / NULLIF(SUM(quantity), 0),
        2
    ) AS average_revenue_per_unit,
    COUNT(DISTINCT country) AS active_countries
FROM online_retail;

