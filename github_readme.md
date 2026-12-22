# Brazilian E-Commerce Retail Sales Analysis

An end-to-end retail sales analysis using **PostgreSQL** and **Microsoft Excel** to uncover the primary revenue drivers across time, product categories, and customer states in the Brazilian E-Commerce (Olist) dataset.

## Project Objective
Identify the biggest revenue drivers for delivered orders (`order_status = 'delivered'`) across a **SQL → CSV → Excel** analytics workflow, focusing on multi-table joins, CTEs, window functions, KPI modeling, and executive dashboard visualization.

## Tech Stack & Skills
* **SQL (PostgreSQL):** Multi-table `INNER JOIN` & `LEFT JOIN`, CTEs (`WITH`), `DATE_TRUNC`, window functions (`LAG`, `RANK`, `SUM() OVER()`), aggregations, and type casting.
* **Data Analysis & QA:** Cross-export reconciliation, grain validation (line items vs. distinct orders), null/unmapped category auditing, and Pareto concentration analysis.
* **Microsoft Excel:** CSV ingestion, PivotTables/PivotCharts, helper-table grouping (`Top N + Other`), KPI cards, and dashboard design.

## Repository Structure
* `sales_KPIs.csv` — Headline KPI summary (1 row)
* `Monthly_Revenue.csv` — Monthly revenue, orders, and MoM growth (`2016-09-01` to `2018-08-01`, 23 active months)
* `_revenue_by_category.csv` — Category revenue, share, and item counts (72 rows including unmapped/null category)
* `revenue_by_state.csv` — State revenue, distinct customers, spend per customer, share, and rank (27 rows)
* `project_documentation.md` — Detailed methodology, verified findings, and QA audit notes

## Key Findings (Delivered Orders)

### Headline KPIs
| Metric | Value | Notes |
| --- | --- | --- |
| **Total Revenue** | `13,221,498.11` | Reconciles exactly across monthly, category, and state exports |
| **Total Order-Item Records** | `110,197` | Line-item count (`COUNT(customer_id)`) |
| **Unique Orders** | `96,478` | Summed across monthly/state order counts |
| **Average Order Value (AOV)** | `137.04` | `SUM(price) / COUNT(DISTINCT order_id)` |
| **Items per Order** | `1.14` | `COUNT(*)::numeric / COUNT(DISTINCT order_id)` |

### Revenue Concentration
* **States:** The **top 7 states** generate **81.49%** of revenue (`10,775,323.37`), led by **SP** (`5,067,633.16`, `38.33%`), **RJ** (`1,759,651.13`, `13.31%`), and **MG** (`1,552,481.83`, `11.74%`). The remaining 20 states contribute **18.50%** (`2,446,174.74`).
* **Categories:** The **top 10 categories** generate **62.43%** of revenue (`8,254,334.23`), led by `health_beauty` (`1,233,131.72`, `9.33%`), `watches_gifts` (`1,166,176.98`, `8.82%`), and `bed_bath_table` (`1,023,434.76`, `7.74%`). The remaining 62 rows contribute **37.57%** (`4,967,163.88`).
* **Seasonality:** Monthly revenue peaked in **November 2017** (`987,765.37`, `7,289` orders, `+52.37%` MoM) and stabilized between `838,576.64` and `977,544.69` across 2018.

## Data Quality & Methodology Notes
* One unmapped/null category row accounts for **`175,967.21`** (`1.33%` share, `1,559` order items) and is preserved via `LEFT JOIN` to `category_translation`.
* In `revenue_by_state.csv`, the column labeled `avg_order_value` measures **revenue per distinct customer** (`SUM(price) / COUNT(DISTINCT customer_id)`).
* In the KPI query, `total_no_order` counts joined order-item rows (`110,197`), whereas `Monthly_Revenue.csv` tracks distinct orders.