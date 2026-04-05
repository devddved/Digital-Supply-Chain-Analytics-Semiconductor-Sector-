-- ============================================================
-- QUERY 5: Inventory Turnover & Days Inventory Outstanding
-- Business Question: Which products are tying up working capital?
-- Techniques: 3 CTEs, NULLIF, RANK OVER PARTITION BY, JOINs
-- ============================================================

-- CTE 1: Calculate average inventory level per product
-- Average across all 52 weekly snapshots
WITH avg_inventory AS (
    SELECT
        product_id,
        ROUND(AVG(quantity_on_hand), 0)     AS avg_units_on_hand,
        ROUND(MIN(quantity_on_hand), 0)     AS min_stock_seen,
        ROUND(MAX(quantity_on_hand), 0)     AS max_stock_seen
    FROM inventory
    GROUP BY product_id
),

-- CTE 2: Calculate annual cost of goods procured per product
-- (approximation of COGS using purchase order data)
annual_procurement AS (
    SELECT
        product_id,
        ROUND(
            SUM(quantity_ordered * unit_price_usd)
        , 2)                                AS annual_cogs_usd,
        SUM(quantity_ordered)               AS total_units_procured
    FROM purchase_orders
    WHERE po_status = 'Delivered'
    GROUP BY product_id
),

-- CTE 3: Calculate turnover metrics
-- Combines CTEs 1 and 2 with product master data
turnover_metrics AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        p.unit_cost_usd,
        
        ai.avg_units_on_hand,
        ai.min_stock_seen,
        ai.max_stock_seen,
        
        ap.annual_cogs_usd,
        ap.total_units_procured,
        
        -- Average inventory VALUE in USD
        -- (units × cost per unit)
        ROUND(ai.avg_units_on_hand * p.unit_cost_usd, 2)  AS avg_inventory_value_usd,
        
        -- INVENTORY TURNOVER
        -- How many times did we turn over average stock in the period?
        -- NULLIF prevents divide by zero if avg inventory value is 0
        ROUND(
            ap.annual_cogs_usd / 
            NULLIF(ai.avg_units_on_hand * p.unit_cost_usd, 0)
        , 2)                                               AS inventory_turnover,
        
        -- DAYS INVENTORY OUTSTANDING
        -- How many days of supply are we holding on average?
        ROUND(
            365.0 / NULLIF(
                ap.annual_cogs_usd / 
                NULLIF(ai.avg_units_on_hand * p.unit_cost_usd, 0)
            , 0)
        , 0)                                               AS days_inventory_outstanding
        
    FROM products p
    JOIN avg_inventory      ai ON p.product_id = ai.product_id
    JOIN annual_procurement ap ON p.product_id = ap.product_id
)

-- FINAL: Add within-category ranking
SELECT
    product_name,
    category,
    avg_inventory_value_usd,
    annual_cogs_usd,
    inventory_turnover,
    days_inventory_outstanding,
    
    -- Rank products within their category
    -- Worst capital efficiency (highest DIO) = rank 1 (needs attention first)
    RANK() OVER (
        PARTITION BY category
        ORDER BY days_inventory_outstanding DESC
    )                                                       AS rank_in_category,
    
    -- Flag products with concerning DIO
    CASE
        WHEN days_inventory_outstanding > 120 THEN 'HIGH — Review Needed'
        WHEN days_inventory_outstanding > 60  THEN 'MODERATE'
        ELSE                                       'EFFICIENT'
    END                                                     AS capital_efficiency

FROM turnover_metrics

ORDER BY days_inventory_outstanding DESC;