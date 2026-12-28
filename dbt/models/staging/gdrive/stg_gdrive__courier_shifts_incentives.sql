WITH source AS (

    SELECT *
    FROM {{ source('gdrive', 'courier_shifts_incentives') }}

),

renamed AS (

    SELECT
        shift_id,
        TRY_TO_UUID(courier_id) AS courier_id,

        NULLIF(TRIM(city), '') AS city,
        UPPER(NULLIF(TRIM(vehicle_type), '')) AS vehicle_type,

        TRY_TO_TIMESTAMP(shift_start_ts) AS shift_start_ts,
        TRY_TO_TIMESTAMP(shift_end_ts) AS shift_end_ts,

        base_hourly_rate,
        CAST(ROUND(peak_bonus_per_order, 2) AS NUMBER(12, 2)) AS peak_bonus_per_order,

        _source,
        _loaded_at,
        _source_file,
        _sf_loaded_at

    FROM source

)

SELECT *
FROM renamed