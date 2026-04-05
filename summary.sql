-- ============================================================
-- EXECUTIVE SUMMARY: One-page supply chain health check
-- ============================================================

SELECT
    p.product_name,
    p.category,

    -- Current stock status (from latest inventory)
    li.quantity_on_hand                                 AS current_stock,
    CASE
        WHEN li.quantity_on_hand < p.safety_stock  THEN 'CRITICAL'
        WHEN li.quantity_on_hand < p.reorder_point THEN 'REORDER'
        ELSE 'OK'
    END                                                 AS stock_status,

    -- Forecast accuracy
    ROUND(AVG(
        100.0 * ABS(df.actual_qty - df.forecasted_qty)
        / NULLIF(df.actual_qty, 0)
    ), 1)                                               AS mape_pct,

    -- Open purchase orders
    COUNT(DISTINCT CASE WHEN po.po_status = 'Pending' 
                        THEN po.po_id END)              AS open_pos

FROM products p

-- Latest inventory
JOIN (
    SELECT product_id, quantity_on_hand,
           ROW_NUMBER() OVER (
               PARTITION BY product_id 
               ORDER BY snapshot_date DESC
           ) AS rn
    FROM inventory
) li ON p.product_id = li.product_id AND li.rn = 1

-- Forecast data
LEFT JOIN demand_forecast df 
    ON p.product_id = df.product_id 
    AND df.actual_qty IS NOT NULL

-- Purchase orders
LEFT JOIN purchase_orders po 
    ON p.product_id = po.product_id

GROUP BY p.product_name, p.category, 
         li.quantity_on_hand, p.safety_stock, p.reorder_point

ORDER BY 
    CASE WHEN li.quantity_on_hand < p.safety_stock  THEN 1
         WHEN li.quantity_on_hand < p.reorder_point THEN 2
         ELSE 3 END,
    mape_pct DESC;
