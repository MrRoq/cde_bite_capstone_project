WITH courier_daily AS (

    SELECT * FROM {{ ref('int_courier_daily') }}

)

SELECT
    courier_id,
    city,
    vehicle_type,

    COUNT(*) AS shift_count,

    ROUND(SUM(shift_length_hours), 1) AS total_hours_worked,
    ROUND(AVG(base_hourly_rate), 2) AS avg_hourly_rate,

    SUM(ping_count) AS total_pings,
    ROUND(AVG(avg_speed_kmh), 1) AS avg_speed_kmh,
    SUM(orders_touched) AS total_orders_touched

FROM courier_daily
GROUP BY courier_id, city, vehicle_type