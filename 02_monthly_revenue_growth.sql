-- ============================================================================
-- 02_monthly_revenue_growth.sql
-- Monthly Revenue, Profit Margin, AOV, MoM Growth % & 3-Month Rolling Avg
-- Techniques: CTEs, Aggregations, LAG() & AVG() OVER Window Functions
-- ============================================================================

WITH monthly_metrics AS (
    SELECT
        DATE_TRUNC('month', order_date)::DATE AS order_month,
        ROUND(SUM(sales), 2) AS revenue,
        ROUND(SUM(profit), 2) AS profit,
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(DISTINCT customer_id) AS active_customers,
        ROUND(SUM(sales) / NULLIF(COUNT(DISTINCT order_id), 0), 2) AS avg_order_value
    FROM fact_orders
    GROUP BY DATE_TRUNC('month', order_date)
),
with_window AS (
    SELECT
        order_month,
        revenue,
        profit,
        ROUND(profit * 100.0 / NULLIF(revenue, 0), 2) AS profit_margin_pct,
        total_orders,
        active_customers,
        avg_order_value,
        LAG(revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
        ROUND(
            AVG(revenue) OVER (ORDER BY order_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),
            2
        ) AS rolling_3m_avg_revenue
    FROM monthly_metrics
)
SELECT
    TO_CHAR(order_month, 'YYYY-MM') AS order_month,
    revenue,
    profit,
    profit_margin_pct,
    total_orders,
    active_customers,
    avg_order_value,
    prev_month_revenue,
    ROUND((revenue - prev_month_revenue) * 100.0 / NULLIF(prev_month_revenue, 0), 2) AS mom_growth_pct,
    rolling_3m_avg_revenue
FROM with_window
ORDER BY order_month;
