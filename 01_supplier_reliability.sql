-- ============================================================
-- QUERY 1: Supplier On-Time Delivery Scorecard
-- Business Question: Which suppliers are most/least reliable?
-- Techniques: JOIN, GROUP BY, HAVING, CASE WHEN, Aggregation
-- ============================================================

SELECT
    s.supplier_name,
    s.country,
    
    -- Total number of completed orders for this supplier
    COUNT(po.po_id)                                             AS total_orders,
    
    -- Count orders where actual delivery was on or before expected
    SUM(CASE 
            WHEN po.actual_delivery_date <= po.expected_date 
            THEN 1 
            ELSE 0 
        END)                                                    AS on_time_count,
    
    -- Count orders that arrived late
    SUM(CASE 
            WHEN po.actual_delivery_date > po.expected_date 
            THEN 1 
            ELSE 0 
        END)                                                    AS late_count,
    
    -- On-time delivery rate as a percentage
    -- 100.0 forces decimal division (not integer division)
    ROUND(
        100.0 * SUM(CASE 
                        WHEN po.actual_delivery_date <= po.expected_date 
                        THEN 1 ELSE 0 
                    END) / COUNT(po.po_id)
    , 1)                                                        AS on_time_rate_pct,
    
    -- Average number of days late (negative = arrived early)
    ROUND(
        AVG(
            JULIANDAY(po.actual_delivery_date) - 
            JULIANDAY(po.expected_date)
        )
    , 1)                                                        AS avg_delay_days,
    
    -- Performance grade based on on-time rate
    CASE
        WHEN ROUND(100.0 * SUM(CASE WHEN po.actual_delivery_date <= po.expected_date 
                                    THEN 1 ELSE 0 END) / COUNT(po.po_id), 1) >= 90 
             THEN 'EXCELLENT'
        WHEN ROUND(100.0 * SUM(CASE WHEN po.actual_delivery_date <= po.expected_date 
                                    THEN 1 ELSE 0 END) / COUNT(po.po_id), 1) >= 75 
             THEN 'ACCEPTABLE'
        ELSE 'AT RISK'
    END                                                         AS performance_grade

FROM purchase_orders po
INNER JOIN suppliers s ON po.supplier_id = s.supplier_id

-- Only look at completed orders (pending have no delivery date)
WHERE po.po_status = 'Delivered'

-- Group results so we get ONE ROW per supplier
GROUP BY s.supplier_name, s.country

-- Only include suppliers with at least 5 orders
-- (avoid ranking suppliers on too little data)
HAVING COUNT(po.po_id) >= 5

-- Worst performers appear first
ORDER BY on_time_rate_pct ASC;