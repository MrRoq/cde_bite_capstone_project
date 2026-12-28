WITH timing AS (

    SELECT * FROM {{ ref('int_order_timing') }}

)

SELECT
    restaurant_city,
    order_status,

    COUNT(*) AS order_count,

    ROUND(AVG(total_delivery_mins), 1) AS avg_total_delivery_mins,
    ROUND(AVG(prep_mins), 1) AS avg_prep_mins,
    ROUND(AVG(transit_mins), 1) AS avg_transit_mins,
    ROUND(AVG(wait_to_prepare_mins), 1) AS avg_wait_to_prepare_mins,

    ROUND(AVG(delay_vs_estimate_mins), 1) AS avg_delay_vs_estimate_mins,

    SUM(CASE WHEN order_status = 'DELIVERED' THEN 1 ELSE 0 END) AS delivered_count,
    SUM(CASE WHEN order_status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_count,

    ROUND(
        SUM(CASE WHEN order_status = 'DELIVERED' THEN 1 ELSE 0 END)::FLOAT
        / NULLIF(COUNT(*), 0) * 100, 1
    ) AS delivery_rate_pct

FROM timing
GROUP BY restaurant_city, order_status