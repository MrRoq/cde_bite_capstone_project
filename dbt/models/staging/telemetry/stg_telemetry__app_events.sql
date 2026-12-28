WITH source AS (

    SELECT *
    FROM {{ source('telemetry', 'app_events') }}

),

renamed AS (

    SELECT
        event_id,
        session_id,
        TRY_TO_UUID(user_id) AS user_id,
        TRY_TO_UUID(order_id) AS order_id,
        TRY_TO_UUID(restaurant_id) AS restaurant_id,

        NULLIF(TRIM(event_name), '') AS event_name,

        event_timestamp,
        ingested_at,

        UPPER(NULLIF(TRIM(promo_code), '')) AS promo_code,
        UPPER(NULLIF(TRIM(device_platform), '')) AS device_platform,
        app_version,
        NULLIF(TRIM(city), '') AS city,

        TRY_PARSE_JSON(event_properties) AS event_properties,

        _source_file,
        _sf_loaded_at

    FROM source

)

SELECT *
FROM renamed