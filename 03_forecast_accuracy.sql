-- ============================================================
-- QUERY 3: Demand Forecast Accuracy (MAPE Analysis)
-- Business Question: How accurate is our demand planning?
-- Techniques: CTE, ABS(), NULLIF(), AVG, CASE WHEN, JOIN
-- ============================================================

-- CTE: Calculate the error for each product for each month
WITH monthly_errors AS (
    SELECT
        product_id,
        forecast_month,
        forecasted_qty,
        actual_qty,
        
        -- Absolute error: how many units were we off by?
        -- ABS() removes negative signs — we care about magnitude not direction
        ABS(actual_qty - forecasted_qty)            AS abs_error_units,
        
        -- Percentage error for this month
        -- NULLIF(actual_qty, 0) prevents divide-by-zero crash
        -- if actual was 0, returns NULL instead of crashing
        ROUND(
            100.0 * ABS(actual_qty - forecasted_qty) 
            / NULLIF(actual_qty, 0)
        , 2)                                         AS abs_pct_error,
        
        -- Was this an over-forecast or under-forecast?
        CASE
            WHEN forecasted_qty > actual_qty THEN 'Over-Forecast'
            WHEN forecasted_qty < actual_qty THEN 'Under-Forecast'
            ELSE 'Perfect'
        END                                          AS bias_direction
        
    FROM demand_forecast
    
    -- Only include months that have already happened
    -- (future months have NULL actual_qty)
    WHERE actual_qty IS NOT NULL
)

-- FINAL: Aggregate to product level — one row per product
SELECT
    p.product_name,
    p.category,
    
    -- How many months of data are we averaging over?
    COUNT(*)                                        AS months_evaluated,
    
    -- MAPE = average of all monthly percentage errors
    ROUND(AVG(me.abs_pct_error), 1)                AS mape_pct,
    
    -- Average units off per month (useful for planners)
    ROUND(AVG(me.abs_error_units), 0)              AS avg_error_units,
    
    -- Bias: are we usually over or under forecasting?
    -- If we over-forecast consistently = excess inventory problem
    -- If we under-forecast consistently = stockout problem
    SUM(CASE WHEN me.bias_direction = 'Over-Forecast'  
             THEN 1 ELSE 0 END)                     AS months_over_forecast,
    SUM(CASE WHEN me.bias_direction = 'Under-Forecast' 
             THEN 1 ELSE 0 END)                     AS months_under_forecast,
    
    -- Overall forecast grade
    CASE
        WHEN ROUND(AVG(me.abs_pct_error), 1) < 10  THEN 'EXCELLENT'
        WHEN ROUND(AVG(me.abs_pct_error), 1) < 20  THEN 'ACCEPTABLE'
        WHEN ROUND(AVG(me.abs_pct_error), 1) < 30  THEN 'POOR'
        ELSE                                             'CRITICAL'
    END                                             AS forecast_grade

FROM monthly_errors me
JOIN products p ON me.product_id = p.product_id

-- Group by product to get one summary row per product
GROUP BY p.product_name, p.category

-- Worst forecast accuracy first — these need the most attention
ORDER BY mape_pct DESC;