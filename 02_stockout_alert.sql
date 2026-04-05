
WITH latest_inventory AS (
    SELECT
        product_id,
        quantity_on_hand,
        snapshot_date,
        
        -- ROW_NUMBER assigns 1 to the most recent snapshot per product
        -- PARTITION BY product_id = restart counting for each product
        -- ORDER BY snapshot_date DESC = most recent gets number 1
        ROW_NUMBER() OVER (
            PARTITION BY product_id
            ORDER BY snapshot_date DESC
        ) AS rn
    FROM inventory
),

-- CTE 2: Calculate total incoming supply from pending orders
-- These are units ordered but not yet delivered — "in transit"
pending_supply AS (
    SELECT
        product_id,
        
        -- Sum all units across all pending orders for this product
        SUM(quantity_ordered)   AS incoming_qty,
        
        -- How many open purchase orders exist for this product?
        COUNT(po_id)            AS open_po_count
        
    FROM purchase_orders
    WHERE po_status = 'Pending'
    GROUP BY product_id
)

-- FINAL QUERY: Combine everything into a risk dashboard
SELECT
    p.product_name,
    p.category,
    
    -- Current physical stock on shelves
    li.quantity_on_hand                             AS current_stock,
    
    -- Units expected from open purchase orders
    -- COALESCE returns 0 if no pending orders exist (instead of NULL)
    COALESCE(ps.incoming_qty, 0)                   AS incoming_units,
    COALESCE(ps.open_po_count, 0)                  AS open_orders,
    
    -- EFFECTIVE stock = what we have + what's coming
    -- This is the real usable stock position
    (li.quantity_on_hand + COALESCE(ps.incoming_qty, 0))  AS effective_stock,
    
    -- The minimum buffer stock Skyworks wants to maintain
    p.safety_stock,
    
    -- The level at which a new order should be placed
    p.reorder_point,
    
    -- Gap between effective stock and safety stock
    -- Negative number = already below safety stock = critical
    (li.quantity_on_hand + COALESCE(ps.incoming_qty, 0) 
     - p.safety_stock)                              AS buffer_above_safety,
    
    -- Risk classification
    CASE
        WHEN (li.quantity_on_hand + COALESCE(ps.incoming_qty, 0)) 
             < p.safety_stock
             THEN 'CRITICAL — BELOW SAFETY STOCK'
             
        WHEN (li.quantity_on_hand + COALESCE(ps.incoming_qty, 0)) 
             < p.reorder_point
             THEN 'REORDER NOW'
             
        WHEN (li.quantity_on_hand + COALESCE(ps.incoming_qty, 0)) 
             < p.reorder_point * 1.25
             THEN 'MONITOR CLOSELY'
             
        ELSE 'HEALTHY'
    END                                             AS risk_status

FROM products p

-- Join to latest inventory — only keep rn=1 (most recent snapshot)
JOIN latest_inventory li 
    ON p.product_id = li.product_id 
    AND li.rn = 1

-- LEFT JOIN because not every product has a pending order
-- Products with no pending orders get NULL → COALESCE converts to 0
LEFT JOIN pending_supply ps 
    ON p.product_id = ps.product_id

-- Show most at-risk products first
ORDER BY effective_stock ASC;
