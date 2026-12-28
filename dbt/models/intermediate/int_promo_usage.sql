WITH orders AS (

    SELECT * FROM {{ ref('stg_postgres__orders') }}

),

promos AS (

    SELECT * FROM {{ ref('stg_gdrive__marketing_campaigns_promos') }}

),

app_events AS (

    SELECT
        user_id,
        promo_code,
        event_name,
        event_timestamp
    FROM {{ ref('stg_telemetry__app_events') }}

)

SELECT
    orders.order_id,
    orders.user_id,
    orders.promo_code,
    orders.order_status,
    orders.placed_at,

    promos.campaign_name,
    promos.discount_type,
    promos.discount_value,

    CASE WHEN orders.promo_code IS NOT NULL THEN 1 ELSE 0 END AS used_promo

FROM orders
LEFT JOIN promos
    ON UPPER(orders.promo_code) = promos.promo_code