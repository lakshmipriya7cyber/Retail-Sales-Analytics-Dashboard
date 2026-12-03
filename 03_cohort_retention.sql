-- ============================================================================
-- 03_cohort_retention.sql
-- Monthly Customer Cohort Retention Matrix (Months 0 to 11)
-- Techniques: Multi-stage CTEs, AGE() / EXTRACT() date math, Self-Joins
-- ============================================================================

WITH customer_first_order AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(order_date))::DATE AS cohort_month
    FROM fact_orders
    GROUP BY customer_id
),
customer_monthly_activity AS (
    SELECT DISTINCT
        f.customer_id,
        cfo.cohort_month,
        DATE_TRUNC('month', f.order_date)::DATE AS activity_month,
        (
            (EXTRACT(YEAR FROM DATE_TRUNC('month', f.order_date)) - EXTRACT(YEAR FROM cfo.cohort_month)) * 12
            + (EXTRACT(MONTH FROM DATE_TRUNC('month', f.order_date)) - EXTRACT(MONTH FROM cfo.cohort_month))
        )::INTEGER AS month_index
    FROM fact_orders f
    JOIN customer_first_order cfo ON f.customer_id = cfo.customer_id
),
cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_id) AS cohort_size
    FROM customer_first_order
    GROUP BY cohort_month
),
cohort_counts AS (
    SELECT
        cohort_month,
        month_index,
        COUNT(DISTINCT customer_id) AS retained_customers
    FROM customer_monthly_activity
    WHERE month_index BETWEEN 0 AND 11
    GROUP BY cohort_month, month_index
)
SELECT
    TO_CHAR(cc.cohort_month, 'YYYY-MM') AS cohort_month,
    cs.cohort_size,
    cc.month_index,
    cc.retained_customers,
    ROUND(cc.retained_customers * 100.0 / NULLIF(cs.cohort_size, 0), 1) AS retention_pct
FROM cohort_counts cc
JOIN cohort_sizes cs ON cc.cohort_month = cs.cohort_month
ORDER BY cc.cohort_month, cc.month_index;
