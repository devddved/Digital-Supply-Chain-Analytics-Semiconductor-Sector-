# Digital-Supply-Chain-Analytics-Semiconductor-Sector-
Semiconductor supply chain analytics system — SQL, Python, Excel


A multi-table SQL analytics system modelling procurement, inventory, and demand 
planning for a semiconductor components supply chain — built to demonstrate 
supply chain KPI analysis using advanced SQL, Python, and Excel.

---

## Project Overview

This project simulates the analytical work performed by a Digital Supply Chain 
team at a semiconductor company — covering supplier performance management, 
real-time inventory risk assessment, demand forecast accuracy measurement, 
procurement spend analysis, and working capital optimisation.

**Technologies Used:** Python | SQL (SQLite) | Excel | DB Browser for SQLite

---

## Database Schema

Five related tables modelling a semiconductor supply chain:

| Table | Rows | Description |
|---|---|---|
| products | 20 | Semiconductor component master data |
| suppliers | 8 | Global supplier master data |
| purchase_orders | 500 | 2-year procurement transaction history |
| inventory | 1,040 | 52-week weekly stock level snapshots |
| demand_forecast | 360 | 18-month forecast vs actual demand |

**Total: 1,928 rows across 5 related tables**

---

## Analytical Queries

### Query 1 — Supplier On-Time Delivery Scorecard
**Business Question:** Which suppliers are reliability risks?

Techniques: INNER JOIN, GROUP BY, HAVING, CASE WHEN, 
conditional aggregation

Key Insight: Identified suppliers below the 75% on-time 
delivery threshold — triggering simulated corrective 
action review in procurement process.

---

### Query 2 — Real-Time Stockout Risk Alert
**Business Question:** Which products are at risk of stocking out?

Techniques: Multiple CTEs, ROW_NUMBER window function, 
LEFT JOIN, COALESCE, CASE WHEN

Key Insight: Two products showed healthy raw inventory 
numbers but had zero incoming supply — their effective 
stock position was actually critical. This blind spot 
is exactly what manual Excel tracking misses.

---

### Query 3 — Demand Forecast Accuracy (MAPE Analysis)
**Business Question:** How accurate is our demand planning?

Techniques: CTE, ABS(), NULLIF(), conditional aggregation, 
AVG, CASE WHEN

Key Insight: PA Module Z9 showed systematic under-forecast 
bias (11 of 15 months) — indicating a model correction 
need rather than random noise.

---

### Query 4 — Supplier Spend with Running Total
**Business Question:** Where is procurement budget being committed?

Techniques: SUM OVER (running total), RANK OVER PARTITION BY, 
DATE_TRUNC, GROUP BY

Key Insight: Single supplier accounted for 35%+ of monthly 
spend — flagging single-source concentration risk requiring 
dual-sourcing review.

---

### Query 5 — Inventory Turnover & Days Inventory Outstanding
**Business Question:** Which products are tying up working capital?

Techniques: 3 CTEs, NULLIF, RANK OVER PARTITION BY, 
multi-table JOIN

Key Insight: Voltage Regulator VR1 showed 174-day DIO — 
nearly 6 months of supply held on average, representing 
significant locked working capital.

---

## Supply Chain Concepts Demonstrated

| KPI | Formula | Industry Benchmark |
|---|---|---|
| On-Time Delivery Rate | On-time orders / Total orders | > 90% = Excellent |
| MAPE | Avg(|Actual-Forecast|/Actual) × 100 | < 10% = Excellent |
| Inventory Turnover | COGS / Avg Inventory Value | > 6x/year |
| Days Inventory Outstanding | 365 / Inventory Turnover | < 60 days |

---

## Project Structure
