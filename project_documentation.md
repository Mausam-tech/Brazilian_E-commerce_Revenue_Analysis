# Brazilian E-Commerce Retail Sales Analysis — Full Documentation

## 1. Executive Summary & Scope
This project analyzes delivered retail sales from the Brazilian E-Commerce (Olist) dataset using a **PostgreSQL → CSV → Microsoft Excel** workflow to identify the primary revenue drivers across time, product categories, and customer states.

* **Total Delivered Revenue:** `13,221,498.11` (reconciles across all four CSV exports)
* **Order Volume:** `110,197` order-item rows (`96,478` summed monthly/state distinct orders)
* **Average Order Value (AOV):** `137.04`
* **Items per Order:** `1.14`
* **Date Coverage:** 23 active monthly periods from `2016-09-01` to `2018-08-01` (no `2016-11-01` row present)
* **Filter Applied:** `od.order_status = 'delivered'`

---

## 2. Architecture & Data Pipeline
1. **Extraction & Modeling (PostgreSQL):**
   * Joined `products`, `category_translation` (`LEFT JOIN` to preserve unmapped categories), `order_items`, `orders`, and `customers`.
   * Filtered to `delivered` orders and used Common Table Expressions (`WITH sales_data AS (...)`) as a reusable base layer.
   * Applied window functions (`LAG`, `RANK`, and `SUM(SUM(price)) OVER ()`) for MoM growth, state ranking, and percentage shares.
2. **Export Layer (CSV):**
   * `sales_KPIs.csv` — 1 summary row
   * `Monthly_Revenue.csv` — 23 monthly rows
   * `_revenue_by_category.csv` — 72 category rows (including 1 null/unmapped category row)
   * `revenue_by_state.csv` — 27 state rows
3. **Visualization Layer (Microsoft Excel):**
   * Built KPI cards, a monthly revenue trend line chart, a horizontal state revenue bar chart, a category revenue chart, and a top-10 orders-by-category bar chart.

---

## 3. Verified Key Findings

### Headline KPIs (`sales_KPIs.csv`)
| Metric | Verified Value | SQL Formula / Notes |
| --- | --- | --- |
| Total Revenue | `13,221,498.11` | `SUM(price)` |
| Total Order-Item Records (`total_no_order`) | `110,197` | `COUNT(customer_id)` (line-item grain) |
| Average Order Value (`avrage_order_value`) | `137.04` | `SUM(price) / COUNT(DISTINCT order_id)` |
| Items per Order (`items_per_order`) | `1.14` | `ROUND(COUNT(*)::numeric / COUNT(DISTINCT order_id), 2)` |

### Revenue Concentration by State (`revenue_by_state.csv`)
* **Top 7 states generate `81.49%` of total revenue (`10,775,323.37`)**, while the remaining **20 states (`Others`) contribute `18.50%` (`2,446,174.74`)** (minor 0.01% rounding variance).
* **SP** leads with **`5,067,633.16`** (`38.33%` share, `40,501` customers), followed by **RJ** (`1,759,651.13`, `13.31%`) and **MG** (`1,552,481.83`, `11.74%`).
* Among the top 7 states, **BA** shows the highest spend per customer (**`151.59`**), while **SP** has the lowest (**`125.12`**) despite leading volume.

### Revenue Concentration by Category (`_revenue_by_category.csv`)
* **Top 10 categories generate `62.43%` of total revenue (`8,254,334.23`)**, while the remaining **62 rows (`Others`) contribute `37.57%` (`4,967,163.88`)**.
* Top revenue leaders:
  * `health_beauty` — `1,233,131.72` (`9.33%`)
  * `watches_gifts` — `1,166,176.98` (`8.82%`)
  * `bed_bath_table` — `1,023,434.76` (`7.74%`)
* Order-volume leaders differ from revenue leaders: `bed_bath_table` leads orders (`10,953`), ahead of `health_beauty` (`9,465`) and `sports_leisure` (`8,431`). `watches_gifts` ranks #2 in revenue with `5,859` orders.
* **Data-quality finding:** One null/unmapped category row accounts for **`175,967.21`** (`1.33%` share, `1,559` order items).

### Monthly Trend & Seasonality (`Monthly_Revenue.csv`)
* Revenue scaled from **`134.97`** (`1` order in `2016-09-01`) to a peak of **`987,765.37`** (`7,289` orders, `+52.37%` MoM) in **`2017-11-01`**.
* **`2016-12-01`** was the lowest active month (`10.90`, `1` order, `-99.97%` MoM), followed by a rebound in **`2017-01-01`** (`111,798.36`, `750` orders).
* In **2018**, monthly revenue remained between **`838,576.64`** (`2018-08-01`) and **`977,544.69`** (`2018-05-01`), with a `-12.43%` dip in `2018-06-01`.

---

## 4. Dashboard QA & Audit Notes
Before publishing the Excel dashboard image to a portfolio or client report:
* **State chart series check:** Confirm the **Revenue by State** bar chart plots `Others` as `2,446,174.74` (`18.50%`) rather than an inflated bar next to `RJ`.
* **Category chart `others` bar check:** Re-link the `others` bar in **Revenue by Category** to the full remaining sum (`4,967,163.88`, `37.57%`).
* **SQL metric-grain clarity:** Label `110,197` as *Order Items* (since it comes from `COUNT(customer_id)`) and note that state `avg_order_value` is revenue per distinct customer.
* **Copy polish:** Fix minor label typos on the dashboard (`Total Reveune` → `Total Revenue`, `Avrage Order Value` → `Average Order Value`, `Monthy Revenue` → `Monthly Revenue`).

---

## 5. Skills Demonstrated
* **PostgreSQL / SQL:** Multi-table `INNER JOIN` & `LEFT JOIN`, CTEs, `DATE_TRUNC`, window functions (`LAG`, `RANK`, `SUM() OVER()`), numeric casting, and aggregations.
* **Analytics & QA:** Cross-export reconciliation, grain validation, missing-label auditing, Pareto concentration analysis, and seasonality tracking.
* **Excel & BI:** CSV ingestion, PivotTables/PivotCharts, helper-table grouping (`Top N + Other`), KPI card design, and dashboard layout.