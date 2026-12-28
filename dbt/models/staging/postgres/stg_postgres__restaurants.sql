WITH source AS (

    SELECT *
    FROM {{ source('postgres', 'restaurants') }}

),

renamed AS (

    SELECT
        restaurant_id,

        NULLIF(TRIM(restaurant_name), '') AS restaurant_name,
        UPPER(NULLIF(TRIM(cuisine_type), '')) AS cuisine_type,
        NULLIF(TRIM(city), '') AS city,
        NULLIF(TRIM(street_address), '') AS street_address,

        latitude,
        longitude,
        avg_prep_time_mins,
        is_active,

        created_at,
        updated_at,

        _source,
        _loaded_at,
        _source_file,
        _sf_loaded_at

    FROM source

)

SELECT *
FROM renamed