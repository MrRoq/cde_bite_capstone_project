WITH financials AS (

    SELECT * FROM {{ ref('int_order_financials') }}

),

timing AS (

    SELECT
        order_id,
        restaurant_id,
        total_delivery_mins,
        avg_prep_time_mins
    FROM {{ ref('int_order_timing') }}

)

SELECT
    financials.restaurant_id,

    COUNT(*) AS total_orders,

    SUM(CASE WHEN financials.order_status = 'DELIVERED' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN financials.order_status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_orders,

    ROUND(SUM(financials.subtotal_amount), 2) AS total_revenue,
    ROUND(AVG(financials.commission_pct), 2) AS avg_commission_pct,
    ROUND(SUM(financials.commission_cost), 2) AS total_commission_cost,
    ROUND(SUM(financials.refund_amount), 2) AS total_refunds,

    ROUND(AVG(timing.total_delivery_mins), 1) AS avg_delivery_mins,
    ROUND(AVG(timing.avg_prep_time_mins), 1) AS avg_prep_time_mins

FROM financials
LEFT JOIN timing
    ON financials.order_id = timing.order_id
GROUP BY financials.restaurant_id