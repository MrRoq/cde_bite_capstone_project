WITH source AS (

    SELECT *
    FROM {{ source('gdrive', 'restuarant_commission_contracts') }}

),

renamed AS (

    SELECT
        contract_id,
        TRY_TO_UUID(restaurant_id) AS restaurant_id,

        NULLIF(TRIM(restaurant_name), '') AS restaurant_name,

        CAST(ROUND(commission_pct, 2) AS NUMBER(12, 2)) AS commission_pct,
        onboarding_fee,

        TRY_TO_DATE(effective_from) AS effective_from,
        TRY_TO_DATE(effective_to) AS effective_to,

        _source,
        _loaded_at,
        _source_file,
        _sf_loaded_at

    FROM source

)

SELECT *
FROM renamed