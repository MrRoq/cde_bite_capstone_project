WITH shifts AS (

    SELECT * FROM {{ ref('stg_gdrive__courier_shifts_incentives') }}

),

pings AS (

    SELECT
        courier_id,
        ping_timestamp::DATE AS ping_date,
        COUNT(*) AS ping_count,
        AVG(speed_kmh) AS avg_speed_kmh,
        COUNT(DISTINCT order_id) AS orders_touched
    FROM {{ ref('stg_telemetry__driver_gps_pings') }}
    GROUP BY courier_id, ping_timestamp::DATE

)

SELECT
    shifts.courier_id,
    shifts.shift_start_ts::DATE AS shift_date,
    shifts.city,
    shifts.vehicle_type,
    shifts.base_hourly_rate,
    shifts.peak_bonus_per_order,

    COALESCE(pings.ping_count, 0) AS ping_count,
    pings.avg_speed_kmh,
    COALESCE(pings.orders_touched, 0) AS orders_touched,

    DATEDIFF('hour', shifts.shift_start_ts, shifts.shift_end_ts) AS shift_length_hours

FROM shifts
LEFT JOIN pings
    ON shifts.courier_id = pings.courier_id
    AND shifts.shift_start_ts::DATE = pings.ping_date