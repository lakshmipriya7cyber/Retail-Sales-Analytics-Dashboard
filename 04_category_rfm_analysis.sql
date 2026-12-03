-- ============================================================================
-- 04_category_rfm_analysis.sql
-- Category Profitability & Customer Repeat / LTV Ranking
-- Techniques: JOINs, CASE segmentation, DENSE_RANK() Window Function
-- ============================================================================

-- 1. Category & Sub-Category Margin Analysis
SELECT
    p.category,
    p.sub_category,
    ROUND(SUM(f.sales), 2) AS revenue,
    ROUND(SUM(f.profit), 2) AS profit,
    ROUND(SUM(f.profit) * 100.0 / NULLIF(SUM(f.sales), 0), 2) AS margin_pct,
    SUM(f.quantity) AS units_sold,
    COUNT(DISTINCT f.order_id) AS orders_count,
    DENSE_RANK() OVER (PARTITION BY p.category ORDER BY SUM(f.sales) DESC) AS rank_in_category
FROM fact_orders f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.category, p.sub_category
ORDER BY p.category, revenue DESC;

-- 2. Customer Lifetime Value & Repeat Buyer Segmentation
WITH customer_orders AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.segment,
        c.region,
        COUNT(DISTINCT f.order_id) AS order_count,
        ROUND(SUM(f.sales), 2) AS lifetime_revenue,
        ROUND(SUM(f.profit), 2) AS lifetime_profit,
        MIN(f.order_date) AS first_order_date,
        MAX(f.order_date) AS last_order_date
    FROM fact_orders f
    JOIN dim_customers c ON f.customer_id = c.customer_id
    GROUP BY c.customer_id, c.customer_name, c.segment, c.region
)
SELECT
    CASE WHEN order_count > 1 THEN 'Repeat Buyer' ELSE 'One-Time Buyer' END AS buyer_type,
    COUNT(*) AS customer_count,
    ROUND(SUM(lifetime_revenue), 2) AS total_revenue,
    ROUND(AVG(lifetime_revenue), 2) AS avg_ltv,
    ROUND(AVG(order_count), 2) AS avg_orders
FROM customer_orders
GROUP BY 1;
