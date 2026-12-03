-- ============================================================================
-- 01_schema_postgresql.sql
-- Star Schema DDL for Retail Sales & Customer Retention Analytics (PostgreSQL)
-- ============================================================================

CREATE TABLE IF NOT EXISTS dim_customers (
    customer_id   VARCHAR(20) PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    segment       VARCHAR(30)  NOT NULL,
    region        VARCHAR(30)  NOT NULL,
    city          VARCHAR(60)  NOT NULL,
    state         VARCHAR(60)  NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_products (
    product_id    VARCHAR(20) PRIMARY KEY,
    category      VARCHAR(40)  NOT NULL,
    sub_category  VARCHAR(40)  NOT NULL,
    product_name  VARCHAR(120) NOT NULL,
    unit_price    NUMERIC(10,2) NOT NULL,
    unit_cost     NUMERIC(10,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS fact_orders (
    order_line_id INTEGER PRIMARY KEY,
    order_id      VARCHAR(20) NOT NULL,
    order_date    DATE NOT NULL,
    ship_date     DATE NOT NULL,
    ship_mode     VARCHAR(30) NOT NULL,
    customer_id   VARCHAR(20) NOT NULL REFERENCES dim_customers(customer_id),
    product_id    VARCHAR(20) NOT NULL REFERENCES dim_products(product_id),
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    discount      NUMERIC(5,2) NOT NULL DEFAULT 0.00,
    sales         NUMERIC(12,2) NOT NULL,
    profit        NUMERIC(12,2) NOT NULL
);

CREATE INDEX idx_fact_orders_date ON fact_orders(order_date);
CREATE INDEX idx_fact_orders_customer ON fact_orders(customer_id);
CREATE INDEX idx_fact_orders_product ON fact_orders(product_id);
