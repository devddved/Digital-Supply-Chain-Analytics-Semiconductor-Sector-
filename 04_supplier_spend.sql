WITH monthly_spend AS (
    SELECT
        po.supplier_id,
        s.supplier_name,
        s.country,
        
        -- Extract year and month for grouping
        -- STRFTIME is SQLite's date formatting function
        -- '%Y-%m' formats date as "2024-01" (year-month)
        STRFTIME('%Y-%m', po.order_date)            AS order_month,
        
        -- Total spend this month for this supplier
        -- spend = units × price per unit
        ROUND(
            SUM(po.quantity_ordered * po.unit_price_usd)
        , 2)                                         AS monthly_spend_usd
        
    FROM purchase_orders po
    INNER JOIN suppliers s ON po.supplier_id = s.supplier_id
    
    -- Only count actual spend (delivered orders)
    WHERE po.po_status = 'Delivered'
    
    GROUP BY po.supplier_id, s.supplier_name, s.country, 
             STRFTIME('%Y-%m', po.order_date)
)

-- FINAL: Add running total and ranking using window functions
SELECT
    supplier_name,
    country,
    order_month,
    monthly_spend_usd,
    
    -- RUNNING TOTAL: cumulative spend for this supplier over time
    -- SUM() OVER with ORDER BY = accumulate as you go through months
    -- PARTITION BY supplier_id = reset for each supplier
    ROUND(
        SUM(monthly_spend_usd) OVER (
            PARTITION BY supplier_id
            ORDER BY order_month
        )
    , 2)                                             AS cumulative_spend_usd,
    
    -- RANK this supplier vs all others for THIS specific month
    -- Shows who is the biggest supplier each month
    RANK() OVER (
        PARTITION BY order_month
        ORDER BY monthly_spend_usd DESC
    )                                                AS spend_rank_that_month,
    
    -- What % of all supplier spend does this supplier represent this month?
    -- Shows spend CONCENTRATION — if one supplier is 80%, that's risk
    ROUND(
        100.0 * monthly_spend_usd / SUM(monthly_spend_usd) OVER (
            PARTITION BY order_month
        )
    , 1)                                             AS pct_of_monthly_spend

FROM monthly_spend
ORDER BY order_month, spend_rank_that_month;