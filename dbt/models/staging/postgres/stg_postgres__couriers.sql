
WITH source AS (

    SELECT *
    FROM {{ source('postgres', 'couriers') }}

),

renamed AS (

    SELECT
        courier_id,

        NULLIF(TRIM(full_name), '') AS full_name,
        NULLIF(TRIM(phone_number), '') AS phone_number,
        NULLIF(TRIM(city), '') AS city,
        UPPER(NULLIF(TRIM(vehicle_type), '')) AS vehicle_type,

        created_at,

        _source,
        _loaded_at,
        _source_file,
        _sf_loaded_at

    FROM source

)

SELECT *
FROM renamed
