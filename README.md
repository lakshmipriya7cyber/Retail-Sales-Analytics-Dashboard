# Retail Sales & Customer Retention Dashboard (SQL + Power BI)

An end-to-end data analytics portfolio project demonstrating star-schema data modeling, PostgreSQL window functions & cohort retention queries, custom Power BI DAX measures, and an interactive executive dashboard.

## Project Structure
- `data/`: Star-schema CSVs (`dim_customers.csv`, `dim_products.csv`, `fact_orders.csv`) and flat `superstore_raw.csv` (1,200 customers, 2,296 orders, 4,372 order line items across 2025–2026).
- `sql/`: PostgreSQL-ready DDL and analytics scripts using CTEs, JOINs, `LAG()`, `AVG() OVER`, and `DENSE_RANK()`.
- `powerbi/dax_measures.md`: Star-schema relationship guide and custom DAX measures for Power BI Desktop.
- `retail_analytics.db`: Pre-loaded SQLite database for immediate local SQL testing.

## Quick Start (PostgreSQL + Power BI)
1. Create a database in PostgreSQL and run `sql/01_schema_postgresql.sql`.
2. Import `data/dim_customers.csv`, `data/dim_products.csv`, and `data/fact_orders.csv` via `\copy` or pgAdmin.
3. Run `sql/02_monthly_revenue_growth.sql`, `sql/03_cohort_retention.sql`, and `sql/04_category_rfm_analysis.sql` to validate KPIs.
4. Connect Power BI Desktop to PostgreSQL, create the `dim_date` table, and paste the measures from `powerbi/dax_measures.md`.
