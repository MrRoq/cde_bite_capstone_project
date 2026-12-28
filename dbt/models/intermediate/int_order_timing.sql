WITH orders AS (

    SELECT * FROM {{ ref('stg_postgres__orders') }}

),

restaurants AS (

    SELECT restaurant_id, avg_prep_time_mins, city AS restaurant_city
    FROM {{ ref('stg_postgres__restaurants') }}

)

SELECT
    orders.order_id,
    orders.order_status,

    DATEDIFF('minute', orders.placed_at, orders.preparing_at) AS wait_to_prepare_mins,
    DATEDIFF('minute', orders.preparing_at, orders.picked_up_at) AS prep_mins,
    DATEDIFF('minute', orders.picked_up_at, orders.delivered_at) AS transit_mins,
    DATEDIFF('minute', orders.placed_at, orders.delivered_at) AS total_delivery_mins,

    restaurants.avg_prep_time_mins,
    DATEDIFF('minute', orders.placed_at, orders.delivered_at) - restaurants.avg_prep_time_mins AS delay_vs_estimate_mins,

    restaurants.restaurant_city AS city,

    orders.placed_at,
    orders.delivered_at

FROM orders
LEFT JOIN restaurants
    ON orders.restaurant_id = restaurants.restaurant_id