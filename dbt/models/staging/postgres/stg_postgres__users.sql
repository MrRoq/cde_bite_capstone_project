
WITH source AS (

    SELECT *
    FROM {{ source('postgres', 'users') }}

),

renamed AS (

    SELECT
        user_id,

        NULLIF(TRIM(full_name), '') AS full_name,
        LOWER(NULLIF(TRIM(email), '')) AS email,
        NULLIF(TRIM(phone_number), '') AS phone_number,
        NULLIF(TRIM(city), '') AS city,

        signup_at,
        UPPER(TRIM(account_status)) AS account_status,
        updated_at,

        _source,
        _loaded_at,
        _source_file,
        _sf_loaded_at

    FROM source

)

SELECT *
FROM renamed
