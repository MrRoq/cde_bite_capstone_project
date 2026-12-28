WITH promo_usage AS (

    SELECT * FROM {{ ref('int_promo_usage') }}

)

SELECT
    campaign_name,
    discount_type,
    discount_value,

    COUNT(DISTINCT order_id) AS orders_using_promo,
    COUNT(DISTINCT user_id) AS unique_users,

    ROUND(AVG(menu_views), 1) AS avg_menu_views,
    ROUND(AVG(cart_adds), 1) AS avg_cart_adds,
    ROUND(AVG(checkouts_started), 1) AS avg_checkouts_started,

    SUM(CASE WHEN order_status = 'DELIVERED' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN order_status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_orders,

    ROUND(
        SUM(CASE WHEN order_status = 'DELIVERED' THEN 1 ELSE 0 END)::FLOAT
        / NULLIF(COUNT(DISTINCT order_id), 0) * 100, 1
    ) AS promo_delivery_rate_pct

FROM promo_usage
GROUP BY campaign_name, discount_type, discount_value