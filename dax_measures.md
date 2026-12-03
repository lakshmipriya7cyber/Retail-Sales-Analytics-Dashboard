# Power BI Star Schema & Custom DAX Measures

## 1. Data Model (Star Schema)
Connect Power BI Desktop to PostgreSQL (or import the CSVs in `data/`) and configure the following relationships:
- `fact_orders[customer_id]` (* : 1) -> `dim_customers[customer_id]` (Single direction)
- `fact_orders[product_id]` (* : 1) -> `dim_products[product_id]` (Single direction)
- `fact_orders[order_date]` (* : 1) -> `dim_date[date]` (Mark `dim_date` as Date Table)

## 2. Core Revenue & Margin DAX Measures

```dax
Total Revenue = SUM(fact_orders[sales])

Total Profit = SUM(fact_orders[profit])

Profit Margin % =
DIVIDE([Total Profit], [Total Revenue], 0)

Total Orders = DISTINCTCOUNT(fact_orders[order_id])

Average Order Value (AOV) =
DIVIDE([Total Revenue], [Total Orders], 0)
```

## 3. Time-Intelligence & Growth DAX Measures

```dax
Prev Month Revenue =
CALCULATE(
    [Total Revenue],
    DATEADD(dim_date[date], -1, MONTH)
)

MoM Revenue Growth % =
VAR PrevRev = [Prev Month Revenue]
RETURN
DIVIDE([Total Revenue] - PrevRev, PrevRev, BLANK())

Rolling 3M Avg Revenue =
AVERAGEX(
    DATESINPERIOD(dim_date[date], LASTDATE(dim_date[date]), -3, MONTH),
    [Total Revenue]
)
```

## 4. Customer Retention & Repeat Purchase DAX Measures

```dax
Active Customers = DISTINCTCOUNT(fact_orders[customer_id])

Repeat Customers =
COUNTROWS(
    FILTER(
        VALUES(fact_orders[customer_id]),
        CALCULATE(DISTINCTCOUNT(fact_orders[order_id])) > 1
    )
)

Repeat Purchase Rate % =
DIVIDE([Repeat Customers], [Active Customers], 0)

Repeat Customer Revenue Share % =
VAR RepeatRev =
    CALCULATE(
        [Total Revenue],
        FILTER(
            VALUES(fact_orders[customer_id]),
            CALCULATE(DISTINCTCOUNT(fact_orders[order_id])) > 1
        )
    )
RETURN
DIVIDE(RepeatRev, [Total Revenue], 0)
```
