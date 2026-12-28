WITH source AS (

    SELECT *
    FROM {{ source('telemetry', 'driver_gps_pings') }}

),

renamed AS (

    SELECT
        ping_id,
        TRY_TO_UUID(courier_id) AS courier_id,
        TRY_TO_UUID(order_id) AS order_id,

        ping_timestamp,
        received_at,

        latitude,
        longitude,
        speed_kmh,
        heading_deg,
        accuracy_m,

        UPPER(NULLIF(TRIM(courier_status), '')) AS courier_status,
        battery_pct,

        _source_file,
        _sf_loaded_at

    FROM source

)

SELECT *
FROM renamed
QUALIFY ROW_NUMBER() OVER (PARTITION BY ping_id ORDER BY received_at) = 1